<?php

namespace App\Services;

use App\Models\RoleAssignment;
use App\Models\User;

/**
 * Turns the role labels an identity provider vouches for (Entra app roles,
 * Active Directory group names) into the app's own role_assignments row.
 *
 * Three rules keep this safe:
 *  - only roles the app already defines are ever granted;
 *  - an assignment an administrator made by hand is never overwritten;
 *  - an assignment this class made is removed again when the provider stops
 *    vouching for it, so taking someone out of a group demotes them.
 * A provider label that maps to nothing leaves the person a plain student.
 */
class ExternalRoleSync
{
    /** `assigned_by` value that marks a row as owned by this sync. */
    public const SOURCE = 'sso';

    /**
     * @param  list<string>  $labels  role/group names from the verified token or directory entry
     * @param  array<string, string>|string|null  $map  label => app role (array, or JSON from the admin panel)
     */
    public function sync(User $user, array $labels, array|string|null $map): void
    {
        $role = $this->resolve($labels, $this->parseMap($map));
        $existing = RoleAssignment::find($user->email);

        if ($existing !== null && $existing->assigned_by !== self::SOURCE) {
            return;
        }

        if ($role === null) {
            $existing?->delete();

            return;
        }

        RoleAssignment::updateOrCreate(
            ['email' => $user->email],
            ['role' => $role, 'assigned_by' => self::SOURCE, 'assigned_at' => now()],
        );
    }

    /**
     * @param  list<string>  $labels
     * @param  array<string, string>  $map  keys lower-cased
     */
    public function resolve(array $labels, array $map): ?string
    {
        $granted = [];
        foreach ($labels as $label) {
            $role = $map[strtolower(trim($label))] ?? null;
            if ($role !== null && in_array($role, GranularPermissions::ROLES, true)) {
                $granted[] = $role;
            }
        }
        if ($granted === []) {
            return null;
        }

        // ROLES is ordered most to least privileged: when someone carries
        // several labels, the strongest one wins deterministically.
        usort($granted, fn (string $a, string $b) => array_search($a, GranularPermissions::ROLES, true)
            <=> array_search($b, GranularPermissions::ROLES, true));

        return $granted[0];
    }

    /** @return array<string, string> */
    public function parseMap(array|string|null $map): array
    {
        if (is_string($map)) {
            $decoded = json_decode($map, true);
            $map = is_array($decoded) ? $decoded : [];
        }

        $out = [];
        foreach ($map ?? [] as $label => $role) {
            if (is_string($label) && is_string($role)) {
                $out[strtolower(trim($label))] = trim($role);
            }
        }

        return $out;
    }
}
