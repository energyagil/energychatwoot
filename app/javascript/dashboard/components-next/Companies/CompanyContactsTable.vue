<script setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';
import Avatar from 'dashboard/components-next/avatar/Avatar.vue';
import Button from 'dashboard/components-next/button/Button.vue';

const props = defineProps({
  contacts: { type: Array, default: () => [] },
  isLoading: { type: Boolean, default: false },
  currentPage: { type: Number, default: 1 },
  totalCount: { type: Number, default: 0 },
});

const emit = defineEmits([
  'pageChange',
  'showContact',
  'editContact',
  'deleteContact',
]);

const { t } = useI18n();

const ITEMS_PER_PAGE = 25;
const totalPages = computed(() => Math.ceil(props.totalCount / ITEMS_PER_PAGE));

const getAttr = (contact, key) => {
  const attrs =
    contact.additionalAttributes || contact.additional_attributes || {};
  return attrs[key] || '';
};

const vehicleDisplay = contact => {
  const modelo =
    getAttr(contact, 'vehiculoModelo') || getAttr(contact, 'vehiculo_modelo');
  const anio =
    getAttr(contact, 'vehiculoAnio') || getAttr(contact, 'vehiculo_anio');
  if (!modelo) return '—';
  return anio ? `${modelo} (${anio})` : modelo;
};

const litrosDisplay = contact => {
  const litros =
    getAttr(contact, 'litrosAcumulados') ||
    getAttr(contact, 'litros_acumulados');
  if (!litros) return '—';
  return Number(litros).toLocaleString('es-MX', { maximumFractionDigits: 1 });
};

const placaDisplay = contact => {
  return (
    getAttr(contact, 'vehiculoPlaca') ||
    getAttr(contact, 'vehiculo_placa') ||
    '—'
  );
};

const stationDisplay = contact => {
  return (
    getAttr(contact, 'estacionFavorita') ||
    getAttr(contact, 'estacion_favorita') ||
    '—'
  );
};
</script>

<template>
  <div class="overflow-hidden rounded-xl border border-n-strong">
    <!-- Loading -->
    <div
      v-if="isLoading"
      class="flex items-center justify-center py-10 text-n-slate-11"
    >
      <Spinner />
    </div>

    <!-- Table -->
    <div v-else-if="contacts.length > 0" class="overflow-x-auto">
      <table class="w-full text-sm">
        <thead>
          <tr class="border-b border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2">
            <th class="px-4 py-3 text-left font-medium text-n-slate-11">
              {{ $t('COMPANIES.CONTACTS_TABLE.NAME') }}
            </th>
            <th class="px-4 py-3 text-left font-medium text-n-slate-11">
              {{ $t('COMPANIES.CONTACTS_TABLE.PHONE') }}
            </th>
            <th class="px-4 py-3 text-left font-medium text-n-slate-11">
              {{ $t('COMPANIES.CONTACTS_TABLE.VEHICLE') }}
            </th>
            <th class="px-4 py-3 text-left font-medium text-n-slate-11">
              {{ $t('COMPANIES.CONTACTS_TABLE.PLATE') }}
            </th>
            <th class="px-4 py-3 text-right font-medium text-n-slate-11">
              {{ $t('COMPANIES.CONTACTS_TABLE.LITERS') }}
            </th>
            <th class="px-4 py-3 text-left font-medium text-n-slate-11">
              {{ $t('COMPANIES.CONTACTS_TABLE.FAVORITE_STATION') }}
            </th>
            <th class="px-4 py-3 text-right font-medium text-n-slate-11 w-20">
              {{ $t('COMPANIES.CONTACTS_TABLE.ACTIONS') }}
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="contact in contacts"
            :key="contact.id"
            class="border-b border-n-strong last:border-b-0 hover:bg-n-alpha-1 dark:hover:bg-n-alpha-2 cursor-pointer transition-colors group"
            @click="emit('showContact', contact.id)"
          >
            <td class="px-4 py-3">
              <div class="flex items-center gap-3">
                <Avatar
                  :name="contact.name"
                  :src="contact.thumbnail"
                  :size="32"
                  rounded-full
                />
                <div class="min-w-0">
                  <p class="font-medium text-n-slate-12 truncate">
                    {{ contact.name }}
                  </p>
                  <p
                    v-if="contact.email"
                    class="text-xs text-n-slate-11 truncate"
                  >
                    {{ contact.email }}
                  </p>
                </div>
              </div>
            </td>
            <td class="px-4 py-3 text-n-slate-11">
              {{ contact.phoneNumber || contact.phone_number || '—' }}
            </td>
            <td class="px-4 py-3 text-n-slate-11">
              {{ vehicleDisplay(contact) }}
            </td>
            <td class="px-4 py-3 text-n-slate-11 font-mono text-xs">
              {{ placaDisplay(contact) }}
            </td>
            <td class="px-4 py-3 text-right font-medium text-n-slate-12">
              {{ litrosDisplay(contact) }}
            </td>
            <td class="px-4 py-3 text-n-slate-11 text-xs">
              {{ stationDisplay(contact) }}
            </td>
            <td class="px-4 py-3 text-right">
              <div
                class="flex items-center justify-end gap-1 opacity-0 group-hover:opacity-100 transition-opacity"
              >
                <button
                  class="p-1 rounded hover:bg-n-alpha-3 transition-colors"
                  :title="t('COMPANIES.CONTACTS_TABLE.EDIT_TOOLTIP')"
                  @click.stop="emit('editContact', contact)"
                >
                  <span
                    class="i-lucide-pencil size-3.5 text-n-slate-10 hover:text-blue-500"
                  />
                </button>
                <button
                  class="p-1 rounded hover:bg-n-alpha-3 transition-colors"
                  :title="t('COMPANIES.CONTACTS_TABLE.DELETE_TOOLTIP')"
                  @click.stop="emit('deleteContact', contact)"
                >
                  <span
                    class="i-lucide-trash-2 size-3.5 text-n-slate-10 hover:text-red-500"
                  />
                </button>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Empty -->
    <div v-else class="py-10 text-center text-sm text-n-slate-11">
      {{ $t('COMPANIES.CONTACTS_TABLE.EMPTY') }}
    </div>

    <!-- Pagination -->
    <div
      v-if="totalPages > 1"
      class="flex items-center justify-between px-4 py-3 border-t border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
    >
      <span class="text-xs text-n-slate-11">
        {{
          $t('COMPANIES.CONTACTS_TABLE.PAGE_INFO', {
            current: currentPage,
            total: totalPages,
          })
        }}
      </span>
      <div class="flex gap-2">
        <Button
          :label="t('COMPANIES.CONTACTS_TABLE.PREVIOUS')"
          variant="ghost"
          color="slate"
          size="xs"
          :disabled="currentPage <= 1"
          @click="emit('pageChange', currentPage - 1)"
        />
        <Button
          :label="t('COMPANIES.CONTACTS_TABLE.NEXT')"
          variant="ghost"
          color="slate"
          size="xs"
          :disabled="currentPage >= totalPages"
          @click="emit('pageChange', currentPage + 1)"
        />
      </div>
    </div>
  </div>
</template>
