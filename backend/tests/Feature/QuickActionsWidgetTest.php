<?php

namespace Tests\Feature;

use App\Filament\Widgets\QuickActions;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * The dashboard's shortcut widget once wrapped its view in an @if. Blade's
 * comment for that block came before the root element, so Livewire attached
 * the component to the inner <section> and the dashboard threw "Snapshot
 * missing on Livewire component" in the browser.
 */
class QuickActionsWidgetTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Filament::setCurrentPanel('admin');
    }

    public function test_the_component_is_attached_to_the_widget_root(): void
    {
        $this->actingAsRole('superAdmin');

        $html = trim(Livewire::mount(QuickActions::class));

        $this->assertMatchesRegularExpression('/^<div\b[^>]*\bwire:snapshot=/s', $html);
        $this->assertStringContainsString('fi-wi-widget', strstr($html, '>', true));
    }

    public function test_it_shows_for_an_account_that_can_create_content(): void
    {
        $this->actingAsRole('superAdmin');

        $this->assertTrue(QuickActions::canView());
    }

    public function test_it_is_hidden_when_there_is_nothing_to_create(): void
    {
        $this->actingAsRole('student');

        $this->assertFalse(QuickActions::canView());
    }
}
