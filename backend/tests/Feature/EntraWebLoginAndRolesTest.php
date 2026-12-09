<?php

namespace Tests\Feature;

use App\Models\RoleAssignment;
use App\Models\User;
use App\Services\EntraIdTokenVerifier;
use App\Services\ExternalRoleSync;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Mockery;
use Tests\TestCase;

class EntraWebLoginAndRolesTest extends TestCase
{
    use RefreshDatabase;

    private function webConfig(): void
    {
        config([
            'services.entra.enabled' => true,
            'services.entra.tenant_id' => 'tenant-1',
            'services.entra.client_id' => 'client-1',
            'services.entra.client_secret' => 'secret-1',
            'services.entra.redirect_uri' => 'app:/cb',
            'services.entra.web_return_url' => 'https://app.example.test',
            'services.entra.web_redirect_uri' => 'https://api.example.test/api/v1/auth/entra/web/callback',
        ]);
    }

    public function test_config_offers_the_web_flow_only_when_it_can_work(): void
    {
        $this->webConfig();
        $this->getJson('/api/v1/auth/entra/config')
            ->assertJsonPath('data.webEnabled', true)
            ->assertJsonPath('data.webStartUrl', url('/api/v1/auth/entra/web/start'));

        config(['services.entra.client_secret' => '']);
        $this->getJson('/api/v1/auth/entra/config')->assertJsonPath('data.webEnabled', false);

        config(['services.entra.client_secret' => 's', 'services.entra.web_return_url' => 'http://insecure.test']);
        $this->getJson('/api/v1/auth/entra/config')->assertJsonPath('data.webEnabled', false);
    }

    public function test_start_redirects_to_microsoft_with_pkce_and_binds_the_browser(): void
    {
        $this->webConfig();

        $response = $this->get('/api/v1/auth/entra/web/start');

        $response->assertRedirectContains('https://login.microsoftonline.com/tenant-1/oauth2/v2.0/authorize?');
        $location = $response->headers->get('Location');
        $this->assertStringContainsString('code_challenge_method=S256', $location);
        $this->assertStringContainsString('client_id=client-1', $location);
        $response->assertCookie('entra_web_state');
    }

    public function test_callback_rejects_a_state_the_browser_never_started(): void
    {
        $this->webConfig();
        Cache::put('entra_web:abc', ['nonce' => 'n', 'verifier' => 'v'], 60);

        // Valid server-side state but no matching cookie = login CSRF.
        $this->get('/api/v1/auth/entra/web/callback?state=abc&code=x')
            ->assertRedirect('https://app.example.test/?entra_error=entra_failed');
    }

    public function test_full_callback_issues_a_single_use_code_that_exchanges_for_a_session(): void
    {
        $this->webConfig();
        Http::fake(['login.microsoftonline.com/*' => Http::response(['id_token' => 'signed.jwt.token'])]);
        $this->mock(EntraIdTokenVerifier::class, function ($m) {
            $m->shouldReceive('configured')->andReturn(true);
            $m->shouldReceive('tenantId')->andReturn('tenant-1');
            $m->shouldReceive('clientId')->andReturn('client-1');
            $m->shouldReceive('verify')->with('signed.jwt.token', 'nonce-1')->andReturn([
                'oid' => 'o', 'sub' => 's', 'tid' => 'tenant-1',
                'email' => 'hoca@arucad.edu.tr', 'name' => 'Hoca', 'roles' => ['Staff'],
            ]);
        });
        Cache::put('entra_web:st', ['nonce' => 'nonce-1', 'verifier' => 'ver'], 60);

        $response = $this->withUnencryptedCookie('entra_web_state', 'st')
            ->get('/api/v1/auth/entra/web/callback?state=st&code=authcode');

        $location = $response->headers->get('Location');
        $this->assertStringStartsWith('https://app.example.test/?entra_code=', $location);
        parse_str((string) parse_url($location, PHP_URL_QUERY), $query);

        // The Entra app role became the app role, owned by the sync.
        $this->assertSame('teacher', RoleAssignment::find('hoca@arucad.edu.tr')->role);
        $this->assertSame('sso', RoleAssignment::find('hoca@arucad.edu.tr')->assigned_by);

        $this->postJson('/api/v1/auth/entra/web/exchange', ['code' => $query['entra_code']])
            ->assertOk()
            ->assertJsonPath('data.user.role', 'teacher')
            ->assertJsonStructure(['data' => ['token']]);

        // One time only.
        $this->postJson('/api/v1/auth/entra/web/exchange', ['code' => $query['entra_code']])
            ->assertStatus(401)
            ->assertJsonPath('error.code', 'ENTRA_CODE_INVALID');
    }

    public function test_exchange_rejects_unknown_codes(): void
    {
        $this->postJson('/api/v1/auth/entra/web/exchange', ['code' => 'nope'])->assertStatus(401);
        $this->postJson('/api/v1/auth/entra/web/exchange', [])->assertStatus(401);
    }

    public function test_role_sync_maps_picks_the_strongest_and_never_touches_manual_assignments(): void
    {
        $sync = app(ExternalRoleSync::class);
        $map = ['student' => 'student', 'staff' => 'teacher', 'admin' => 'platformAdmin', 'evil' => 'notARole'];

        $this->assertSame('platformAdmin', $sync->resolve(['Staff', 'Admin'], $sync->parseMap($map)));
        $this->assertNull($sync->resolve(['Student'], $sync->parseMap($map)));
        $this->assertNull($sync->resolve(['evil'], $sync->parseMap($map)), 'unknown roles are never granted');
        $this->assertSame('teacher', $sync->resolve(['staff'], $sync->parseMap(json_encode($map))));

        $manual = User::factory()->create(['email' => 'manual@arucad.edu.tr']);
        RoleAssignment::create(['email' => $manual->email, 'role' => 'superAdmin', 'assigned_by' => 'it@arucad.edu.tr', 'assigned_at' => now()]);
        $sync->sync($manual, ['Student'], $map);
        $this->assertSame('superAdmin', RoleAssignment::find($manual->email)->role);

        $user = User::factory()->create(['email' => 'u@arucad.edu.tr']);
        $sync->sync($user, ['Staff'], $map);
        $this->assertSame('teacher', RoleAssignment::find($user->email)->role);
        $sync->sync($user, [], $map);
        $this->assertNull(RoleAssignment::find($user->email), 'losing the Entra role demotes the user');
    }

    protected function tearDown(): void
    {
        Mockery::close();
        parent::tearDown();
    }
}
