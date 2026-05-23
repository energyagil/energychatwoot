<script setup>
import { useI18n } from 'vue-i18n';

defineProps({
  stats: {
    type: Object,
    default: () => ({}),
  },
});

const { t } = useI18n();

const formatNumber = val => {
  const num = Number(val) || 0;
  return num.toLocaleString('es-MX', { maximumFractionDigits: 1 });
};
</script>

<template>
  <div class="grid grid-cols-2 gap-4 lg:grid-cols-4">
    <!-- Total Litros -->
    <div
      class="p-4 rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border border-n-strong"
    >
      <div class="flex items-center gap-2 mb-2">
        <span class="i-lucide-fuel size-5 text-green-500" />
        <span class="text-xs font-medium text-n-slate-11">{{
          t('COMPANIES.STATS.TOTAL_LITERS')
        }}</span>
      </div>
      <p class="text-2xl font-bold text-n-slate-12">
        {{ formatNumber(stats.totalLiters) }}
      </p>
      <p class="text-xs text-n-slate-11">
        {{ t('COMPANIES.STATS.LITERS_ACCUMULATED') }}
      </p>
    </div>

    <!-- Total Vehículos -->
    <div
      class="p-4 rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border border-n-strong"
    >
      <div class="flex items-center gap-2 mb-2">
        <span class="i-lucide-car size-5 text-blue-500" />
        <span class="text-xs font-medium text-n-slate-11">{{
          t('COMPANIES.STATS.VEHICLES')
        }}</span>
      </div>
      <p class="text-2xl font-bold text-n-slate-12">
        {{ stats.totalVehicles || 0 }}
      </p>
      <p class="text-xs text-n-slate-11">
        {{ t('COMPANIES.STATS.UNITS_REGISTERED') }}
      </p>
    </div>

    <!-- Estación más usada -->
    <div
      class="p-4 rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border border-n-strong"
    >
      <div class="flex items-center gap-2 mb-2">
        <span class="i-lucide-map-pin size-5 text-orange-500" />
        <span class="text-xs font-medium text-n-slate-11">{{
          t('COMPANIES.STATS.PREFERRED_STATION')
        }}</span>
      </div>
      <p class="text-sm font-bold text-n-slate-12 leading-tight">
        {{ stats.mostUsedStation || t('COMPANIES.STATS.NO_DATA') }}
      </p>
      <p class="text-xs text-n-slate-11">
        {{ t('COMPANIES.STATS.WHERE_THEY_REFUEL') }}
      </p>
    </div>

    <!-- Total Contactos -->
    <div
      class="p-4 rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border border-n-strong"
    >
      <div class="flex items-center gap-2 mb-2">
        <span class="i-lucide-users size-5 text-purple-500" />
        <span class="text-xs font-medium text-n-slate-11">{{
          t('COMPANIES.STATS.COLLABORATORS_LABEL')
        }}</span>
      </div>
      <p class="text-2xl font-bold text-n-slate-12">
        {{ stats.contactsCount || 0 }}
      </p>
      <p class="text-xs text-n-slate-11">
        {{ t('COMPANIES.STATS.REGISTERED') }}
      </p>
    </div>
  </div>
</template>
