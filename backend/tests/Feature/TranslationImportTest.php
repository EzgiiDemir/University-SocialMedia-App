<?php

namespace Tests\Feature;

use App\Models\Translation;
use App\Models\TranslationKey;
use App\Services\Translations\AppStringsParser;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * The import from app_strings.dart is what fills the panel catalogue, and a
 * published catalogue value overrides the app's own text. So a parsing slip
 * here is shown to every student: the first parser kept only the first of
 * Dart's adjacent literals, and the privacy screen went live reading "We are
 * committed to providing students with a safe and".
 */
class TranslationImportTest extends TestCase
{
    use RefreshDatabase;

    private const DART = <<<'DART'
    'wrapped_key': {
      AppLanguage.tr: 'Öğrencilere güvenli ve saygılı bir topluluk sunmayı '
          'taahhüt ediyoruz.',
      AppLanguage.en: 'We are committed to providing students with a safe and '
          "respectful community.",
      AppLanguage.ru: 'Мы стремимся дать студентам безопасное и уважительное '
          'сообщество.'
    },
    'placeholder_key': {
      AppLanguage.tr: '{name}, hoş geldin',
      AppLanguage.en: '{name}, welcome — it\'s \$5',
      AppLanguage.ru: '{name}, добро пожаловать'
    },
DART;

    public function test_adjacent_dart_literals_are_joined_into_one_string(): void
    {
        $parsed = AppStringsParser::parse(self::DART);

        $this->assertSame(
            'We are committed to providing students with a safe and respectful community.',
            $parsed['wrapped_key']['en'],
        );
        $this->assertSame('Мы стремимся дать студентам безопасное и уважительное сообщество.', $parsed['wrapped_key']['ru']);
    }

    public function test_a_placeholder_followed_by_a_comma_does_not_end_the_entry(): void
    {
        $parsed = AppStringsParser::parse(self::DART);

        $this->assertSame('{name}, hoş geldin', $parsed['placeholder_key']['tr']);
        $this->assertSame('{name}, welcome — it\'s $5', $parsed['placeholder_key']['en']);
        $this->assertSame('{name}, добро пожаловать', $parsed['placeholder_key']['ru']);
    }

    public function test_a_value_the_import_cut_off_is_repaired(): void
    {
        $this->translation('wrapped_key', 'en', 'We are committed to providing students with a safe and ', 'translations:import');

        $this->import();

        $this->assertSame(
            'We are committed to providing students with a safe and respectful community.',
            $this->published('wrapped_key', 'en'),
        );
    }

    public function test_a_value_published_from_the_panel_is_never_overwritten(): void
    {
        $this->translation('wrapped_key', 'en', 'Wording chosen by the communications office.', 'editor@arucad.edu.tr');

        $this->import();

        $this->assertSame('Wording chosen by the communications office.', $this->published('wrapped_key', 'en'));
    }

    public function test_an_unpublished_human_draft_is_not_overwritten(): void
    {
        $row = $this->translation('wrapped_key', 'en', 'We are committed to providing students with a safe and ', 'translations:import');
        $row->update(['draft' => 'A draft someone is still working on.']);

        $this->import();

        $row->refresh();
        $this->assertSame('A draft someone is still working on.', $row->draft);
        $this->assertSame('We are committed to providing students with a safe and ', $row->published);
    }

    private function import(): void
    {
        $path = tempnam(sys_get_temp_dir(), 'app_strings').'.dart';
        file_put_contents($path, self::DART);

        try {
            $this->artisan('translations:import', ['--path' => $path, '--publish' => true])->assertSuccessful();
        } finally {
            @unlink($path);
        }
    }

    private function translation(string $key, string $locale, string $value, string $actor): Translation
    {
        $model = TranslationKey::firstOrCreate(['key' => $key], ['area' => 'test']);

        return Translation::create([
            'translation_key_id' => $model->id,
            'locale' => $locale,
            'draft' => $value,
            'published' => $value,
            'published_at' => now(),
            'updated_by' => $actor,
        ]);
    }

    private function published(string $key, string $locale): ?string
    {
        return Translation::query()
            ->whereHas('translationKey', fn ($q) => $q->where('key', $key))
            ->where('locale', $locale)
            ->value('published');
    }
}
