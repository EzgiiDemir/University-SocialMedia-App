<?php

namespace Tests\Feature;

use App\Support\SmallTalk;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

/**
 * "merhaba" took eight seconds: it went through the lookups, web research
 * and a full model call, and came back with three unrelated sources. A
 * greeting has nothing to look up, so it is answered without any of that.
 */
class AskSmallTalkTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        Http::preventStrayRequests();
        config(['knowledge.on_demand_enabled' => false, 'knowledge.embeddings.enabled' => false, 'ai.web_research.enabled' => false,
            'ai.provider' => 'local', 'ai.fallback' => '', 'ai.providers.local.base_url' => 'http://local.test/v1', 'ai.providers.local.model' => 'm',
            'ai.retries' => 0]);
    }

    public function test_a_greeting_is_answered_without_a_model_call_or_sources(): void
    {
        Http::fake();
        $this->actingAsRole('student');

        $data = $this->postJson('/api/v1/ai/query', ['prompt' => 'Merhaba!'])->assertOk()->json('data');

        $this->assertStringStartsWith('Merhaba! Ben AICAD.', $data['answer']);
        $this->assertSame([], $data['sources']);
        $this->assertSame('direct', $data['aiMode']);
        Http::assertNothingSent();
    }

    public function test_small_talk_is_answered_in_the_language_it_was_written_in(): void
    {
        $this->assertStringStartsWith('Hi! I\'m AICAD.', SmallTalk::reply('hello'));
        $this->assertStringStartsWith('Привет! Я AICAD.', SmallTalk::reply('Привет'));
        $this->assertSame('Rica ederim! Başka bir sorun olursa buradayım.', SmallTalk::reply('Teşekkürler 🙏'));
        $this->assertSame("You're welcome! I'm here if you have another question.", SmallTalk::reply('thank you aicad'));
        $this->assertStringStartsWith('İyiyim', SmallTalk::reply('NASILSIN?'));
        $this->assertStringStartsWith('Görüşmek üzere', SmallTalk::reply('görüşürüz'));
    }

    public function test_a_question_with_a_greeting_in_front_is_still_a_question(): void
    {
        $this->assertNull(SmallTalk::reply('merhaba, kütüphane nerede?'));
        $this->assertNull(SmallTalk::reply('selam burs başvurusu ne zaman'));
        $this->assertNull(SmallTalk::reply('thanks, and where is student affairs?'));
        $this->assertNull(SmallTalk::reply('hi'.str_repeat(' there', 3)));
    }
}
