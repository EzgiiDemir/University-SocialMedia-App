<?php

namespace App\Services\Integrations;

use App\Models\AppSetting;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Schema;
use Throwable;

/**
 * Database-backed integration configuration edited from Filament.
 *
 * Deployment environment values remain the fallback. Admin overrides are
 * applied to Laravel's runtime config and secret values are encrypted before
 * they enter app_settings. Secret fields are deliberately write-only.
 */
class IntegrationSettings
{
    private const PREFIX = 'integration.config.';

    /** @var array<string, list<string>> */
    private const CONFIG_PATHS = [
        'CAMPUS_DIRECTORY_BASE_URL' => ['services.campus_directory.base_url'],
        'CAMPUS_DIRECTORY_API_KEY' => ['services.campus_directory.api_key'],
        'GROQ_API_KEY' => ['services.groq.key', 'ai.providers.groq.api_key'],
        'GROQ_CHAT_MODEL' => ['services.groq.chat_model', 'ai.providers.groq.model'],
        'GROQ_VISION_MODEL' => ['services.groq.vision_model'],
        'ENTRA_TENANT_ID' => ['services.entra.tenant_id'],
        'ENTRA_CLIENT_ID' => ['services.entra.client_id'],
        'ENTRA_CLIENT_SECRET' => ['services.entra.client_secret'],
        'ENTRA_REDIRECT_URI' => ['services.entra.redirect_uri'],
        'ENTRA_WEB_REDIRECT_URI' => ['services.entra.web_redirect_uri'],
        'ENTRA_WEB_RETURN_URL' => ['services.entra.web_return_url'],
        'ENTRA_ROLE_MAP' => ['services.entra.role_map'],
        'AD_HOST' => ['services.active_directory.host'],
        'AD_PORT' => ['services.active_directory.port'],
        'AD_ENCRYPTION' => ['services.active_directory.encryption'],
        'AD_BASE_DN' => ['services.active_directory.base_dn'],
        'AD_BIND_DN' => ['services.active_directory.bind_dn'],
        'AD_BIND_PASSWORD' => ['services.active_directory.bind_password'],
        'AD_USER_FILTER' => ['services.active_directory.user_filter'],
        'AD_EMAIL_ATTRIBUTE' => ['services.active_directory.email_attribute'],
        'AD_NAME_ATTRIBUTE' => ['services.active_directory.name_attribute'],
        'AD_ROLE_MAP' => ['services.active_directory.role_map'],
        'ROUTING_BASE_URL' => ['services.routing.base_url'],
        'ROUTING_DRIVING_BASE_URL' => ['services.routing.driving_base_url'],
        'ROUTING_VERIFY_SSL' => ['services.routing.verify_ssl'],
        'OPENAI_API_KEY' => ['services.moderation.openai_key'],
        'MODERATION_OPENAI_ENABLED' => ['services.moderation.enabled'],
        'MODERATION_ENDPOINT' => ['services.moderation.endpoint'],
        'FIREBASE_PROJECT_ID' => ['services.fcm.project_id'],
        'FIREBASE_CLIENT_EMAIL' => ['services.fcm.client_email'],
        'FIREBASE_PRIVATE_KEY' => ['services.fcm.private_key'],
        'FCM_REQUIRED' => ['services.fcm.required'],
        'MAIL_MAILER' => ['mail.default'],
        'MAIL_HOST' => ['mail.mailers.smtp.host'],
        'MAIL_PORT' => ['mail.mailers.smtp.port'],
        'MAIL_USERNAME' => ['mail.mailers.smtp.username'],
        'MAIL_PASSWORD' => ['mail.mailers.smtp.password'],
        'MAIL_FROM_ADDRESS' => ['mail.from.address'],
        'KNOWLEDGE_CRAWLER_ENABLED' => ['knowledge.enabled'],
        'KNOWLEDGE_REFRESH_HOURS' => ['knowledge.refresh_after_hours'],
        'KNOWLEDGE_MAX_PAGES' => ['knowledge.max_pages'],
        'LOCAL_AI_BASE_URL' => ['ai.providers.local.base_url'],
        'LOCAL_AI_MODEL' => ['ai.providers.local.model'],
        'BROADCAST_CONNECTION' => ['broadcasting.default'],
        'REVERB_HOST' => ['broadcasting.connections.reverb.options.host', 'reverb.servers.reverb.hostname'],
        'REVERB_APP_KEY' => ['broadcasting.connections.reverb.key', 'reverb.apps.apps.0.key'],
        'REVERB_APP_SECRET' => ['broadcasting.connections.reverb.secret', 'reverb.apps.apps.0.secret'],
        'REVERB_APP_ID' => ['broadcasting.connections.reverb.app_id', 'reverb.apps.apps.0.app_id'],
        'REVERB_PORT' => ['broadcasting.connections.reverb.options.port', 'reverb.apps.apps.0.options.port'],
        'REVERB_SCHEME' => ['broadcasting.connections.reverb.options.scheme', 'reverb.apps.apps.0.options.scheme'],
        'LOG_CHANNEL' => ['logging.default'],
        'LOG_LEVEL' => [
            'logging.channels.single.level',
            'logging.channels.daily.level',
            'logging.channels.slack.level',
            'logging.channels.syslog.level',
            'logging.channels.errorlog.level',
        ],
    ];

