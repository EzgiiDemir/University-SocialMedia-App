<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponds;
use App\Http\Controllers\Controller;
use App\Models\User;
use App\Services\ActiveDirectoryAuthenticator;
use App\Services\AuthMethodPolicy;
use App\Services\EntraIdTokenVerifier;
use App\Services\EntraTokenException;
use App\Services\ExternalRoleSync;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use Throwable;

class EntraAuthController extends Controller
{
    use ApiResponds;

    private const WEB_STATE_COOKIE = 'entra_web_state';

    public function config(
        EntraIdTokenVerifier $verifier,
        AuthMethodPolicy $policy,
        ActiveDirectoryAuthenticator $activeDirectory,
    ): JsonResponse
    {
        $enabled = $policy->entraEnabled();
        $configured = $enabled && $verifier->configured();

        return $this->ok([
            'enabled' => $enabled,
            'configured' => $configured,
            'tenantId' => $configured ? $verifier->tenantId() : '',
            'clientId' => $configured ? $verifier->clientId() : '',
            'redirectUri' => $configured ? $verifier->redirectUri() : '',
            'passwordEnabled' => $policy->passwordFormEnabled($activeDirectory),
            // Browsers cannot run the native sign-in, so they are sent to
            // the server-side flow below when it is fully configured.
            'webEnabled' => $configured && $this->webReady($verifier),
            'webStartUrl' => $configured && $this->webReady($verifier) ? url('/api/v1/auth/entra/web/start') : '',
        ]);
    }

    public function session(
        Request $request,
        EntraIdTokenVerifier $verifier,
        AuthMethodPolicy $policy,
        ExternalRoleSync $roles,
    ): JsonResponse
    {
        if (! $policy->entraEnabled()) {
            return $this->fail(403, 'ENTRA_DISABLED', 'Microsoft Entra sign-in is disabled by the administrator.');
        }

        if (! $verifier->configured()) {
            return $this->fail(
                501,
                'ENTRA_NOT_CONFIGURED',
                'Microsoft Entra is not configured on this server (ENTRA_TENANT_ID / ENTRA_CLIENT_ID).'
            );
        }

        $idToken = (string) $request->input('idToken', '');
        if ($idToken === '') {
            return $this->fail(400, 'VALIDATION', 'idToken is required.');
        }

        try {
            $claims = $verifier->verify($idToken);
        } catch (EntraTokenException $e) {
            return $this->fail(401, 'ENTRA_TOKEN_INVALID', $e->getMessage());
        }

        $user = $this->userFor($claims, $roles);

        if ($user->isBanned()) {
            return $this->fail(403, 'ACCOUNT_BANNED',
                'Bu hesap topluluk kurallarını ihlal nedeniyle askıya alındı.');
        }

        return $this->ok($this->sessionPayload($user));
    }

    /**
     * Step 1 of the browser flow: send the browser to Microsoft.
     *
     * State, nonce and PKCE verifier live server-side; the browser only
     * holds the state in a short-lived cookie so the callback can prove it
     * belongs to the same browser that started the flow (login CSRF).
     */
    public function webStart(EntraIdTokenVerifier $verifier, AuthMethodPolicy $policy): RedirectResponse
    {
        if (! $policy->entraEnabled() || ! $verifier->configured() || ! $this->webReady($verifier)) {
            return $this->backToApp('entra_unavailable');
        }

        $state = Str::random(40);
        $nonce = Str::random(32);
        $codeVerifier = Str::random(64);
        Cache::put('entra_web:'.$state, ['nonce' => $nonce, 'verifier' => $codeVerifier], now()->addMinutes(10));

        $query = http_build_query([
            'client_id' => $verifier->clientId(),
            'response_type' => 'code',
            'redirect_uri' => $this->webRedirectUri(),
            'response_mode' => 'query',
            'scope' => 'openid profile email',
            'state' => $state,
            'nonce' => $nonce,
            'code_challenge' => rtrim(strtr(base64_encode(hash('sha256', $codeVerifier, true)), '+/', '-_'), '='),
            'code_challenge_method' => 'S256',
            'prompt' => 'select_account',
        ]);

        return redirect()
            ->away('https://login.microsoftonline.com/'.rawurlencode($verifier->tenantId()).'/oauth2/v2.0/authorize?'.$query)
            ->cookie(cookie(self::WEB_STATE_COOKIE, $state, 10, '/', null, true, true, false, 'lax'));
    }

