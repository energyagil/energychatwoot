<script setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';
import { useMapGetter } from 'dashboard/composables/store';

const { t } = useI18n();

const route = useRoute();
const contactsById = useMapGetter('contacts/getContactById');

const selectedContact = computed(() =>
  contactsById.value(route.params.contactId)
);

const attrs = computed(() => selectedContact.value?.additionalAttributes || {});

const puntosDisponibles = computed(() => {
  const v = attrs.value.puntosDisponibles ?? attrs.value.puntos_disponibles;
  return v != null ? Number(v) : null;
});

const litrosAcumulados = computed(() => {
  const v = attrs.value.litrosAcumulados ?? attrs.value.litros_acumulados;
  return v != null ? Number(v) : null;
});

const loyaltyGroup = computed(
  () => attrs.value.loyaltyGroup ?? attrs.value.loyalty_group ?? null
);

const folio = computed(() => attrs.value.folio ?? null);

const ultimaRecarga = computed(() => {
  const fecha = attrs.value.ultimaRecarga ?? attrs.value.ultima_recarga;
  if (!fecha) return null;
  return new Date(`${fecha}T12:00:00`).toLocaleDateString('es-MX', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  });
});

const canjesCount = computed(() => {
  const list =
    attrs.value.productosCanjeados ?? attrs.value.productos_canjeados ?? [];
  return Array.isArray(list) ? list.length : 0;
});

const isEnergyClub = computed(() => {
  const c = selectedContact.value || {};
  const ca = c.customAttributes || c.custom_attributes || {};
  return ca.esEnergyClub === true || ca.es_energy_club === true;
});

const hasData = computed(
  () => puntosDisponibles.value != null || litrosAcumulados.value != null
);

const fmt = value => (Number(value) || 0).toLocaleString('es-MX');

const levelClass = computed(() => {
  const g = (loyaltyGroup.value || '').toLowerCase();
  if (g === 'oro')
    return 'bg-amber-100 text-amber-700 dark:bg-amber-900/30 dark:text-amber-300';
  if (g === 'plata')
    return 'bg-slate-200 text-slate-700 dark:bg-slate-700/40 dark:text-slate-200';
  if (g === 'bronce')
    return 'bg-orange-100 text-orange-700 dark:bg-orange-900/30 dark:text-orange-300';
  return 'bg-n-alpha-2 text-n-slate-11';
});
</script>

<template>
  <div class="px-6 py-4">
    <template v-if="hasData">
      <!-- Membresía + nivel -->
      <div class="flex flex-wrap items-center gap-2 mb-4">
        <span
          class="inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-medium"
          :class="
            isEnergyClub
              ? 'bg-amber-400/15 text-amber-600 dark:text-amber-400'
              : 'bg-n-alpha-2 text-n-slate-11'
          "
        >
          <span class="i-lucide-crown size-3.5" />
          {{
            isEnergyClub
              ? t('CONTACT_PANEL.POINTS.MEMBER')
              : t('CONTACT_PANEL.POINTS.NOT_MEMBER')
          }}
        </span>
        <span
          v-if="loyaltyGroup"
          class="px-2.5 py-1 rounded-full text-xs font-medium"
          :class="levelClass"
        >
          {{ loyaltyGroup }}
        </span>
      </div>

      <!-- Puntos disponibles (destacado) -->
      <div
        class="p-4 rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 text-center mb-3"
      >
        <p class="text-xs text-n-slate-11 mb-1">
          {{ t('CONTACT_PANEL.POINTS.AVAILABLE') }}
        </p>
        <p class="text-3xl font-bold text-amber-500">
          {{ puntosDisponibles != null ? fmt(puntosDisponibles) : '—' }}
          <span class="text-base font-medium text-n-slate-11">
            {{ t('CONTACT_PANEL.POINTS.PTS_SUFFIX') }}
          </span>
        </p>
      </div>

      <!-- Métricas -->
      <div class="grid grid-cols-2 gap-3">
        <div class="p-3 rounded-xl bg-n-alpha-1 dark:bg-n-alpha-3 text-center">
          <p class="text-xs text-n-slate-11 mb-0.5">
            {{ t('CONTACT_PANEL.POINTS.ACCUMULATED_LITERS') }}
          </p>
          <p class="text-base font-bold text-n-slate-12">
            {{ litrosAcumulados != null ? fmt(litrosAcumulados) : '—' }}
            {{ t('CONTACT_PANEL.POINTS.LITER_SUFFIX') }}
          </p>
        </div>
        <div class="p-3 rounded-xl bg-n-alpha-1 dark:bg-n-alpha-3 text-center">
          <p class="text-xs text-n-slate-11 mb-0.5">
            {{ t('CONTACT_PANEL.POINTS.REDEEMED_COUNT') }}
          </p>
          <p class="text-base font-bold text-n-slate-12">{{ canjesCount }}</p>
        </div>
      </div>

      <!-- Detalles -->
      <div class="mt-4 flex flex-col divide-y divide-n-weak">
        <div v-if="folio" class="flex items-center justify-between py-2">
          <span class="text-xs text-n-slate-11">
            {{ t('CONTACT_PANEL.POINTS.FOLIO') }}
          </span>
          <span class="text-sm font-medium text-n-slate-12">{{ folio }}</span>
        </div>
        <div
          v-if="ultimaRecarga"
          class="flex items-center justify-between py-2"
        >
          <span class="text-xs text-n-slate-11">
            {{ t('CONTACT_PANEL.POINTS.LAST_REFUEL') }}
          </span>
          <span class="text-sm font-medium text-n-slate-12">
            {{ ultimaRecarga }}
          </span>
        </div>
      </div>
    </template>

    <p v-else class="py-10 text-sm leading-6 text-center text-n-slate-11">
      {{ t('CONTACT_PANEL.POINTS.EMPTY') }}
    </p>
  </div>
</template>
