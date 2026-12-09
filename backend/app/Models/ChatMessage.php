<?php

namespace App\Models;

use App\Models\Concerns\HasPublicModerationScope;
use App\Support\MediaPublicUrl;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ChatMessage extends Model
{
    use HasPublicModerationScope;

    protected $table = 'messages';

    public $incrementing = false;

    protected $keyType = 'string';

    protected $fillable = ['id', 'conversation_id', 'sender_id', 'body', 'moderation_status', 'story_id'];

    public function conversation(): BelongsTo
    {
        return $this->belongsTo(Conversation::class);
    }

    /** The story this message answers, if any (cleared when the story expires). */
    public function story(): BelongsTo
    {
        return $this->belongsTo(Story::class, 'story_id');
    }

    public function sender(): BelongsTo
    {
        return $this->belongsTo(User::class, 'sender_id');
    }

    public function toApiArray(User $viewer, User $peer): array
    {
        return [
            'id' => $this->id,
            'fromMe' => (int) $this->sender_id === (int) $viewer->id,
            'text' => $this->body,
            'sentAt' => $this->created_at?->toIso8601String(),
            'sender' => $this->sender?->name ?? '',
            'peer' => $peer->name,
            'conversationId' => (int) $this->conversation_id,
            'storyId' => $this->story_id,
            // A preview while the story still exists; null once it expired.
            'story' => $this->story_id !== null && $this->story !== null ? [
                'id' => $this->story->id,
                'imageUrl' => MediaPublicUrl::rewrite($this->story->image_url),
                'text' => $this->story->text,
                'authorName' => $this->story->author_name,
            ] : null,
        ];
    }
}
