<?php

namespace App\Services;

use RuntimeException;

/**
 * Authenticates against on-prem Active Directory over LDAP(S).
 *
 * The read-only bind account finds one user; a second bind as that user's DN
 * verifies the supplied password. Neither password is persisted or logged.
 */
class ActiveDirectoryAuthenticator
{
    /** @return array{email:string,name:string,groups:list<string>}|null */
    public function authenticate(string $identifier, string $password): ?array
    {
        if (! $this->configured() || $password === '') {
            return null;
        }

        $connection = $this->connect();
        try {
            if (! @ldap_bind($connection, $this->bindDn(), $this->bindPassword())) {
                throw new RuntimeException('Active Directory service bind failed.');
            }

            $emailAttribute = (string) config('services.active_directory.email_attribute', 'mail');
            $nameAttribute = (string) config('services.active_directory.name_attribute', 'displayName');
            $search = @ldap_search(
                $connection,
                $this->baseDn(),
                $this->userFilter($identifier),
                array_values(array_unique([$emailAttribute, $nameAttribute, 'memberOf'])),
                0,
                2,
                8,
            );
            if ($search === false) {
                throw new RuntimeException('Active Directory search failed.');
            }

            $entries = ldap_get_entries($connection, $search);
            if (($entries['count'] ?? 0) !== 1 || ! isset($entries[0]['dn'])) {
                return null;
            }
            $entry = $entries[0];

            if (! @ldap_bind($connection, (string) $entry['dn'], $password)) {
                return null;
            }

            $email = strtolower(trim($this->attribute($entry, $emailAttribute)));
            if ($email === '' || ! $this->emailDomainAllowed($email)) {
                return null;
            }
            $name = trim($this->attribute($entry, $nameAttribute));

            return [
                'email' => $email,
                'name' => $name !== '' ? $name : (strstr($email, '@', true) ?: $email),
                'groups' => $this->groupNames($entry),
            ];
        } finally {
            @ldap_unbind($connection);
        }
    }

    public function configured(): bool
    {
        return trim((string) config('services.active_directory.host')) !== ''
            && $this->baseDn() !== ''
            && $this->bindDn() !== ''
            && $this->bindPassword() !== '';
    }

    public function testConnection(): void
    {
        if (! $this->configured()) {
            throw new RuntimeException('Active Directory configuration is incomplete.');
        }
        $connection = $this->connect();
        try {
            if (! @ldap_bind($connection, $this->bindDn(), $this->bindPassword())) {
                throw new RuntimeException('Active Directory service bind failed.');
            }
        } finally {
            @ldap_unbind($connection);
        }
    }

    /** @return mixed */
    private function connect(): mixed
    {
        if (! extension_loaded('ldap')) {
            throw new RuntimeException('PHP LDAP extension is not installed.');
        }

        $encryption = strtolower(trim((string) config('services.active_directory.encryption', 'tls')));
        if (app()->environment('production') && ! in_array($encryption, ['tls', 'ldaps'], true)) {
            throw new RuntimeException('Unencrypted Active Directory connections are refused in production.');
        }

        $host = trim((string) config('services.active_directory.host'));
        $port = (int) config('services.active_directory.port', $encryption === 'ldaps' ? 636 : 389);
        $uri = ($encryption === 'ldaps' ? 'ldaps://' : 'ldap://').$host.':'.$port;
        $connection = @ldap_connect($uri);
        if ($connection === false) {
            throw new RuntimeException('Active Directory connection could not be created.');
        }

        ldap_set_option($connection, LDAP_OPT_PROTOCOL_VERSION, 3);
        ldap_set_option($connection, LDAP_OPT_REFERRALS, 0);
        ldap_set_option($connection, LDAP_OPT_NETWORK_TIMEOUT, 8);
        if ($encryption === 'tls' && ! @ldap_start_tls($connection)) {
            throw new RuntimeException('Active Directory StartTLS negotiation failed.');
        }

        return $connection;
    }

    private function userFilter(string $identifier): string
    {
        $identity = strtolower(trim($identifier));
        $username = strstr($identity, '@', true) ?: $identity;
        $template = (string) config(
            'services.active_directory.user_filter',
            '(|(mail={identity})(userPrincipalName={identity})(sAMAccountName={username}))',
        );

        return strtr($template, [
            '{identity}' => ldap_escape($identity, '', LDAP_ESCAPE_FILTER),
            '{username}' => ldap_escape($username, '', LDAP_ESCAPE_FILTER),
        ]);
    }

    /** @param array<string|int, mixed> $entry */
    private function attribute(array $entry, string $name): string
    {
        $value = $entry[strtolower($name)][0] ?? $entry[$name][0] ?? '';

        return is_string($value) ? $value : '';
    }

    /**
     * Common names of the groups the directory says the user belongs to,
     * e.g. "CN=Staff,OU=Groups,DC=arucad,DC=edu,DC=tr" => "Staff".
     *
     * @param  array<string|int, mixed>  $entry
     * @return list<string>
     */
    private function groupNames(array $entry): array
    {
        $names = [];
        foreach ((array) ($entry['memberof'] ?? []) as $key => $dn) {
            if ($key === 'count' || ! is_string($dn)) {
                continue;
            }
            if (preg_match('/^CN=((?:\\\\.|[^,\\\\])+)/i', $dn, $m) === 1) {
                $names[] = stripslashes($m[1]);
            }
        }

        return $names;
    }

    private function bindDn(): string
    {
        return trim((string) config('services.active_directory.bind_dn'));
    }

    private function bindPassword(): string
    {
        return (string) config('services.active_directory.bind_password');
    }

    private function baseDn(): string
    {
        return trim((string) config('services.active_directory.base_dn'));
    }

    private function emailDomainAllowed(string $email): bool
    {
        foreach ((array) config('auth.allowed_email_domains', []) as $domain) {
            $domain = strtolower(trim((string) $domain));
            if ($domain !== '' && str_ends_with($email, $domain)) {
                return true;
            }
        }

        return false;
    }
}
