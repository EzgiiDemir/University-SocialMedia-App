<?php

namespace Tests\Feature;

use App\Filament\Pages\Integrations;
use App\Models\AppSetting;
use App\Models\IntegrationState;
use App\Models\RoleGrant;
use App\Services\Integrations\IntegrationRegistry;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * The Filament page is the surface staff actually use, so it gets the same
 * scrutiny as the JSON API: who may open it, who may operate it, and whether
 * a credential can reach the rendered HTML.
 */
class AdminIntegrationsPageTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Filament::setCurrentPanel('admin');
        Http::preventStrayRequests();
    }

    public function test_a_student_cannot_open_the_page(): void
    {
        $this->actingAsRole('student');

        $this->assertFalse(Integrations::canAccess());
    }

    public function test_a_super_admin_can_open_the_page(): void
    {
        $this->actingAsRole('superAdmin');

        $this->assertTrue(Integrations::canAccess());
    }

    /**
     * The canonical `system.integration.*` keys resolve through a RoleGrant,
     * not through the legacy RoleAssignment role string — GranularPermissions
     * only consults its KEYS map (legacy keys) after the grant check, and
     * `system.integration.read` is not in that map.
     *
     * So an IT account provisioned the modern way can open the page, while
     * the same role string set only as a legacy assignment cannot. Both
     * directions are asserted here because getting this backwards would
     * either lock IT out of their own page or hand it to anyone labelled
     * 'it' without a real grant.
     */
    public function test_an_it_grant_can_open_and_operate_the_page(): void
    {
        $user = $this->actingAsRole('it');

        $this->assertFalse(
            Integrations::canAccess(),
            'a legacy role assignment alone must not unlock the page',
        );

        RoleGrant::create([
            'id' => (string) Str::uuid(),
            'user_id' => $user->id,
            'role' => 'it',
            'status' => 'active',
            'assigned_by' => 'test',
        ]);

        $this->assertTrue(Integrations::canAccess());
        $this->assertTrue(Livewire::test(Integrations::class)->instance()->canManage());
    }

    public function test_a_read_only_analyst_grant_cannot_operate_the_page(): void
    {
        $user = $this->actingAsRole('analyst');
        RoleGrant::create([
            'id' => (string) Str::uuid(),
            'user_id' => $user->id,
            'role' => 'analyst',
            'status' => 'active',
            'assigned_by' => 'test',
        ]);

        // analyst holds neither system.integration nor manage_settings.
        $this->assertFalse(Integrations::canAccess());
    }

    public function test_page_lists_every_registered_integration(): void
    {
        $this->actingAsRole();

        $component = Livewire::test(Integrations::class);

        $keys = array_column($component->get('rows'), 'key');
        foreach (array_keys(app(IntegrationRegistry::class)->definitions()) as $expected) {
            $this->assertContains($expected, $keys);
        }
    }

    public function test_rendered_page_never_contains_a_raw_credential(): void
    {
        config()->set('services.groq.key', 'gsk_rendered_secret_value_42');
        config()->set('services.campus_directory.api_key', 'cd_rendered_secret_value_99');
        $this->actingAsRole();

        Livewire::test(Integrations::class)
            ->assertSuccessful()
            ->assertDontSee('gsk_rendered_secret_value_42')
            ->assertDontSee('cd_rendered_secret_value_99')
            // The masked tail is what an operator is allowed to see.
            ->assertSee('••••••••e_42');
    }

    public function test_toggling_from_the_page_persists_and_updates_status(): void
    {
        config()->set('services.groq.key', 'gsk_live_key_value_here_1234');
        $this->actingAsRole();

        Livewire::test(Integrations::class)
            ->call('toggle', 'groq', false)
            ->assertSuccessful();

        $this->assertFalse(IntegrationState::find('groq')->enabled);

        $rows = collect(Livewire::test(Integrations::class)->get('rows'));
        $this->assertSame(
            IntegrationRegistry::STATUS_DISABLED,
            $rows->firstWhere('key', 'groq')['status'],
        );
    }

    public function test_the_last_usable_login_method_cannot_be_disabled(): void
    {
        config([
            'services.entra.tenant_id' => 't', 'services.entra.client_id' => 'c',
            'services.active_directory.host' => '',
            'services.auth.local_password_enabled' => false,
        ]);
        $this->actingAsRole();

        Livewire::test(Integrations::class)->call('toggle', 'entra', false);

        $this->assertNull(IntegrationState::find('entra'));
    }

    public function test_an_unconfigured_login_method_cannot_be_enabled(): void
    {
        config(['services.active_directory.host' => '']);
        $this->actingAsRole();

        Livewire::test(Integrations::class)->call('toggle', 'active_directory', true);

        $this->assertNull(IntegrationState::find('active_directory'));
    }

    public function test_password_sign_in_is_throttled_per_identifier(): void
    {
        config(['services.auth.local_password_enabled' => false]);

        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/v1/auth/session', ['email' => 'a@arucad.edu.tr', 'password' => 'x'])
                ->assertForbidden();
        }
        $this->postJson('/api/v1/auth/session', ['email' => 'a@arucad.edu.tr', 'password' => 'x'])
            ->assertStatus(429);
    }

    public function test_test_button_records_a_failure_without_throwing(): void
    {
        config()->set('services.groq.key', 'gsk_live_key_value_here_1234');
        Http::fake(['api.groq.com/*' => Http::response([], 500)]);
        $this->actingAsRole();

        Livewire::test(Integrations::class)
            ->call('test', 'groq')
            ->assertSuccessful();

        $this->assertFalse(IntegrationState::find('groq')->last_test_ok);
    }

    public function test_admin_can_edit_and_save_entra_configuration(): void
    {
        $this->actingAsRole('superAdmin');

        Livewire::test(Integrations::class)
            ->call('edit', 'entra')
            ->assertSet('editingKey', 'entra')
            ->set('editValues.ENTRA_TENANT_ID', 'tenant-from-panel')
            ->set('editValues.ENTRA_CLIENT_ID', 'client-from-panel')
            ->set('editValues.ENTRA_REDIRECT_URI', 'https://app.example.test/auth/callback')
            ->call('saveSettings')
            ->assertHasNoErrors()
            ->assertSet('editingKey', null);

        $this->assertSame('tenant-from-panel', AppSetting::getValue('entra.tenantId'));
        $this->assertSame('client-from-panel', AppSetting::getValue('entra.clientId'));
        $this->assertSame('https://app.example.test/auth/callback', AppSetting::getValue('entra.redirectUri'));
        $this->assertSame('tenant-from-panel', config('services.entra.tenant_id'));
    }

    public function test_entra_client_secret_is_available_as_a_write_only_field(): void
    {
        $this->actingAsRole('superAdmin');

        Livewire::test(Integrations::class)
            ->call('edit', 'entra')
            ->assertSet('editValues.ENTRA_CLIENT_SECRET', '')
            ->set('editValues.ENTRA_CLIENT_SECRET', 'entra-panel-secret-value')
            ->call('saveSettings')
            ->assertHasNoErrors()
            ->assertDontSee('entra-panel-secret-value')
            ->call('edit', 'entra')
            ->assertSet('editValues.ENTRA_CLIENT_SECRET', '');

        $stored = (string) AppSetting::getValue('integration.config.ENTRA_CLIENT_SECRET');
        $this->assertStringStartsWith('encrypted:', $stored);
        $this->assertStringNotContainsString('entra-panel-secret-value', $stored);
    }

    public function test_secret_editor_is_write_only_and_persists_encrypted(): void
    {
        $this->actingAsRole('superAdmin');

        $component = Livewire::test(Integrations::class)
            ->call('edit', 'groq')
            ->set('editValues.GROQ_API_KEY', 'gsk_new_panel_secret_123456')
            ->call('saveSettings')
            ->assertHasNoErrors()
            ->assertDontSee('gsk_new_panel_secret_123456');

        $stored = (string) AppSetting::getValue('integration.config.GROQ_API_KEY');
        $this->assertStringStartsWith('encrypted:', $stored);
        $this->assertStringNotContainsString('gsk_new_panel_secret_123456', $stored);

        $component->call('edit', 'groq')
            ->assertSet('editValues.GROQ_API_KEY', '');
    }
}
