<script setup>
import { computed } from 'vue';
import { MODALIDAD_LABELS } from './commercialConstants';

const props = defineProps({
  financial: {
    type: Object,
    default: null,
  },
});

const modalidadLabel = computed(
  () => MODALIDAD_LABELS[props.financial?.modalidad] || '—'
);
const esPrepago = computed(() => props.financial?.modalidad === 'prepago');

const formatCurrency = value =>
  (Number(value) || 0).toLocaleString('es-MX', {
    style: 'currency',
    currency: 'MXN',
    minimumFractionDigits: 2,
  });

const formatLiters = value =>
  `${(Number(value) || 0).toLocaleString('es-MX', { maximumFractionDigits: 1 })} L`;

const formatDate = value => {
  if (!value) return '—';
  return new Date(value).toLocaleDateString('es-MX', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
  });
};

const cards = computed(() => {
  const f = props.financial || {};
  return [
    {
      label: 'Esquema',
      value: modalidadLabel.value,
      icon: 'i-lucide-credit-card',
      color: 'text-blue-500',
    },
    {
      label: 'Fecha de alta',
      value: formatDate(f.fechaAlta),
      icon: 'i-lucide-calendar',
      color: 'text-purple-500',
    },
    esPrepago.value
      ? {
          label: 'Saldo inicial',
          value: formatCurrency(f.saldoInicial),
          icon: 'i-lucide-wallet',
          color: 'text-slate-500',
        }
      : {
          label: 'Línea de crédito',
          value: formatCurrency(f.lineaCredito),
          icon: 'i-lucide-landmark',
          color: 'text-slate-500',
        },
    {
      label: 'Saldo disponible',
      value: formatCurrency(f.saldoDisponible),
      icon: 'i-lucide-piggy-bank',
      color: 'text-green-500',
    },
    {
      label: 'Saldo pendiente',
      value: formatCurrency(f.saldoPendiente),
      icon: 'i-lucide-alert-circle',
      color: 'text-red-500',
    },
    {
      label: 'Consumo del mes',
      value: formatCurrency(f.consumoMesImporte),
      sub: formatLiters(f.consumoMesLitros),
      icon: 'i-lucide-fuel',
      color: 'text-orange-500',
    },
  ];
});
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div v-if="financial">
    <h2 class="mb-3 text-base font-semibold text-n-slate-12">
      Información financiera
    </h2>
    <div class="grid grid-cols-2 gap-4 lg:grid-cols-3">
      <div
        v-for="card in cards"
        :key="card.label"
        class="p-4 border rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border-n-strong"
      >
        <div class="flex items-center gap-2 mb-2">
          <span class="size-5" :class="[card.icon, card.color]" />
          <span class="text-xs font-medium text-n-slate-11">{{
            card.label
          }}</span>
        </div>
        <p class="text-xl font-bold text-n-slate-12">{{ card.value }}</p>
        <p v-if="card.sub" class="text-xs text-n-slate-11">{{ card.sub }}</p>
      </div>
    </div>
  </div>
</template>
