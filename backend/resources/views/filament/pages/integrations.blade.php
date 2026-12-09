{{--
    Integrations. One card per provider.

    Deliberately cards rather than a Filament table: every row carries four
    timestamps plus two actions, which a table compresses into unreadable
    columns on a laptop. Nothing here renders a credential — the only
    secret-derived value is `secretMasked`, which the registry has already
    reduced to a masked tail.
--}}
<x-filament-panels::page>
    <div class="grid grid-cols-1 gap-4 md:grid-cols-2 xl:grid-cols-3">
        @foreach ($this->rows as $row)
            @php($badge = $this->statusBadge($row['status']))
            <x-filament::section class="h-full">
                <x-slot name="heading">
                    <div class="flex items-start justify-between gap-3">
                        <span>{{ $row['name'] }}</span>
                        <x-filament::badge :color="$badge['color']">{{ $badge['label'] }}</x-filament::badge>
                    </div>
                </x-slot>

                <p class="text-sm text-gray-500 dark:text-gray-400">
                    {{ $row['description'] }}
                </p>

                <dl class="mt-4 space-y-1.5 text-sm">
                    <div class="flex justify-between gap-3">
                        <dt class="text-gray-500 dark:text-gray-400">{{ __('panel.integrations.last_test') }}</dt>
                        <dd class="text-gray-900 dark:text-gray-100">{{ $this->human($row['lastTestAt']) }}</dd>
                    </div>
                    <div class="flex justify-between gap-3">
                        <dt class="text-gray-500 dark:text-gray-400">{{ __('panel.integrations.last_success') }}</dt>
                        <dd class="text-gray-900 dark:text-gray-100">{{ $this->human($row['lastSuccessAt']) }}</dd>
                    </div>
                    @if ($row['secretMasked'])
                        <div class="flex justify-between gap-3">
                            <dt class="text-gray-500 dark:text-gray-400">{{ __('panel.integrations.secret') }}</dt>
                            <dd class="font-mono text-gray-900 dark:text-gray-100">{{ $row['secretMasked'] }}</dd>
                        </div>
                    @endif
                    <div class="flex justify-between gap-3">
                        <dt class="text-gray-500 dark:text-gray-400">{{ __('panel.integrations.managed_via') }}</dt>
                        <dd class="text-gray-900 dark:text-gray-100">
                            {{ $row['managedVia'] === 'admin'
                                ? __('panel.integrations.managed_admin')
                                : __('panel.integrations.managed_env') }}
                        </dd>
                    </div>
                </dl>

                @if ($row['lastError'])
                    {{-- Operator-facing text only; the technical detail is in the server log. --}}
                    <p class="mt-3 rounded-md bg-danger-50 px-3 py-2 text-sm text-danger-700 dark:bg-danger-400/10 dark:text-danger-400">
                        {{ $row['lastError'] }}
                    </p>
                @endif

                @if (! $row['configured'] && count($row['envKeys']))
                    {{-- Names of the variables to set. Never their values. --}}
                    <div class="mt-3 text-xs text-gray-500 dark:text-gray-400">
                        {{ __('panel.integrations.needs_env') }}
                        <span class="font-mono">{{ implode(', ', $row['envKeys']) }}</span>
                    </div>
                @endif

                @if (! $row['remotelyTestable'])
                    <p class="mt-3 text-xs text-gray-500 dark:text-gray-400">
                        {{ __('panel.integrations.no_live_test') }}
                    </p>
                @endif

                @if ($this->canManage())
                    @if ($this->editingKey === $row['key'])
                        <div class="mt-4 space-y-3 rounded-lg bg-gray-50 p-3 dark:bg-white/5">
                            @foreach ($this->editFields as $field)
                                <div wire:key="integration-field-{{ $row['key'] }}-{{ $field['key'] }}">
                                    <label class="mb-1 block text-xs font-medium text-gray-700 dark:text-gray-300">
                                        {{ $field['label'] }}
                                    </label>
                                    @if ($field['type'] === 'boolean')
                                        <select wire:model="editValues.{{ $field['key'] }}"
                                            class="w-full rounded-lg border-gray-300 bg-white text-sm shadow-sm dark:border-white/10 dark:bg-gray-900">
                                            <option value="true">true</option>
                                            <option value="false">false</option>
                                        </select>
                                    @else
                                        <x-filament::input.wrapper>
                                            <x-filament::input
                                                :type="$field['secret'] ? 'password' : ($field['type'] === 'number' ? 'number' : 'text')"
                                                wire:model="editValues.{{ $field['key'] }}"
                                                :placeholder="$field['secret'] && $field['configured'] ? 'Mevcut değer korunacak; değiştirmek için yazın' : ''"
                                                autocomplete="off"
                                            />
                                        </x-filament::input.wrapper>
                                    @endif
                                    @error('editValues.'.$field['key'])
                                        <p class="mt-1 text-xs text-danger-600">{{ $message }}</p>
                                    @enderror
                                </div>
                            @endforeach
                            <p class="text-xs text-gray-500 dark:text-gray-400">
                                Gizli alanlar ekrana geri yazılmaz. Boş bırakırsanız mevcut değer korunur.
                            </p>
                            <div class="flex gap-2">
                                <x-filament::button size="sm" wire:click="saveSettings" wire:loading.attr="disabled">
                                    Kaydet
                                </x-filament::button>
                                <x-filament::button size="sm" color="gray" wire:click="cancelEdit">
                                    İptal
                                </x-filament::button>
                            </div>
                        </div>
                    @endif

                    <div class="mt-4 flex flex-wrap gap-2">
                        <x-filament::button
                            size="sm"
                            color="gray"
                            wire:click="test('{{ $row['key'] }}')"
                            wire:loading.attr="disabled"
                            wire:target="test('{{ $row['key'] }}')"
                        >
                            {{ __('panel.integrations.test') }}
                        </x-filament::button>

                        @if ($row['enabled'])
                            <x-filament::button
                                size="sm"
                                color="danger"
                                wire:click="toggle('{{ $row['key'] }}', false)"
                                wire:loading.attr="disabled"
                            >
                                {{ __('panel.integrations.disable') }}
                            </x-filament::button>
                        @else
                            <x-filament::button
                                size="sm"
                                color="success"
                                wire:click="toggle('{{ $row['key'] }}', true)"
                                wire:loading.attr="disabled"
                            >
                                {{ __('panel.integrations.enable') }}
                            </x-filament::button>
                        @endif

                        @if ($row['editable'] && $this->editingKey !== $row['key'])
                            <x-filament::button
                                size="sm"
                                color="gray"
                                wire:click="edit('{{ $row['key'] }}')"
                            >
                                Düzenle
                            </x-filament::button>
                        @endif
                    </div>
                @else
                    <p class="mt-4 text-xs text-gray-500 dark:text-gray-400">
                        {{ __('panel.integrations.read_only') }}
                    </p>
                @endif
            </x-filament::section>
        @endforeach
    </div>
</x-filament-panels::page>
