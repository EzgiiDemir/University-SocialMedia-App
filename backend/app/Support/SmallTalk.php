<?php

namespace App\Support;

/**
 * Greetings, thanks and goodbyes, answered without retrieval or a model.
 *
 * "merhaba" used to go the whole way: no task pattern matched, so the legacy
 * path ran the place, event and service lookups, triggered web research,
 * built the ~7,000-token prompt and called the model — eight seconds, and
 * the reply came back with three unrelated "sources" attached. A greeting
 * carries no question, so there is nothing to look up and nothing to cite.
 *
 * Only a message that is entirely small talk matches. "merhaba, kütüphane
 * nerede?" is a question with a greeting in front of it and goes on as one.
 */
final class SmallTalk
{
    /**
     * Whole-message phrases, folded (lowercase, Turkish letters to ASCII,
     * punctuation removed), mapped to [language, kind].
     *
     * @var array<string, array{0: string, 1: string}>
     */
    private const PHRASES = [
        'merhaba' => ['tr', 'greeting'], 'merhabalar' => ['tr', 'greeting'], 'mrb' => ['tr', 'greeting'],
        'selam' => ['tr', 'greeting'], 'selamlar' => ['tr', 'greeting'], 'slm' => ['tr', 'greeting'],
        'selamun aleykum' => ['tr', 'greeting'], 'gunaydin' => ['tr', 'greeting'],
        'iyi gunler' => ['tr', 'greeting'], 'iyi aksamlar' => ['tr', 'greeting'], 'tunaydin' => ['tr', 'greeting'],
        'nasilsin' => ['tr', 'how_are_you'], 'naber' => ['tr', 'how_are_you'], 'ne haber' => ['tr', 'how_are_you'],
        'merhaba nasilsin' => ['tr', 'how_are_you'], 'selam nasilsin' => ['tr', 'how_are_you'], 'iyi misin' => ['tr', 'how_are_you'],
        'tesekkurler' => ['tr', 'thanks'], 'tesekkur ederim' => ['tr', 'thanks'], 'cok tesekkurler' => ['tr', 'thanks'],
        'cok tesekkur ederim' => ['tr', 'thanks'], 'sagol' => ['tr', 'thanks'], 'sag ol' => ['tr', 'thanks'],
        'sagolun' => ['tr', 'thanks'], 'eyvallah' => ['tr', 'thanks'], 'tsk' => ['tr', 'thanks'], 'tskler' => ['tr', 'thanks'],
        'gorusuruz' => ['tr', 'bye'], 'hosca kal' => ['tr', 'bye'], 'hoscakal' => ['tr', 'bye'], 'iyi geceler' => ['tr', 'bye'],
        'hi' => ['en', 'greeting'], 'hello' => ['en', 'greeting'], 'hey' => ['en', 'greeting'], 'hey there' => ['en', 'greeting'],
        'hi there' => ['en', 'greeting'], 'good morning' => ['en', 'greeting'], 'good afternoon' => ['en', 'greeting'],
        'good evening' => ['en', 'greeting'],
        'how are you' => ['en', 'how_are_you'], 'hi how are you' => ['en', 'how_are_you'], 'hello how are you' => ['en', 'how_are_you'],
        'thanks' => ['en', 'thanks'], 'thank you' => ['en', 'thanks'], 'thanks a lot' => ['en', 'thanks'],
        'thank you so much' => ['en', 'thanks'], 'thx' => ['en', 'thanks'], 'ty' => ['en', 'thanks'],
        'bye' => ['en', 'bye'], 'goodbye' => ['en', 'bye'], 'see you' => ['en', 'bye'],
        'привет' => ['ru', 'greeting'], 'здравствуйте' => ['ru', 'greeting'], 'здравствуй' => ['ru', 'greeting'],
        'добрый день' => ['ru', 'greeting'], 'доброе утро' => ['ru', 'greeting'], 'добрый вечер' => ['ru', 'greeting'],
        'как дела' => ['ru', 'how_are_you'], 'привет как дела' => ['ru', 'how_are_you'],
        'спасибо' => ['ru', 'thanks'], 'спасибо большое' => ['ru', 'thanks'], 'большое спасибо' => ['ru', 'thanks'],
        'благодарю' => ['ru', 'thanks'],
        'пока' => ['ru', 'bye'], 'до свидания' => ['ru', 'bye'],
    ];

    /** @var array<string, array<string, string>> */
    private const REPLIES = [
        'greeting' => [
            'tr' => 'Merhaba! Ben AICAD. Kampüsteki yerler, etkinlikler, kulüpler, hizmetler ve akademik konular hakkındaki sorularını yanıtlayabilirim. Ne öğrenmek istersin?',
            'en' => "Hi! I'm AICAD. I can answer your questions about campus places, events, clubs, services and academic matters. What would you like to know?",
            'ru' => 'Привет! Я AICAD. Могу ответить на вопросы о местах кампуса, мероприятиях, клубах, услугах и учёбе. Что вас интересует?',
        ],
        'how_are_you' => [
            'tr' => 'İyiyim, teşekkür ederim! Kampüsle ilgili ne öğrenmek istersin?',
            'en' => "I'm doing well, thanks! What would you like to know about campus?",
            'ru' => 'Всё хорошо, спасибо! Что вы хотите узнать о кампусе?',
        ],
        'thanks' => [
            'tr' => 'Rica ederim! Başka bir sorun olursa buradayım.',
            'en' => "You're welcome! I'm here if you have another question.",
            'ru' => 'Пожалуйста! Если появятся вопросы — я здесь.',
        ],
        'bye' => [
            'tr' => 'Görüşmek üzere! İhtiyacın olduğunda buradayım.',
            'en' => "See you! I'm here whenever you need me.",
            'ru' => 'До встречи! Обращайтесь в любое время.',
        ],
    ];

    /** The reply when the whole message is small talk, otherwise null. */
    public static function reply(string $message): ?string
    {
        $folded = self::fold($message);
        // "merhaba aicad", "thanks aicad": addressing the assistant by name.
        $folded = trim((string) preg_replace('/\s*\baicad\b\s*/u', ' ', $folded));
        $match = self::PHRASES[$folded] ?? null;

        return $match === null ? null : self::REPLIES[$match[1]][$match[0]];
    }

    private static function fold(string $text): string
    {
        $text = mb_strtolower(trim($text), 'UTF-8');
        $text = strtr($text, ['ı' => 'i', 'ğ' => 'g', 'ü' => 'u', 'ş' => 's', 'ö' => 'o', 'ç' => 'c', 'â' => 'a', 'î' => 'i', 'û' => 'u']);
        // Punctuation and emoji go; letters (any script), digits and spaces stay.
        $text = (string) preg_replace('/[^\p{L}\p{N}\s]+/u', ' ', $text);

        return trim((string) preg_replace('/\s+/u', ' ', $text));
    }
}
