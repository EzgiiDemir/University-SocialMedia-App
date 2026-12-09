<?php

namespace App\Models;

use App\Models\Concerns\HasPublicModerationScope;
use App\Support\SocialAudience;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Story extends Model
{
    use HasPublicModerationScope;

    public $incrementing = false;

    protected $keyType = 'string';

    public $timestamps = false;

    protected $fillable = [
        'id', 'author_id', 'author_name', 'text', 'image_url', 'media_mime_type', 'background_color_value',
        'style_json', 'visibility', 'created_at', 'moderation_status',
    ];

    protected function casts(): array
    {
        return [
            'author_id' => 'integer',
            'created_at' => 'datetime',
            'style_json' => 'array',
        ];
    }

    /**
     * Stories [$me] may see: the last 24 hours, within each story's audience,
     * and a private profile's only to its followers. Shared by the story
     * list and story replies, so a reply can never reach a story the
     * sender could not open.
     */
    public function scopeVisibleTo(Builder $query, User $me): Builder
    {
        $query->where('created_at', '>=', now()->subDay());
        SocialAudience::constrainStories($query, $me);

        return $query->where(function ($q) use ($me) {
            $q->where('author_id', $me->id)
                ->orWhereDoesntHave('user', fn ($u) => $u->where('is_private_profile', true))
                ->orWhereHas('user', function ($u) use ($me) {
                    $u->where('is_private_profile', true)
                        ->whereHas('followers', fn ($f) => $f->where('users.id', $me->id));
                });
        });
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'author_id');
    }

    public function views(): HasMany
    {
        return $this->hasMany(StoryView::class, 'story_id');
    }
}
