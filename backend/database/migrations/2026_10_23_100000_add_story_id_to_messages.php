<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * A direct message can answer a story: the reply and the quick reactions in
 * the story viewer are ordinary messages that remember which story they
 * were about, so the recipient sees "replied to your story" with a preview.
 *
 * Additive and nullable. Stories are purged after 24 hours; the reference is
 * cleared then (nullOnDelete) and the message itself stays.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('messages', function (Blueprint $table) {
            $table->string('story_id')->nullable();
            $table->foreign('story_id')->references('id')->on('stories')->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('messages', function (Blueprint $table) {
            $table->dropForeign(['story_id']);
            $table->dropColumn('story_id');
        });
    }
};
