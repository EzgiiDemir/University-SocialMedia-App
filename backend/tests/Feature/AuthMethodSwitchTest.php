<?php

namespace Tests\Feature;

use App\Models\IntegrationState;
use App\Services\Integrations\IntegrationRegistry;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthMethodSwitchTest extends TestCase
{
    use RefreshDatabase;

    public function test_disabled_entra_is_hidden_and_rejected_server_side(): void
    {
        config([
            'services.entra.tenant_id' => 'tenant-1',
            'services.entra.client_id' => 'client-1',
            'services.entra.redirect_uri' => 'app:/callback',
        ]);
        IntegrationState::create(['key' => 'entra', 'enabled' => false]);

        $this->getJson('/api/v1/auth/entra/config')
            ->assertOk()
            ->assertJsonPath('data.enabled', false)
            ->assertJsonPath('data.configured', false)
            ->assertJsonPath('data.tenantId', '');

        $this->postJson('/api/v1/auth/entra', ['idToken' => 'anything'])
            ->assertForbidden()
            ->assertJsonPath('error.code', 'ENTRA_DISABLED');
    }

    public function test_enabled_but_incomplete_active_directory_fails_closed(): void
    {
        config([
            'services.active_directory.host' => '',
            'services.auth.local_password_enabled' => false,
        ]);
        IntegrationState::create(['key' => 'active_directory', 'enabled' => true]);

        $this->getJson('/api/v1/auth/entra/config')
            ->assertOk()
            ->assertJsonPath('data.passwordEnabled', false);

        $this->postJson('/api/v1/auth/session', [
            'email' => 'student@arucad.edu.tr',
            'password' => 'not-sent-to-ad',
        ])->assertStatus(503)
            ->assertJsonPath('error.code', 'ACTIVE_DIRECTORY_NOT_CONFIGURED');
    }

    public function test_disabled_active_directory_cannot_fall_back_to_database_passwords_in_production_mode(): void
    {
        config(['services.auth.local_password_enabled' => false]);
        IntegrationState::create(['key' => 'active_directory', 'enabled' => false]);

        $this->postJson('/api/v1/auth/session', [
            'email' => 'student@arucad.edu.tr',
            'password' => 'irrelevant',
        ])->assertForbidden()
            ->assertJsonPath('error.code', 'PASSWORD_LOGIN_DISABLED');
    }

    public function test_entra_and_active_directory_have_independent_admin_switches(): void
    {
        $registry = app(IntegrationRegistry::class);

        $this->assertNotNull($registry->find('entra'));
        $this->assertNotNull($registry->find('active_directory'));

        $registry->setEnabled($registry->find('entra'), false, 'admin@arucad.edu.tr');
        $registry->setEnabled($registry->find('active_directory'), true, 'admin@arucad.edu.tr');

        $this->assertFalse(IntegrationState::find('entra')->enabled);
        $this->assertTrue(IntegrationState::find('active_directory')->enabled);
    }
}
