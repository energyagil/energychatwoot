<script setup>
import { computed } from 'vue';

const props = defineProps({
  loyalty: {
    type: Object,
    default: () => ({}),
  },
  lider: {
    type: String,
    default: '',
  },
});

const NIVEL_COLORS = {
  Oro: 'text-yellow-600 dark:text-yellow-400 bg-yellow-400/10',
  Plata: 'text-slate-500 dark:text-slate-300 bg-slate-400/10',
  Bronce: 'text-orange-600 dark:text-orange-400 bg-orange-500/10',
};

const nivelClass = computed(
  () => NIVEL_COLORS[props.loyalty?.nivel] || NIVEL_COLORS.Bronce
);

const formatNumber = value =>
  (Number(value) || 0).toLocaleString('es-MX', { maximumFractionDigits: 0 });

const cards = computed(() => {
  const l = props.loyalty || {};
  return [
    {
      label: 'Puntos disponibles',
      value: formatNumber(l.puntosDisponibles),
      icon: 'i-lucide-gift',
      color: 'text-green-500',
    },
    {
      label: 'Puntos emitidos',
      value: formatNumber(l.puntosEmitidos),
      icon: 'i-lucide-plus-circle',
      color: 'text-blue-500',
    },
    {
      label: 'Puntos canjeados',
      value: formatNumber(l.puntosCanjeados),
      icon: 'i-lucide-minus-circle',
      color: 'text-orange-500',
    },
    {
      label: 'Litros de la flotilla',
      value: `${formatNumber(l.litrosFlotilla)} L`,
      icon: 'i-lucide-fuel',
      color: 'text-purple-500',
    },
  ];
});

const canjes = computed(() => props.loyalty?.canjesRecientes || []);
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div
    class="p-5 border rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border-n-strong"
  >
    <div class="flex flex-wrap items-start justify-between gap-2">
      <div>
        <h2 class="text-base font-semibold text-n-slate-12">
          Lealtad de la flotilla
        </h2>
        <p class="text-xs text-n-slate-11">
          El líder<span v-if="lider" class="font-medium"> ({{ lider }})</span>
          acumula puntos de lo que recargan sus unidades
        </p>
      </div>
      <span
        class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-medium"
        :class="nivelClass"
      >
        <span class="i-lucide-award size-3.5" />
        Nivel {{ loyalty.nivel || '—' }}
      </span>
    </div>

    <div class="grid grid-cols-2 gap-3 mt-4 lg:grid-cols-4">
      <div
        v-for="card in cards"
        :key="card.label"
        class="p-3 border rounded-lg bg-n-alpha-1 dark:bg-n-alpha-2 border-n-weak"
      >
        <div class="flex items-center gap-1.5 mb-1">
          <span class="size-4" :class="[card.icon, card.color]" />
          <span class="text-xs text-n-slate-11">{{ card.label }}</span>
        </div>
        <p class="text-lg font-bold text-n-slate-12">{{ card.value }}</p>
      </div>
    </div>

    <div v-if="canjes.length" class="mt-4">
      <p class="mb-2 text-xs font-medium text-n-slate-11">Canjes recientes</p>
      <div class="flex flex-wrap gap-2">
        <span
          v-for="(canje, idx) in canjes.slice(0, 6)"
          :key="idx"
          class="inline-flex items-center gap-1 px-2 py-0.5 text-xs rounded-full bg-n-alpha-1 dark:bg-n-alpha-2 text-n-slate-11"
        >
          {{ canje.producto }} · {{ formatNumber(canje.puntosUsados) }} pts
        </span>
      </div>
    </div>
  </div>
</template>