    /** @var array<string, string> */
    private const ENTRA_STORAGE = [
        'ENTRA_TENANT_ID' => 'entra.tenantId',
        'ENTRA_CLIENT_ID' => 'entra.clientId',
        'ENTRA_REDIRECT_URI' => 'entra.redirectUri',
    ];

    /** @return list<array{key:string,label:string,value:string,secret:bool,type:string,configured:bool}> */
    public function fieldsFor(IntegrationDefinition $definition): array
    {
        if ($definition->key === 'wordpress') {
            return [
                $this->customField('WORDPRESS_SITE_URL', 'wordpress.siteUrl', 'WordPress Site URL', false),
                $this->customField('WORDPRESS_API_TOKEN', 'wordpress.apiToken', 'WordPress API Token', true),
            ];
        }

        $fields = [];
        foreach ($definition->envKeys as $envKey) {
            if (! isset(self::CONFIG_PATHS[$envKey])) {
                continue;
            }
            $secret = $this->isSecret($envKey);
            $current = $this->currentValue($envKey);
            $fields[] = [
                'key' => $envKey,
                'label' => str_replace('_', ' ', $envKey),
                'value' => $secret ? '' : $this->stringValue($current),
                'secret' => $secret,
                'type' => $this->type($envKey),
                'configured' => $current !== null && $this->stringValue($current) !== '',
            ];
        }

        return $fields;
    }

    public function hasFields(IntegrationDefinition $definition): bool
    {
        return $this->fieldsFor($definition) !== [];
    }

    /** @param array<string, mixed> $values */
    public function save(IntegrationDefinition $definition, array $values): void
    {
        foreach ($this->fieldsFor($definition) as $field) {
            $key = $field['key'];
            if (! array_key_exists($key, $values)) {
                continue;
            }
            $value = is_scalar($values[$key]) ? trim((string) $values[$key]) : '';

            // An empty secret input means "keep the current secret". This is
            // what keeps credentials write-only while still allowing updates.
            if ($field['secret'] && $value === '') {
                continue;
            }

            if ($definition->key === 'wordpress') {
                $storageKey = $key === 'WORDPRESS_SITE_URL' ? 'wordpress.siteUrl' : 'wordpress.apiToken';
                AppSetting::setValue($storageKey, $value === '' ? null : $value);

                continue;
            }

            $storageKey = self::ENTRA_STORAGE[$key] ?? self::PREFIX.$key;
            if ($value === '') {
                AppSetting::setValue($storageKey, null);

                continue;
            }

            AppSetting::setValue(
                $storageKey,
                $field['secret'] ? 'encrypted:'.Crypt::encryptString($value) : $value,
            );
            $this->apply($key, $value);
        }
    }

    /** Apply saved overrides early in every web/queue/command process. */
    public function bootOverrides(): void
    {
        try {
            if (! Schema::hasTable('app_settings')) {
                return;
            }
            foreach (array_keys(self::CONFIG_PATHS) as $envKey) {
                $value = $this->storedValue($envKey);
                if ($value !== null && $value !== '') {
                    $this->apply($envKey, $value);
                }
            }
        } catch (Throwable) {
            // Migrations and first boot must remain possible before a database
            // connection or app_settings table exists.
        }
    }

    private function customField(string $key, string $storageKey, string $label, bool $secret): array
    {
        $current = AppSetting::getValue($storageKey);

        return [
            'key' => $key,
            'label' => $label,
            'value' => $secret ? '' : ($current ?? ''),
            'secret' => $secret,
            'type' => 'text',
            'configured' => filled($current),
        ];
    }

    private function currentValue(string $envKey): mixed
    {
        $stored = $this->storedValue($envKey);
        if ($stored !== null) {
            return $stored;
        }

        return config(self::CONFIG_PATHS[$envKey][0]);
    }

    private function storedValue(string $envKey): ?string
    {
        $storageKey = self::ENTRA_STORAGE[$envKey] ?? self::PREFIX.$envKey;
        $value = AppSetting::getValue($storageKey);
        if ($value === null || $value === '') {
            return null;
        }
        if (str_starts_with($value, 'encrypted:')) {
            try {
                return Crypt::decryptString(substr($value, 10));
            } catch (Throwable) {
                return null;
            }
        }

        return $value;
    }

    private function apply(string $envKey, string $value): void
    {
        $cast = $this->cast($envKey, $value);
        foreach (self::CONFIG_PATHS[$envKey] as $path) {
            config()->set($path, $cast);
        }
    }

    private function cast(string $key, string $value): mixed
    {
        return match ($this->type($key)) {
            'boolean' => filter_var($value, FILTER_VALIDATE_BOOLEAN),
            'number' => (int) $value,
            default => $value,
        };
    }

    private function type(string $key): string
    {
        if (str_ends_with($key, '_ENABLED') || str_ends_with($key, '_REQUIRED') || str_ends_with($key, '_VERIFY_SSL')) {
            return 'boolean';
        }
        if (str_ends_with($key, '_PORT') || str_ends_with($key, '_HOURS') || str_ends_with($key, '_PAGES')) {
            return 'number';
        }

        return 'text';
    }

    private function isSecret(string $key): bool
    {
        return str_contains($key, 'API_KEY')
            || str_contains($key, 'PRIVATE_KEY')
            || str_contains($key, 'PASSWORD')
            || str_contains($key, 'SECRET')
            || str_contains($key, 'TOKEN');
    }

    private function stringValue(mixed $value): string
    {
        if (is_bool($value)) {
            return $value ? 'true' : 'false';
        }

        return is_scalar($value) ? (string) $value : '';
    }
}
