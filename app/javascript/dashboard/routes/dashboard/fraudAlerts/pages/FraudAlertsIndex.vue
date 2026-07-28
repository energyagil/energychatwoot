<script setup>
import { ref, onMounted } from 'vue';
import camelcaseKeys from 'camelcase-keys';
import EnergyFraudAlertAPI from 'dashboard/api/energyFraudAlerts';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';

const TIPO_LABELS = {
  volumen_alto: 'Volumen anómalo',
  frecuencia_alta: 'Frecuencia alta',
  multi_estacion: 'Múltiples estaciones el mismo día',
  pico_puntos: 'Pico súbito de consumo',
};

const TIPO_ICONS = {
  volumen_alto: 'i-lucide-fuel',
  frecuencia_alta: 'i-lucide-timer',
  multi_estacion: 'i-lucide-map-pin',
  pico_puntos: 'i-lucide-trending-up',
};

const SEVERIDAD = {
  alta: {
    label: 'Alta',
    class: 'bg-red-500/10 text-red-600 dark:text-red-400',
    dot: 'bg-red-500',
  },
  media: {
    label: 'Media',
    class: 'bg-orange-500/10 text-orange-600 dark:text-orange-400',
    dot: 'bg-orange-500',
  },
  baja: {
    label: 'Baja',
    class: 'bg-yellow-400/10 text-yellow-600 dark:text-yellow-400',
    dot: 'bg-yellow-400',
  },
};

const ESTATUS_FILTERS = [
  { value: 'nueva', label: 'Nuevas' },
  { value: 'revisada', label: 'Revisadas' },
  { value: 'descartada', label: 'Descartadas' },
  { value: null, label: 'Todas' },
];

const isLoading = ref(true);
const alerts = ref([]);
const abiertas = ref(0);
const selectedEstatus = ref('nueva');

const fmt = value =>
  (Number(value) || 0).toLocaleString('es-MX', { maximumFractionDigits: 1 });

const descripcion = alert => {
  const d = alert.detalle || {};
  switch (alert.tipo) {
    case 'volumen_alto':
      return `${fmt(d.litros30d)} L en 30 días (límite ${fmt(d.limite)} L)`;
    case 'frecuencia_alta':
      return `${d.recargas7d} cargas en 7 días (límite ${d.limite})`;
    case 'multi_estacion':
      return `${(d.estaciones || []).length} estaciones el ${d.fecha}: ${(d.estaciones || []).join(', ')}`;
    case 'pico_puntos':
      return `${fmt(d.litrosMesActual)} L este mes vs ${fmt(d.litrosMesAnterior)} L el anterior (${d.veces}x)`;
    default:
      return '';
  }
};

const fetchData = async () => {
  isLoading.value = true;
  try {
    const { data } = await EnergyFraudAlertAPI.get({
      estatus: selectedEstatus.value,
    });
    alerts.value = camelcaseKeys(data.payload || [], { deep: true });
    abiertas.value = data.meta?.abiertas || 0;
  } finally {
    isLoading.value = false;
  }
};

const setFilter = value => {
  selectedEstatus.value = value;
  fetchData();
};

const updateStatus = async (alert, estatus) => {
  await EnergyFraudAlertAPI.updateStatus(alert.id, estatus);
  fetchData();
};

onMounted(fetchData);
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div class="flex flex-col flex-1 h-full overflow-auto bg-n-surface-1">
    <div class="px-6 py-4 border-b border-n-strong">
      <div class="flex items-center gap-2">
        <span class="i-lucide-shield-alert size-5 text-red-500" />
        <h1 class="text-lg font-semibold text-n-slate-12">
          Alertas de consumo
        </h1>
        <span
          v-if="abiertas"
          class="px-2 py-0.5 text-xs font-medium rounded-full bg-red-500/10 text-red-600 dark:text-red-400"
        >
          {{ abiertas }} nuevas
        </span>
      </div>
      <p class="text-sm text-n-slate-11">
        Consumos o beneficios fuera del patrón habitual (posible mal uso)
      </p>
    </div>

    <!-- Filtros -->
    <div class="flex flex-wrap items-center gap-2 px-6 pt-4">
      <button
        v-for="f in ESTATUS_FILTERS"
        :key="f.label"
        class="px-2.5 py-1 text-xs rounded-full border transition-colors"
        :class="
          selectedEstatus === f.value
            ? 'border-n-strong bg-n-alpha-2 text-n-slate-12'
            : 'border-n-weak text-n-slate-11 hover:bg-n-alpha-2'
        "
        @click="setFilter(f.value)"
      >
        {{ f.label }}
      </button>
    </div>

    <div v-if="isLoading" class="flex items-center justify-center flex-1 py-10">
      <Spinner />
    </div>

    <div
      v-else-if="!alerts.length"
      class="flex items-center justify-center flex-1 py-10 text-n-slate-11"
    >
      Sin alertas en este filtro
    </div>

    <div v-else class="flex flex-col gap-3 px-6 py-4">
      <div
        v-for="alert in alerts"
        :key="alert.id"
        class="p-4 border rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border-n-strong"
      >
        <div class="flex flex-wrap items-start justify-between gap-3">
          <div class="flex items-start gap-3 min-w-0">
            <span
              class="mt-0.5 size-5 text-n-slate-11"
              :class="TIPO_ICONS[alert.tipo]"
            />
            <div class="min-w-0">
              <div class="flex flex-wrap items-center gap-2">
                <span class="font-medium text-n-slate-12">{{
                  TIPO_LABELS[alert.tipo]
                }}</span>
                <span
                  class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-xs"
                  :class="SEVERIDAD[alert.severidad].class"
                >
                  <span
                    class="rounded-full size-2"
                    :class="SEVERIDAD[alert.severidad].dot"
                  />
                  {{ SEVERIDAD[alert.severidad].label }}
                </span>
                <span
                  v-if="alert.contact.esDespachador"
                  class="px-2 py-0.5 text-xs rounded-full bg-purple-500/10 text-purple-600 dark:text-purple-400"
                >
                  Despachador
                </span>
              </div>
              <p class="mt-0.5 text-sm text-n-slate-11">
                {{ descripcion(alert) }}
              </p>
              <p class="mt-1 text-xs text-n-slate-11">
                Cuenta:
                <span class="font-medium text-n-slate-12">{{
                  alert.contact.name
                }}</span>
                <span v-if="alert.contact.estacionAsignada">
                  · {{ alert.contact.estacionAsignada }}</span
                >
              </p>
            </div>
          </div>

          <div v-if="alert.estatus === 'nueva'" class="flex gap-2 shrink-0">
            <button
              class="px-2.5 py-1 text-xs rounded-md border border-n-weak text-n-slate-11 hover:bg-n-alpha-2"
              @click="updateStatus(alert, 'revisada')"
            >
              Revisada
            </button>
            <button
              class="px-2.5 py-1 text-xs rounded-md border border-n-weak text-n-slate-11 hover:bg-n-alpha-2"
              @click="updateStatus(alert, 'descartada')"
            >
              Descartar
            </button>
          </div>
          <span
            v-else
            class="px-2 py-0.5 text-xs rounded-full shrink-0"
            :class="
              alert.estatus === 'revisada'
                ? 'bg-blue-500/10 text-blue-600 dark:text-blue-400'
                : 'bg-n-alpha-1 text-n-slate-11'
            "
          >
            {{ alert.estatus === 'revisada' ? 'Revisada' : 'Descartada' }}
          </span>
        </div>
      </div>
    </div>
  </div>
</template>
