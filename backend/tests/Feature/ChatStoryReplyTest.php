<?php

namespace Tests\Feature;

use App\Models\ChatMessage;
use App\Models\Story;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Concerns\SignsInChatUsers;
use Tests\TestCase;

/**
 * Replies and quick reactions in the story viewer are direct messages that
 * remember the story. A reply may only answer a story by the recipient that
 * the sender can still open — never someone else's, an expired or a private
 * one — and every such case looks the same from outside.
 */
class ChatStoryReplyTest extends TestCase
{
    use RefreshDatabase, SignsInChatUsers;

    private function story(int $authorId, string $visibility = 'everyone', ?\DateTimeInterface $at = null): Story
    {
        return Story::create([
            'id' => 'story-'.uniqid(),
            'author_id' => $authorId,
            'author_name' => 'Yazar',
            'text' => 'Kampüste güzel bir gün',
            'visibility' => $visibility,
            'created_at' => $at ?? now(),
            'moderation_status' => 'approved',
        ]);
    }

    public function test_a_reply_remembers_the_story_and_the_thread_shows_a_preview(): void
    {
        [, $tokenA] = $this->signInChatUser('Kullanıcı A', 'a@arucad.edu.tr');
        [$b, $tokenB] = $this->signInChatUser('Kullanıcı B', 'b@arucad.edu.tr');
        $story = $this->story($b->id);

        $sent = $this->withToken($tokenA)
            ->postJson("/api/v1/chat/{$b->id}/messages", ['text' => '🔥', 'storyId' => $story->id])
            ->assertOk()
            ->json('data');

        $this->assertSame($story->id, $sent['storyId']);
        $this->assertSame('Kampüste güzel bir gün', $sent['story']['text']);
        $this->assertDatabaseHas('messages', ['id' => $sent['id'], 'story_id' => $story->id]);

        $thread = $this->withToken($tokenB)->getJson('/api/v1/chat/Kullanıcı A/messages')->assertOk()->json('data');
        $this->assertSame($story->id, $thread[0]['storyId']);
        $this->assertSame('Yazar', $thread[0]['story']['authorName']);
    }

    public function test_a_story_by_someone_other_than_the_recipient_is_refused(): void
    {
        [, $tokenA] = $this->signInChatUser('Kullanıcı A', 'a@arucad.edu.tr');
        [$b] = $this->signInChatUser('Kullanıcı B', 'b@arucad.edu.tr');
        [$c] = $this->signInChatUser('Kullanıcı C', 'c@arucad.edu.tr');

        $this->withToken($tokenA)
            ->postJson("/api/v1/chat/{$b->id}/messages", ['text' => 'selam', 'storyId' => $this->story($c->id)->id])
            ->assertStatus(404)
            ->assertJsonPath('error.code', 'STORY_NOT_FOUND');

        $this->assertSame(0, ChatMessage::count());
    }

    public function test_expired_and_private_stories_cannot_be_answered(): void
    {
        [, $tokenA] = $this->signInChatUser('Kullanıcı A', 'a@arucad.edu.tr');
        [$b] = $this->signInChatUser('Kullanıcı B', 'b@arucad.edu.tr');

        foreach ([$this->story($b->id, 'everyone', now()->subHours(25)), $this->story($b->id, 'onlyMe')] as $story) {
            $this->withToken($tokenA)
                ->postJson("/api/v1/chat/{$b->id}/messages", ['text' => 'selam', 'storyId' => $story->id])
                ->assertStatus(404)
                ->assertJsonPath('error.code', 'STORY_NOT_FOUND');
        }

        $this->assertSame(0, ChatMessage::count());
    }

    public function test_the_message_outlives_its_story(): void
    {
        [, $tokenA] = $this->signInChatUser('Kullanıcı A', 'a@arucad.edu.tr');
        [$b] = $this->signInChatUser('Kullanıcı B', 'b@arucad.edu.tr');
        $story = $this->story($b->id);
        $sent = $this->withToken($tokenA)
            ->postJson("/api/v1/chat/{$b->id}/messages", ['text' => 'çok güzel', 'storyId' => $story->id])
            ->assertOk()
            ->json('data');

        $story->delete();

        $message = ChatMessage::query()->findOrFail($sent['id']);
        $this->assertNull($message->story_id);
        $this->assertSame('çok güzel', $message->body);
    }
}
