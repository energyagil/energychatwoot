<script setup>
import { ref, computed, onMounted } from 'vue';
import { useRouter } from 'vue-router';
import camelcaseKeys from 'camelcase-keys';
import EnergyFleetAPI from 'dashboard/api/energyFleets';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';
import SemaforoBadge from 'dashboard/components-next/Companies/SemaforoBadge.vue';
import { getHealthColor } from 'dashboard/components-next/Companies/commercialConstants';

const router = useRouter();

const isLoading = ref(true);
const dashboard = ref(null);
const fleets = ref([]);

const TIPO_LABELS = {
  uber: 'Apps (Uber/DiDi)',
  taxi: 'Taxis',
  escolar: 'Escolar',
  carga: 'Carga',
  otro: 'Otro',
};

const TIPO_ICONS = {
  uber: 'i-lucide-car-taxi-front',
  taxi: 'i-lucide-car',
  escolar: 'i-lucide-bus',
  carga: 'i-lucide-truck',
  otro: 'i-lucide-circle',
};

const formatNumber = value =>
  (Number(value) || 0).toLocaleString('es-MX', { maximumFractionDigits: 0 });

const kpis = computed(() => {
  const t = dashboard.value?.totales || {};
  return [
    {
      label: 'Flotillas',
      value: formatNumber(t.flotillas),
      icon: 'i-lucide-users',
      color: 'text-blue-500',
    },
    {
      label: 'Unidades',
      value: formatNumber(t.unidades),
      icon: 'i-lucide-car',
      color: 'text-purple-500',
    },
    {
      label: 'Litros',
      value: `${formatNumber(t.litros)} L`,
      icon: 'i-lucide-fuel',
      color: 'text-green-500',
    },
    {
      label: 'Puntos',
      value: formatNumber(t.puntos),
      icon: 'i-lucide-gift',
      color: 'text-orange-500',
    },
  ];
});

const topFleets = computed(() => dashboard.value?.topFlotillas || []);

const goToFleet = fleetId => {
  router.push({ name: 'fleets_dashboard_detail', params: { fleetId } });
};

const fetchData = async () => {
  isLoading.value = true;
  try {
    const [{ data: dash }, { data: list }] = await Promise.all([
      EnergyFleetAPI.getDashboard(),
      EnergyFleetAPI.get(1),
    ]);
    dashboard.value = camelcaseKeys(dash, { deep: true });
    fleets.value = camelcaseKeys(list.payload || [], { deep: true });
  } finally {
    isLoading.value = false;
  }
};

onMounted(fetchData);
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div class="flex flex-col flex-1 h-full overflow-auto bg-n-surface-1">
    <div class="px-6 py-4 border-b border-n-strong">
      <h1 class="text-lg font-semibold text-n-slate-12">Flotillas B2C</h1>
      <p class="text-sm text-n-slate-11">
        Administración y seguimiento de flotillas (Uber, taxis, escolares,
        carga)
      </p>
    </div>

    <div
      v-if="isLoading"
      class="flex items-center justify-center flex-1 py-10 text-n-slate-11"
    >
      <Spinner />
    </div>

    <template v-else>
      <!-- KPIs agregados -->
      <div class="px-6 pt-6">
        <div class="grid grid-cols-2 gap-4 lg:grid-cols-4">
          <div
            v-for="kpi in kpis"
            :key="kpi.label"
            class="p-4 border rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border-n-strong"
          >
            <div class="flex items-center gap-2 mb-2">
              <span class="size-5" :class="[kpi.icon, kpi.color]" />
              <span class="text-xs font-medium text-n-slate-11">{{
                kpi.label
              }}</span>
            </div>
            <p class="text-2xl font-bold text-n-slate-12">{{ kpi.value }}</p>
          </div>
        </div>
      </div>

      <!-- Top flotillas por consumo -->
      <div v-if="topFleets.length" class="px-6 pt-6">
        <h2 class="mb-3 text-base font-semibold text-n-slate-12">
          Top flotillas por consumo
        </h2>
        <div class="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3">
          <div
            v-for="fleet in topFleets"
            :key="fleet.id"
            class="flex items-center justify-between p-3 border rounded-lg cursor-pointer bg-n-alpha-2 dark:bg-n-alpha-3 border-n-weak hover:border-n-strong"
            @click="goToFleet(fleet.id)"
          >
            <div class="flex items-center gap-2 min-w-0">
              <span
                class="size-5 text-n-slate-11"
                :class="TIPO_ICONS[fleet.tipo]"
              />
              <span class="text-sm font-medium truncate text-n-slate-12">{{
                fleet.name
              }}</span>
            </div>
            <span class="text-sm font-semibold text-n-slate-11 shrink-0">
              {{ formatNumber(fleet.litros) }} L
            </span>
          </div>
        </div>
      </div>

      <!-- Lista de flotillas -->
      <div class="flex-1 px-6 py-6">
        <h2 class="mb-3 text-base font-semibold text-n-slate-12">
          Todas las flotillas
        </h2>
        <div class="flex flex-col gap-3">
          <div
            v-for="fleet in fleets"
            :key="fleet.id"
            class="flex flex-wrap items-center justify-between gap-3 p-4 border cursor-pointer rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border-n-strong hover:border-n-brand"
            @click="goToFleet(fleet.id)"
          >
            <div class="flex items-center gap-3 min-w-0">
              <span
                class="size-8 text-n-slate-11"
                :class="TIPO_ICONS[fleet.tipo]"
              />
              <div class="min-w-0">
                <div class="flex items-center gap-2">
                  <span class="font-medium truncate text-n-slate-12">{{
                    fleet.name
                  }}</span>
                  <SemaforoBadge
                    v-if="fleet.financial && fleet.financial.semaforo"
                    :value="fleet.financial.semaforo"
                  />
                </div>
                <span class="text-xs text-n-slate-11">
                  {{ TIPO_LABELS[fleet.tipo] }} · {{ fleet.unidades }} unidades
                  <span v-if="fleet.liderNombre">
                    · Líder: {{ fleet.liderNombre }}</span
                  >
                </span>
              </div>
            </div>
            <div class="flex items-center gap-4">
              <span
                v-if="fleet.financial && fleet.financial.healthScore != null"
                class="inline-flex items-center gap-1.5 text-sm"
                :class="getHealthColor(fleet.financial.healthScore).textClass"
              >
                <span
                  class="rounded-full size-2"
                  :class="getHealthColor(fleet.financial.healthScore).dotClass"
                />
                Salud {{ fleet.financial.healthScore }}%
              </span>
              <span class="i-lucide-chevron-right size-5 text-n-slate-10" />
            </div>
          </div>
        </div>
      </div>
    </template>
  </div>
</template>
