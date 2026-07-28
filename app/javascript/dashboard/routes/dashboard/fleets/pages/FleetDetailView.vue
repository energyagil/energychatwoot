<script setup>
import { ref, computed, onMounted } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import camelcaseKeys from 'camelcase-keys';
import EnergyFleetAPI from 'dashboard/api/energyFleets';
import Button from 'dashboard/components-next/button/Button.vue';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';
import SemaforoBadge from 'dashboard/components-next/Companies/SemaforoBadge.vue';
import CompanyFinancialPanel from 'dashboard/components-next/Companies/CompanyFinancialPanel.vue';
import CompanyHealthPanel from 'dashboard/components-next/Companies/CompanyHealthPanel.vue';
import CompanyStatementTable from 'dashboard/components-next/Companies/CompanyStatementTable.vue';
import CompanyConsumptionChart from 'dashboard/components-next/Companies/CompanyConsumptionChart.vue';
import FleetLoyaltyPanel from 'dashboard/components-next/Fleets/FleetLoyaltyPanel.vue';
import FleetMembersTable from 'dashboard/components-next/Fleets/FleetMembersTable.vue';

const route = useRoute();
const router = useRouter();

const TIPO_LABELS = {
  uber: 'Apps (Uber/DiDi)',
  taxi: 'Taxis',
  escolar: 'Escolar',
  carga: 'Carga',
  otro: 'Otro',
};

const isLoading = ref(true);
const fleet = ref(null);
const overview = ref(null);
const movements = ref([]);
const movementsMeta = ref({});
const members = ref([]);
const movementsPage = ref(1);

const fleetId = computed(() => route.params.fleetId);
const loyalty = computed(() => overview.value?.loyalty || {});

const goBack = () => router.push({ name: 'fleets_dashboard_index' });

const fetchMovements = async (page = 1) => {
  const { data } = await EnergyFleetAPI.getMovements(fleetId.value, page);
  movements.value = camelcaseKeys(data.movements || [], { deep: true });
  movementsMeta.value = camelcaseKeys(data.meta || {}, { deep: true });
};

const onMovementsPageChange = page => {
  movementsPage.value = page;
  fetchMovements(page);
};

const fetchData = async () => {
  isLoading.value = true;
  try {
    const [{ data: base }, { data: ov }, { data: mem }] = await Promise.all([
      EnergyFleetAPI.show(fleetId.value),
      EnergyFleetAPI.getFinancials(fleetId.value),
      EnergyFleetAPI.getMembers(fleetId.value),
    ]);
    fleet.value = camelcaseKeys(base, { deep: true });
    overview.value = camelcaseKeys(ov, { deep: true });
    members.value = camelcaseKeys(mem.members || [], { deep: true });
    await fetchMovements(1);
  } finally {
    isLoading.value = false;
  }
};

onMounted(fetchData);
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div class="flex flex-col flex-1 h-full overflow-auto bg-n-surface-1">
    <div
      v-if="isLoading"
      class="flex items-center justify-center flex-1 py-10 text-n-slate-11"
    >
      <Spinner />
    </div>

    <template v-else-if="fleet">
      <!-- Header -->
      <div class="sticky top-0 z-10 border-b bg-n-surface-1 border-n-strong">
        <div class="flex items-center gap-4 px-6 py-4">
          <Button
            icon="i-lucide-arrow-left"
            variant="ghost"
            color="slate"
            size="sm"
            @click="goBack"
          />
          <div class="flex-1">
            <div class="flex items-center gap-3">
              <h1 class="text-lg font-semibold text-n-slate-12">
                {{ fleet.name }}
              </h1>
              <SemaforoBadge v-if="overview" :value="overview.semaforo" />
            </div>
            <p class="text-sm text-n-slate-11">
              {{ TIPO_LABELS[fleet.tipo] }} · {{ fleet.unidades }} unidades
              <span v-if="fleet.liderNombre">
                · Líder: {{ fleet.liderNombre }}</span
              >
            </p>
          </div>
        </div>
      </div>

      <div class="px-6 py-6 space-y-6">
        <!-- Lealtad -->
        <FleetLoyaltyPanel :loyalty="loyalty" :lider="fleet.liderNombre" />

        <!-- Salud + comportamiento -->
        <div
          v-if="overview && overview.financial"
          class="grid grid-cols-1 gap-6 lg:grid-cols-2"
        >
          <CompanyHealthPanel
            :score="overview.healthScore"
            :factors="overview.healthFactors"
            :semaforo="overview.semaforo"
            :comportamiento="overview.comportamiento"
          />
          <CompanyConsumptionChart :data="overview.comparativoMensual || []" />
        </div>

        <!-- Financiero -->
        <CompanyFinancialPanel
          v-if="overview && overview.financial"
          :financial="overview.financial"
        />

        <!-- Estado de cuenta -->
        <div v-if="overview && overview.financial">
          <h2 class="mb-3 text-base font-semibold text-n-slate-12">
            Estado de cuenta
          </h2>
          <CompanyStatementTable
            :movements="movements"
            :meta="movementsMeta"
            @page-change="onMovementsPageChange"
          />
        </div>

        <!-- Unidades -->
        <div>
          <h2 class="mb-3 text-base font-semibold text-n-slate-12">
            Unidades de la flotilla
          </h2>
          <FleetMembersTable :members="members" />
        </div>
      </div>
    </template>

    <div v-else class="flex items-center justify-center flex-1 py-10">
      <p class="text-n-slate-11">Flotilla no encontrada</p>
    </div>
  </div>
</template>
