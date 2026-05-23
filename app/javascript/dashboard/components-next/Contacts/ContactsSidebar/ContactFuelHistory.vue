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

const recargas = computed(() => {
  const attrs = selectedContact.value?.additionalAttributes || {};
  const list = attrs.recargas || [];
  return [...list].sort((a, b) => (a.fecha < b.fecha ? 1 : -1));
});

const totalLitros = computed(() =>
  recargas.value.reduce((sum, r) => sum + (r.litros || 0), 0).toFixed(1)
);

const totalGastado = computed(() =>
  recargas.value.reduce((sum, r) => sum + (r.total || 0), 0)
);

const formatDate = dateStr => {
  const d = new Date(dateStr + 'T12:00:00');
  return d.toLocaleDateString('es-MX', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
  });
};

const formatCurrency = amount =>
  new Intl.NumberFormat('es-MX', { style: 'currency', currency: 'MXN' }).format(
    amount
  );

const fuelClass = tipo => {
  if (tipo === 'Premium')
    return 'bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-300';
  if (tipo === 'Diesel')
    return 'bg-blue-100 text-blue-700 dark:bg-blue-900/30 dark:text-blue-300';
  return 'bg-green-100 text-green-700 dark:bg-green-900/30 dark:text-green-300';
};

// camelCase aliases (getContactById applies camelcaseKeys deep)
const tipoCombustible = r => r.tipoCombustible || r.tipo_combustible;
const precioPorLitro = r => r.precioPorLitro || r.precio_por_litro;
const metodoPago = r => r.metodoPago || r.metodo_pago;
</script>

<template>
  <div class="px-6 py-4">
    <!-- Resumen -->
    <div v-if="recargas.length > 0" class="grid grid-cols-2 gap-3 mb-4">
      <div class="p-3 rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 text-center">
        <p class="text-xs text-n-slate-11 mb-0.5">
          {{ t('CONTACT_PANEL.FUEL_HISTORY.LITERS_ACCUMULATED') }}
        </p>
        <p class="text-lg font-bold text-n-slate-12">
          {{ totalLitros }} {{ t('CONTACT_PANEL.FUEL_HISTORY.LITER_SUFFIX') }}
        </p>
      </div>
      <div class="p-3 rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 text-center">
        <p class="text-xs text-n-slate-11 mb-0.5">
          {{ t('CONTACT_PANEL.FUEL_HISTORY.TOTAL_SPENT') }}
        </p>
        <p class="text-base font-bold text-n-slate-12">
          {{ formatCurrency(totalGastado) }}
        </p>
      </div>
    </div>

    <!-- Lista de recargas -->
    <div v-if="recargas.length > 0" class="flex flex-col gap-2">
      <div
        v-for="(recarga, index) in recargas"
        :key="index"
        class="p-3 rounded-xl bg-n-alpha-1 dark:bg-n-alpha-3 border border-n-strong"
      >
        <div class="flex items-start justify-between mb-1.5">
          <span
            class="text-xs font-semibold text-n-slate-12 leading-tight max-w-[65%]"
          >
            {{ recarga.estacion }}
          </span>
          <span class="text-xs text-n-slate-11 shrink-0">{{
            formatDate(recarga.fecha)
          }}</span>
        </div>
        <div class="flex items-center gap-2 mb-1.5">
          <span
            class="px-2 py-0.5 text-xs rounded-full font-medium"
            :class="fuelClass(tipoCombustible(recarga))"
          >
            {{ tipoCombustible(recarga) }}
          </span>
          <span class="text-xs text-n-slate-11"
            >{{ recarga.litros }}
            {{ t('CONTACT_PANEL.FUEL_HISTORY.LITER_SUFFIX') }}</span
          >
          <span class="text-xs text-n-slate-11">·</span>
          <!-- eslint-disable vue/no-bare-strings-in-template -->
          <span class="text-xs text-n-slate-11">
            ${{ precioPorLitro(recarga)
            }}{{ t('CONTACT_PANEL.FUEL_HISTORY.PER_LITER_SUFFIX') }}
          </span>
          <!-- eslint-enable vue/no-bare-strings-in-template -->
        </div>
        <div class="flex items-center justify-between">
          <span class="text-xs text-n-slate-11">{{ metodoPago(recarga) }}</span>
          <span class="text-sm font-bold text-n-slate-12">
            {{ formatCurrency(recarga.total) }}
          </span>
        </div>
      </div>
    </div>

    <p v-else class="py-10 text-sm leading-6 text-center text-n-slate-11">
      {{ t('CONTACT_PANEL.FUEL_HISTORY.EMPTY') }}
    </p>
  </div>
</template>
