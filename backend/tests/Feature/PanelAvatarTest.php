<?php

namespace Tests\Feature;

use App\Models\User;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Staff names must not be sent to a third party to draw an avatar, and the
 * panel CSP only admits same-origin and data: images.
 */
class PanelAvatarTest extends TestCase
{
    use RefreshDatabase;

    public function test_the_default_avatar_is_an_inline_svg_of_the_initials(): void
    {
        Filament::setCurrentPanel('admin');
        $user = User::factory()->make(['name' => 'Ezgi Demir']);

        $url = Filament::getUserAvatarUrl($user);

        $this->assertStringStartsWith('data:image/svg+xml;base64,', $url);
        $this->assertStringNotContainsString('ui-avatars.com', $url);
        $this->assertStringContainsString(
            '>ED</text>',
            base64_decode(substr($url, strlen('data:image/svg+xml;base64,'))),
        );
    }
}
