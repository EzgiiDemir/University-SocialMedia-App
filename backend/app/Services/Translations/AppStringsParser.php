<?php

namespace App\Services\Translations;

/**
 * Reads the Flutter app's compiled string table.
 *
 * The app ships a complete reviewed copy of every string in
 * `lib/core/l10n/app_strings.dart`, and the panel manages the same keys.
 * Two things need to read that file — the one-off import, and the test that
 * checks the two have not drifted apart — so the parsing lives here rather
 * than being written twice with two slightly different regexes.
 *
 * Parsing Dart source is not elegant, and it is still the right call: the
 * file is the artefact that exists, and adding a build step to the app just
 * to emit JSON for this would be more moving parts than the job needs.
 */
class AppStringsParser
{
    /**
     * Where the app's table lives, relative to the backend.
     */
    public static function defaultPath(): string
    {
        return base_path('../frontend/lib/core/l10n/app_strings.dart');
    }

    /**
     * Every key in the table, with the text for each locale it declares.
     *
     * Two Dart details matter here. A long string is written as adjacent
     * literals ('first half ' 'second half'), which Dart joins into one; the
     * first parser kept only the first literal, so every wrapped string was
     * imported cut off mid-sentence and served that way. And an entry is
     * found by its key header, not by scanning to the next "},", because a
     * placeholder followed by a comma ("{name}, ...") also contains "},".
     *
     * @return array<string, array<string, string>>
     */
    public static function parse(string $source): array
    {
        if (! preg_match_all("/'([a-z0-9_]+)'\s*:\s*\{/u", $source, $heads, PREG_SET_ORDER | PREG_OFFSET_CAPTURE)) {
            return [];
        }

        // One Dart string literal, single- or double-quoted, escapes included.
        $literal = '(?:\'(?:[^\'\\\\]|\\\\.)*\'|"(?:[^"\\\\]|\\\\.)*")';
        $out = [];

        foreach ($heads as $i => $head) {
            $key = $head[1][0];
            $start = $head[0][1] + strlen($head[0][0]);
            $end = isset($heads[$i + 1]) ? $heads[$i + 1][0][1] : strlen($source);
            $body = substr($source, $start, $end - $start);

            if (! preg_match_all(
                "/AppLanguage\.(tr|en|ru)\s*:\s*((?:{$literal}\s*)+)/su",
                $body,
                $pairs,
                PREG_SET_ORDER,
            )) {
                continue;
            }

            $values = [];
            foreach ($pairs as [$_, $locale, $literals]) {
                preg_match_all("/{$literal}/su", $literals, $parts);
                $values[$locale] = implode('', array_map(
                    static fn (string $part): string => self::unescape(substr($part, 1, -1)),
                    $parts[0],
                ));
            }

            $out[$key] = $values;
        }

        return $out;
    }

    /**
     * @return array<string, array<string, string>>
     */
    public static function parseFile(?string $path = null): array
    {
        $path ??= self::defaultPath();

        return is_file($path) ? self::parse((string) file_get_contents($path)) : [];
    }

    private static function unescape(string $value): string
    {
        return str_replace(
            ['\\n', "\\'", '\\"', '\\$', '\\\\'],
            ["\n", "'", '"', '$', '\\'],
            $value,
        );
    }
}
