<?php

namespace App\Services;

use App\Models\IntegrationState;
use Throwable;

/** Server-authoritative switches for the two institutional login methods. */
class AuthMethodPolicy
{
    public function entraEnabled(): bool
    {
        return $this->enabled('entra', (bool) config('services.entra.enabled', true));
    }

    public function activeDirectoryEnabled(): bool
    {
        return $this->enabled('active_directory', (bool) config('services.active_directory.enabled', false));
    }

    /** Database passwords exist only for local/test or an explicit emergency override. */
    public function localPasswordEnabled(): bool
    {
        return (bool) config('services.auth.local_password_enabled', false);
    }

    public function passwordFormEnabled(ActiveDirectoryAuthenticator $activeDirectory): bool
    {
        return ($this->activeDirectoryEnabled() && $activeDirectory->configured())
            || $this->localPasswordEnabled();
    }

    private function enabled(string $key, bool $default): bool
    {
        try {
            $state = IntegrationState::find($key);

            return $state?->enabled ?? $default;
        } catch (Throwable) {
            // Migrations and first boot may run before integration_states.
            return $default;
        }
    }
}
