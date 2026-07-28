<script setup>
import { computed } from 'vue';
import { getHealthColor, HEALTH_FACTOR_LABELS } from './commercialConstants';
import SemaforoBadge from './SemaforoBadge.vue';

const props = defineProps({
  score: {
    type: Number,
    default: null,
  },
  factors: {
    type: Object,
    default: () => ({}),
  },
  semaforo: {
    type: String,
    default: null,
  },
  comportamiento: {
    type: Object,
    default: () => ({}),
  },
});

const scoreColor = computed(() => getHealthColor(props.score || 0));

const factorRows = computed(() =>
  Object.entries(HEALTH_FACTOR_LABELS).map(([key, label]) => ({
    key,
    label,
    value: Math.round(Number(props.factors?.[key]) || 0),
  }))
);

const barColor = value => {
  if (value >= 80) return 'bg-green-500';
  if (value >= 60) return 'bg-yellow-400';
  if (value >= 40) return 'bg-orange-500';
  return 'bg-red-500';
};

const señales = computed(() => {
  const c = props.comportamiento || {};
  return [
    { label: 'Carga constante', ok: c.cargaConstante },
    { label: 'Consumo estable', ok: !c.consumoALaBaja },
    { label: 'Ticket estable', ok: !c.ticketALaBaja },
    { label: 'Paga puntual', ok: c.pagaPuntual },
    { label: 'Usa beneficios', ok: c.usaBeneficios },
  ];
});
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div
    class="p-5 border rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border-n-strong"
  >
    <div class="flex flex-wrap items-start justify-between gap-4">
      <div>
        <h2 class="text-base font-semibold text-n-slate-12">Salud Comercial</h2>
        <p class="text-xs text-n-slate-11">
          Probabilidad de que el cliente siga consumiendo
        </p>
      </div>
      <SemaforoBadge :value="semaforo" />
    </div>

    <div class="flex items-center gap-4 mt-4">
      <div class="flex items-baseline gap-1" :class="scoreColor.textClass">
        <span class="text-4xl font-bold">{{ score ?? '—' }}</span>
        <span class="text-xl font-semibold">%</span>
      </div>
      <div
        class="flex-1 h-2 overflow-hidden rounded-full bg-n-alpha-1 dark:bg-n-alpha-2"
      >
        <div
          class="h-full rounded-full transition-all"
          :class="scoreColor.dotClass"
          :style="{ width: `${score || 0}%` }"
        />
      </div>
    </div>

    <!-- Factores -->
    <div class="grid grid-cols-1 gap-3 mt-5 sm:grid-cols-2">
      <div v-for="factor in factorRows" :key="factor.key">
        <div class="flex items-center justify-between mb-1">
          <span class="text-xs text-n-slate-11">{{ factor.label }}</span>
          <span class="text-xs font-medium text-n-slate-12">{{
            factor.value
          }}</span>
        </div>
        <div
          class="h-1.5 overflow-hidden rounded-full bg-n-alpha-1 dark:bg-n-alpha-2"
        >
          <div
            class="h-full rounded-full"
            :class="barColor(factor.value)"
            :style="{ width: `${factor.value}%` }"
          />
        </div>
      </div>
    </div>

    <!-- Señales de comportamiento -->
    <div class="flex flex-wrap gap-2 mt-5">
      <span
        v-for="señal in señales"
        :key="señal.label"
        class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-xs"
        :class="
          señal.ok
            ? 'bg-green-500/10 text-green-600 dark:text-green-400'
            : 'bg-red-500/10 text-red-600 dark:text-red-400'
        "
      >
        <span
          class="size-3"
          :class="señal.ok ? 'i-lucide-check' : 'i-lucide-x'"
        />
        {{ señal.label }}
      </span>
    </div>
  </div>
</template>