    /** Step 2: Microsoft sends the browser back here with a one-time code. */
    public function webCallback(
        Request $request,
        EntraIdTokenVerifier $verifier,
        AuthMethodPolicy $policy,
        ExternalRoleSync $roles,
    ): RedirectResponse
    {
        $state = (string) $request->query('state', '');
        $cookie = (string) $request->cookie(self::WEB_STATE_COOKIE, '');
        $pending = $state !== '' ? Cache::pull('entra_web:'.$state) : null;

        if (
            $pending === null
            || $cookie === ''
            || ! hash_equals($state, $cookie)
            || ! $policy->entraEnabled()
            || ! $verifier->configured()
            || ! $this->webReady($verifier)
        ) {
            return $this->backToApp('entra_failed');
        }
        if ($request->query('error') !== null || (string) $request->query('code', '') === '') {
            return $this->backToApp('entra_denied');
        }

        try {
            $response = Http::asForm()
                ->timeout(10)
                ->withOptions(['verify' => (bool) config('services.entra.verify_ssl', true)])
                ->post('https://login.microsoftonline.com/'.rawurlencode($verifier->tenantId()).'/oauth2/v2.0/token', [
                    'client_id' => $verifier->clientId(),
                    'client_secret' => (string) config('services.entra.client_secret'),
                    'grant_type' => 'authorization_code',
                    'code' => (string) $request->query('code'),
                    'redirect_uri' => $this->webRedirectUri(),
                    'code_verifier' => $pending['verifier'],
                    'scope' => 'openid profile email',
                ]);
            $idToken = (string) $response->json('id_token', '');
            if ($response->failed() || $idToken === '') {
                return $this->backToApp('entra_failed');
            }
            $claims = $verifier->verify($idToken, $pending['nonce']);
        } catch (EntraTokenException) {
            return $this->backToApp('entra_failed');
        } catch (Throwable $e) {
            report($e);

            return $this->backToApp('entra_failed');
        }

        $user = $this->userFor($claims, $roles);
        if ($user->isBanned()) {
            return $this->backToApp('banned');
        }

        // Hand the SPA a single-use, 60-second code, never the Sanctum token.
        $code = Str::random(48);
        Cache::put('entra_web_code:'.hash('sha256', $code), $user->id, now()->addMinute());

        return $this->backToApp(null, $code)->withoutCookie(self::WEB_STATE_COOKIE);
    }

    /** Step 3: the app trades the one-time code for a normal session. */
    public function webExchange(Request $request): JsonResponse
    {
        $code = (string) $request->input('code', '');
        $userId = $code !== '' ? Cache::pull('entra_web_code:'.hash('sha256', $code)) : null;
        $user = $userId !== null ? User::find($userId) : null;

        if ($user === null) {
            return $this->fail(401, 'ENTRA_CODE_INVALID', 'Sign-in code is invalid or expired.');
        }
        if ($user->isBanned()) {
            return $this->fail(403, 'ACCOUNT_BANNED',
                'Bu hesap topluluk kurallarını ihlal nedeniyle askıya alındı.');
        }

        return $this->ok($this->sessionPayload($user));
    }

    /** @param array{email: string, name: string, roles?: list<string>} $claims */
    private function userFor(array $claims, ExternalRoleSync $roles): User
    {
        $user = User::where('email', $claims['email'])->first();
        if ($user === null) {
            $user = User::create([
                'name' => $claims['name'],
                'email' => $claims['email'],
                'password' => Str::password(32),
                'role' => 'student',
            ]);
        }

        $roles->sync($user, $claims['roles'] ?? [], config('services.entra.role_map'));

        return $user;
    }

    /** @return array{user: array<string, mixed>, token: string} */
    private function sessionPayload(User $user): array
    {
        return [
            'user' => $user->toApiArray(),
            'token' => $user->createToken('arucad-app')->plainTextToken,
        ];
    }

    private function webReady(EntraIdTokenVerifier $verifier): bool
    {
        return trim((string) config('services.entra.client_secret')) !== ''
            && str_starts_with($this->returnUrl(), 'https://');
    }

    private function webRedirectUri(): string
    {
        $configured = trim((string) config('services.entra.web_redirect_uri'));

        return $configured !== '' ? $configured : rtrim((string) config('app.url'), '/').'/api/v1/auth/entra/web/callback';
    }

    private function returnUrl(): string
    {
        return rtrim(trim((string) config('services.entra.web_return_url')), '/');
    }

    private function backToApp(?string $error, ?string $code = null): RedirectResponse
    {
        $base = $this->returnUrl();
        if ($base === '') {
            abort(503, 'Microsoft web sign-in return URL is not configured.');
        }

        return redirect()->away($base.'/?'.http_build_query(
            $code !== null ? ['entra_code' => $code] : ['entra_error' => $error],
        ));
    }
}
