<script setup>
import { ref, computed, onMounted, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import B2cDashboardAPI from 'dashboard/api/b2cDashboard';

import Button from 'dashboard/components-next/button/Button.vue';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';

const { t } = useI18n();

const data = ref(null);
const isLoading = ref(true);

// -- Period filter --
const PERIOD_PRESETS = computed(() => [
  { key: '30d', label: t('B2C_DASHBOARD.PERIODS.LAST_30_DAYS') },
  { key: '7d', label: t('B2C_DASHBOARD.PERIODS.LAST_7_DAYS') },
  { key: 'this_month', label: t('B2C_DASHBOARD.PERIODS.THIS_MONTH') },
  { key: 'last_month', label: t('B2C_DASHBOARD.PERIODS.LAST_MONTH') },
  { key: 'this_quarter', label: t('B2C_DASHBOARD.PERIODS.THIS_QUARTER') },
  { key: 'this_year', label: t('B2C_DASHBOARD.PERIODS.THIS_YEAR') },
  { key: 'all', label: t('B2C_DASHBOARD.PERIODS.ALL_TIME') },
  { key: 'custom', label: t('B2C_DASHBOARD.PERIODS.CUSTOM') },
]);

const selectedPeriod = ref('30d');
const customStartDate = ref('');
const customEndDate = ref('');
const showPeriodMenu = ref(false);
const selectedStation = ref('');
const showStationMenu = ref(false);

const toISODate = d => d.toISOString().split('T')[0];

const dateRange = computed(() => {
  const today = new Date();
  const key = selectedPeriod.value;

  if (key === 'all') return {};
  if (key === 'custom') {
    return {
      startDate: customStartDate.value || undefined,
      endDate: customEndDate.value || undefined,
    };
  }

  let start;
  let end = toISODate(today);

  if (key === '7d') {
    start = new Date(today);
    start.setDate(start.getDate() - 6);
  } else if (key === '30d') {
    start = new Date(today);
    start.setDate(start.getDate() - 29);
  } else if (key === 'this_month') {
    start = new Date(today.getFullYear(), today.getMonth(), 1);
  } else if (key === 'last_month') {
    start = new Date(today.getFullYear(), today.getMonth() - 1, 1);
    const endOfLastMonth = new Date(today.getFullYear(), today.getMonth(), 0);
    end = toISODate(endOfLastMonth);
  } else if (key === 'this_quarter') {
    const qMonth = Math.floor(today.getMonth() / 3) * 3;
    start = new Date(today.getFullYear(), qMonth, 1);
  } else if (key === 'this_year') {
    start = new Date(today.getFullYear(), 0, 1);
  }

  return { startDate: start ? toISODate(start) : undefined, endDate: end };
});

const periodLabel = computed(() => {
  const preset = PERIOD_PRESETS.value.find(p => p.key === selectedPeriod.value);
  if (selectedPeriod.value === 'custom') {
    const s = customStartDate.value || '...';
    const e = customEndDate.value || '...';
    return `${s}  ->  ${e}`;
  }
  return preset?.label || t('B2C_DASHBOARD.PERIODS.ALL_TIME');
});

const selectPeriod = key => {
  selectedPeriod.value = key;
  if (key !== 'custom') showPeriodMenu.value = false;
};

// -- Data --
const fetchData = async () => {
  isLoading.value = true;
  try {
    const params = { ...dateRange.value };
    if (selectedStation.value) params.station = selectedStation.value;
    const response = await B2cDashboardAPI.get(params);
    data.value = response.data;
  } catch {
    data.value = null;
  } finally {
    isLoading.value = false;
  }
};

watch(dateRange, () => fetchData(), { deep: true });
watch(selectedStation, () => fetchData());
onMounted(fetchData);

// -- Formatters --
const formatMXN = val =>
  Number(val || 0).toLocaleString('es-MX', {
    style: 'currency',
    currency: 'MXN',
    minimumFractionDigits: 0,
  });

const formatNumber = val =>
  Number(val || 0).toLocaleString('es-MX', { maximumFractionDigits: 1 });

const formatPct = val => `${Number(val || 0).toFixed(1)}%`;

// -- Computed --
const ops = computed(() => data.value?.operations || {});
const loyalty = computed(() => data.value?.loyalty || {});
const geo = computed(() => data.value?.geography || {});
const retention = computed(() => data.value?.retention || {});
const trends = computed(() => data.value?.trends || {});

// Station list from operations data
const stationList = computed(() => {
  const stations = ops.value?.by_station || {};
  return Object.keys(stations);
});

// Operations: compute max for bar widths
const stationEntries = computed(() => {
  const byStation = ops.value?.by_station || {};
  const entries = Object.entries(byStation);
  const maxLitros = Math.max(...entries.map(([, v]) => v.litros), 1);
  return entries.map(([name, val]) => ({
    name,
    ...val,
    pct: Math.round((val.litros / maxLitros) * 100),
  }));
});

const fuelEntries = computed(() => {
  const byFuel = ops.value?.by_fuel || {};
  const totalLitros = Object.values(byFuel).reduce(
    (s, v) => s + (v.litros || 0),
    0
  );
  return Object.entries(byFuel).map(([name, val]) => ({
    name,
    ...val,
    pct: totalLitros > 0 ? Math.round((val.litros / totalLitros) * 100) : 0,
  }));
});

const paymentEntries = computed(() => {
  const byPay = ops.value?.by_payment || {};
  const totalVenta = Object.values(byPay).reduce(
    (s, v) => s + (v.venta || 0),
    0
  );
  return Object.entries(byPay).map(([name, val]) => ({
    name,
    ...val,
    pct: totalVenta > 0 ? Math.round((val.venta / totalVenta) * 100) : 0,
  }));
});

// Loyalty
const tierEntries = computed(() => {
  const tiers = loyalty.value?.tiers || {};
  const total = Object.values(tiers).reduce((s, v) => s + v, 0) || 1;
  const tierConfig = {
    Oro: { emoji: '🥇', color: 'bg-amber-400' },
    Plata: { emoji: '🥈', color: 'bg-slate-400' },
    Bronce: { emoji: '🥉', color: 'bg-amber-700' },
  };
  return Object.entries(tiers).map(([name, count]) => ({
    name,
    count,
    pct: Math.round((count / total) * 100),
    ...(tierConfig[name] || { emoji: '', color: 'bg-gray-400' }),
  }));
});

const segmentEntries = computed(() => {
  const segs = loyalty.value?.segments || {};
  const total = Object.values(segs).reduce((s, v) => s + v, 0) || 1;
  const segConfig = {
    Frecuente: { color: 'bg-blue-500' },
    Ocasional: { color: 'bg-amber-500' },
    Nuevo: { color: 'bg-green-500' },
  };
  return Object.entries(segs).map(([name, count]) => ({
    name,
    count,
    pct: Math.round((count / total) * 100),
    ...(segConfig[name] || { color: 'bg-gray-400' }),
  }));
});

const topProducts = computed(() => {
  const prods = loyalty.value?.top_products || {};
  return Object.entries(prods).map(([name, val]) => ({ name, ...val }));
});

// Geography
const postalEntries = computed(() => {
  const byCP = geo.value?.by_postal_code || {};
  const maxCount = Math.max(...Object.values(byCP), 1);
  return Object.entries(byCP).map(([cp, count]) => ({
    cp,
    count,
    pct: Math.round((count / maxCount) * 100),
  }));
});

const favoriteStationEntries = computed(() => {
  const byStation = geo.value?.by_favorite_station || {};
  const maxCount = Math.max(...Object.values(byStation), 1);
  return Object.entries(byStation).map(([name, count]) => ({
    name,
    count,
    pct: Math.round((count / maxCount) * 100),
  }));
});

// Retention
const activityBuckets = computed(() => {
  const act = retention.value?.activity || {};
  return [
    {
      label: t('B2C_DASHBOARD.RETENTION.ACTIVE'),
      count: act.activos || 0,
      pct: act.activos_pct || 0,
      color: 'bg-green-500',
    },
    {
      label: t('B2C_DASHBOARD.RETENTION.WARM'),
      count: act.tibios || 0,
      pct: act.tibios_pct || 0,
      color: 'bg-yellow-400',
    },
    {
      label: t('B2C_DASHBOARD.RETENTION.COLD'),
      count: act.frios || 0,
      pct: act.frios_pct || 0,
      color: 'bg-orange-500',
    },
    {
      label: t('B2C_DASHBOARD.RETENTION.INACTIVE'),
      count: act.inactivos || 0,
      pct: act.inactivos_pct || 0,
      color: 'bg-red-500',
    },
  ];
});

const ltvEntries = computed(() => {
  const ltv = retention.value?.ltv_by_tier || {};
  const tierConfig = {
    Oro: { emoji: '🥇' },
    Plata: { emoji: '🥈' },
    Bronce: { emoji: '🥉' },
  };
  return Object.entries(ltv).map(([tier, val]) => ({
    tier,
    ...(tierConfig[tier] || { emoji: '' }),
    ...val,
  }));
});

// Trends
const weeklyVolume = computed(() => {
  const weekly = trends.value?.weekly_volume || {};
  const entries = Object.entries(weekly);
  const maxLitros = Math.max(...entries.map(([, v]) => v.litros), 1);
  return entries.map(([week, val]) => ({
    week: week.substring(5, 10), // MM-DD
    ...val,
    pct: Math.round((val.litros / maxLitros) * 100),
  }));
});

// Inline color helpers (UnoCSS doesn't reliably generate bg-* for bar fills)
const barStyle = pct => ({
  height: `${Math.max(Math.round((pct / 100) * 120), 8)}px`,
  backgroundColor: '#3b82f6',
});

const FUEL_COLORS = { Premium: '#ef4444', Diesel: '#2563eb', Magna: '#22c55e' };
const fuelColor = name => FUEL_COLORS[name] || '#22c55e';

const hBarStyle = (pct, color) => ({
  width: `${Math.max(pct, 4)}%`,
  backgroundColor: color,
});

const FUEL_ICONS = {
  Magna: '🟢',
  Premium: '🔴',
  Diesel: '🔵',
};

const PAYMENT_ICONS = {
  Efectivo: '💵',
  'Tarjeta de debito': '💳',
  'Tarjeta de credito': '💳',
  Transferencia: '🏦',
};
</script>

<template>
  <div class="flex flex-col flex-1 h-full overflow-auto bg-n-surface-1">
    <!-- Header -->
    <div
      class="flex items-center justify-between px-4 py-3 border-b border-n-strong bg-n-surface-1 sticky top-0 z-10"
    >
      <div class="flex items-center gap-3">
        <span class="i-lucide-bar-chart-3 size-5 text-n-slate-11" />
        <div>
          <h1 class="text-lg font-semibold text-n-slate-12">
            {{ $t('B2C_DASHBOARD.HEADER.TITLE') }}
          </h1>
          <p class="text-xs text-n-slate-11">
            {{ $t('B2C_DASHBOARD.HEADER.SUBTITLE') }}
          </p>
        </div>
      </div>

      <div class="flex items-center gap-2">
        <!-- Station filter -->
        <div class="relative">
          <Button
            :label="selectedStation || $t('B2C_DASHBOARD.FILTERS.ALL_STATIONS')"
            icon="i-lucide-fuel"
            variant="faded"
            color="slate"
            size="sm"
            @click="showStationMenu = !showStationMenu"
          />
          <div
            v-if="showStationMenu"
            class="absolute right-0 top-full mt-1 w-64 rounded-xl border border-n-strong bg-n-surface-2 shadow-lg z-50 overflow-hidden"
          >
            <div class="p-1.5 max-h-64 overflow-y-auto">
              <button
                class="w-full flex items-center gap-2 px-3 py-2 rounded-lg text-sm text-left transition-colors"
                :class="
                  !selectedStation
                    ? 'bg-blue-50 dark:bg-blue-950 text-blue-600 dark:text-blue-400 font-medium'
                    : 'text-n-slate-12 hover:bg-n-alpha-2'
                "
                @click="
                  selectedStation = '';
                  showStationMenu = false;
                "
              >
                {{ $t('B2C_DASHBOARD.FILTERS.ALL_STATIONS') }}
              </button>
              <button
                v-for="st in stationList"
                :key="st"
                class="w-full flex items-center gap-2 px-3 py-2 rounded-lg text-sm text-left transition-colors"
                :class="
                  selectedStation === st
                    ? 'bg-blue-50 dark:bg-blue-950 text-blue-600 dark:text-blue-400 font-medium'
                    : 'text-n-slate-12 hover:bg-n-alpha-2'
                "
                @click="
                  selectedStation = st;
                  showStationMenu = false;
                "
              >
                {{ st }}
              </button>
            </div>
          </div>
          <div
            v-if="showStationMenu"
            class="fixed inset-0 z-40"
            @click="showStationMenu = false"
          />
        </div>

        <!-- Period filter -->
        <div class="relative">
          <Button
            :label="periodLabel"
            icon="i-lucide-calendar"
            variant="faded"
            color="slate"
            size="sm"
            @click="showPeriodMenu = !showPeriodMenu"
          />
          <div
            v-if="showPeriodMenu"
            class="absolute right-0 top-full mt-1 w-64 rounded-xl border border-n-strong bg-n-surface-2 shadow-lg z-50 overflow-hidden"
          >
            <div class="p-1.5">
              <button
                v-for="preset in PERIOD_PRESETS.filter(p => p.key !== 'custom')"
                :key="preset.key"
                class="w-full flex items-center gap-2 px-3 py-2 rounded-lg text-sm text-left transition-colors"
                :class="
                  selectedPeriod === preset.key
                    ? 'bg-blue-50 dark:bg-blue-950 text-blue-600 dark:text-blue-400 font-medium'
                    : 'text-n-slate-12 hover:bg-n-alpha-2'
                "
                @click="selectPeriod(preset.key)"
              >
                <span
                  class="size-1.5 rounded-full flex-shrink-0"
                  :class="
                    selectedPeriod === preset.key
                      ? 'bg-blue-500'
                      : 'bg-transparent'
                  "
                />
                {{ preset.label }}
              </button>
            </div>
            <div class="border-t border-n-strong" />
            <div class="p-3">
              <p class="text-xs font-medium text-n-slate-11 mb-2">
                {{ $t('B2C_DASHBOARD.FILTERS.CUSTOM_RANGE') }}
              </p>
              <div class="flex flex-col gap-2">
                <div class="flex flex-col gap-1">
                  <label class="text-[10px] text-n-slate-10">
                    {{ $t('B2C_DASHBOARD.FILTERS.FROM') }}
                  </label>
                  <input
                    v-model="customStartDate"
                    type="date"
                    class="w-full px-2.5 py-1.5 text-xs rounded-lg border border-n-strong bg-n-alpha-1 text-n-slate-12 focus:outline-none focus:ring-1 focus:ring-blue-500"
                    @focus="selectedPeriod = 'custom'"
                  />
                </div>
                <div class="flex flex-col gap-1">
                  <label class="text-[10px] text-n-slate-10">
                    {{ $t('B2C_DASHBOARD.FILTERS.TO') }}
                  </label>
                  <input
                    v-model="customEndDate"
                    type="date"
                    class="w-full px-2.5 py-1.5 text-xs rounded-lg border border-n-strong bg-n-alpha-1 text-n-slate-12 focus:outline-none focus:ring-1 focus:ring-blue-500"
                    @focus="selectedPeriod = 'custom'"
                  />
                </div>
              </div>
              <Button
                v-if="selectedPeriod === 'custom'"
                :label="$t('B2C_DASHBOARD.FILTERS.APPLY')"
                variant="faded"
                color="blue"
                size="xs"
                class="mt-2 w-full"
                @click="showPeriodMenu = false"
              />
            </div>
          </div>
          <div
            v-if="showPeriodMenu"
            class="fixed inset-0 z-40"
            @click="showPeriodMenu = false"
          />
        </div>
      </div>
    </div>

    <!-- Loading -->
    <div v-if="isLoading" class="flex items-center justify-center flex-1">
      <Spinner />
    </div>

    <!-- Content -->
    <div v-else-if="data" class="flex-1 px-6 py-6 overflow-y-auto">
      <div class="w-full mx-auto max-w-7xl flex flex-col gap-8">
        <!-- OPERACION -->
        <div>
          <h2
            class="text-xs font-bold text-n-slate-10 uppercase tracking-widest mb-4"
          >
            {{ $t('B2C_DASHBOARD.OPERATIONS.TITLE') }}
          </h2>

          <!-- KPI Cards -->
          <div
            class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-5 gap-4 mb-6"
          >
            <div
              class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <p class="text-xs text-n-slate-10 mb-1">
                {{ $t('B2C_DASHBOARD.OPERATIONS.PERIOD_LITERS') }}
              </p>
              <p class="text-2xl font-bold text-n-slate-12">
                {{ formatNumber(ops.total_litros) }}
              </p>
            </div>
            <div
              class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <p class="text-xs text-n-slate-10 mb-1">
                {{ $t('B2C_DASHBOARD.OPERATIONS.TOTAL_SALES') }}
              </p>
              <p class="text-2xl font-bold text-green-600 dark:text-green-400">
                {{ formatMXN(ops.total_venta) }}
              </p>
            </div>
            <div
              class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <p class="text-xs text-n-slate-10 mb-1">
                {{ $t('B2C_DASHBOARD.OPERATIONS.TOTAL_REFILLS') }}
              </p>
              <p class="text-2xl font-bold text-n-slate-12">
                {{ formatNumber(ops.total_recargas) }}
              </p>
            </div>
            <div
              class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <p class="text-xs text-n-slate-10 mb-1">
                {{ $t('B2C_DASHBOARD.OPERATIONS.AVG_TICKET') }}
              </p>
              <p class="text-2xl font-bold text-blue-600 dark:text-blue-400">
                {{ formatMXN(ops.ticket_promedio) }}
              </p>
            </div>
            <div
              class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <p class="text-xs text-n-slate-10 mb-1">
                {{ $t('B2C_DASHBOARD.OPERATIONS.ACTIVE_STATIONS') }}
              </p>
              <p class="text-2xl font-bold text-n-slate-12">
                {{ ops.stations_active || 0 }}
              </p>
            </div>
          </div>

          <!-- Volume by station + Fuel mix -->
          <div class="grid grid-cols-1 md:grid-cols-3 gap-4 mb-4">
            <!-- Volume by station -->
            <div
              class="md:col-span-2 p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
                {{ $t('B2C_DASHBOARD.OPERATIONS.VOLUME_BY_STATION') }}
              </h3>
              <div class="flex flex-col gap-2">
                <div
                  v-for="st in stationEntries"
                  :key="st.name"
                  class="flex items-center gap-3"
                >
                  <span
                    class="text-xs font-medium text-n-slate-12 w-44 truncate flex-shrink-0"
                  >
                    {{ st.name }}
                  </span>
                  <div
                    class="flex-1 h-7 bg-slate-100 dark:bg-slate-800 rounded-md overflow-hidden relative"
                  >
                    <div
                      class="h-full rounded-md"
                      :style="hBarStyle(st.pct, '#3b82f6')"
                    />
                    <span
                      class="absolute inset-0 flex items-center px-2.5 text-[11px] font-semibold text-n-slate-12"
                    >
                      {{
                        $t('B2C_DASHBOARD.OPERATIONS.LITERS_UNIT', {
                          value: formatNumber(st.litros),
                        })
                      }}
                    </span>
                  </div>
                  <span
                    class="text-xs text-n-slate-10 w-16 text-right flex-shrink-0"
                  >
                    {{
                      $t('B2C_DASHBOARD.OPERATIONS.REFILLS_UNIT', {
                        value: st.recargas,
                      })
                    }}
                  </span>
                </div>
              </div>
            </div>

            <!-- Fuel mix -->
            <div
              class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
                {{ $t('B2C_DASHBOARD.OPERATIONS.FUEL_MIX') }}
              </h3>
              <div class="flex flex-col gap-3">
                <div
                  v-for="fuel in fuelEntries"
                  :key="fuel.name"
                  class="flex flex-col gap-1"
                >
                  <div class="flex items-center justify-between">
                    <span class="text-sm text-n-slate-12">
                      {{ FUEL_ICONS[fuel.name] || '⛽' }} {{ fuel.name }}
                    </span>
                    <span class="text-xs text-n-slate-10">
                      {{
                        $t('B2C_DASHBOARD.OPERATIONS.PERCENT', {
                          value: fuel.pct,
                        })
                      }}
                    </span>
                  </div>
                  <div
                    class="h-2.5 bg-slate-100 dark:bg-slate-800 rounded-full overflow-hidden"
                  >
                    <div
                      class="h-full rounded-full"
                      :style="hBarStyle(fuel.pct, fuelColor(fuel.name))"
                    />
                  </div>
                  <span class="text-xs text-n-slate-10">
                    {{
                      $t('B2C_DASHBOARD.OPERATIONS.LITERS_UNIT', {
                        value: formatNumber(fuel.litros),
                      })
                    }}
                  </span>
                </div>
              </div>

              <!-- Fuel prices -->
              <div class="mt-4 pt-3 border-t border-n-strong">
                <p class="text-xs text-n-slate-10 mb-2">
                  {{ $t('B2C_DASHBOARD.OPERATIONS.AVG_PRICE_PER_LITER') }}
                </p>
                <div
                  v-for="(price, fuelType) in ops.fuel_prices || {}"
                  :key="fuelType"
                  class="flex items-center justify-between text-xs text-n-slate-11 py-0.5"
                >
                  <span>{{ fuelType }}</span>
                  <span class="font-medium text-n-slate-12">
                    {{ $t('B2C_DASHBOARD.OPERATIONS.PRICE', { value: price }) }}
                  </span>
                </div>
              </div>
            </div>
          </div>

          <!-- Payment methods -->
          <div
            class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
              {{ $t('B2C_DASHBOARD.OPERATIONS.PAYMENT_METHOD') }}
            </h3>
            <div class="flex flex-col gap-2">
              <div
                v-for="pay in paymentEntries"
                :key="pay.name"
                class="flex items-center gap-3"
              >
                <span class="text-sm w-40 flex-shrink-0 text-n-slate-12">
                  {{ PAYMENT_ICONS[pay.name] || '💰' }} {{ pay.name }}
                </span>
                <div
                  class="flex-1 h-6 bg-slate-100 dark:bg-slate-800 rounded-md overflow-hidden relative"
                >
                  <div
                    class="h-full rounded-md"
                    :style="hBarStyle(pay.pct, '#3b82f6')"
                  />
                  <span
                    class="absolute inset-0 flex items-center px-2.5 text-[11px] font-semibold text-n-slate-12"
                  >
                    {{
                      $t('B2C_DASHBOARD.OPERATIONS.PERCENT', { value: pay.pct })
                    }}
                  </span>
                </div>
                <span
                  class="text-xs font-medium text-green-600 dark:text-green-400 w-24 text-right flex-shrink-0"
                >
                  {{ formatMXN(pay.venta) }}
                </span>
              </div>
            </div>
          </div>
        </div>

        <!-- PROGRAMA DE LEALTAD -->
        <div>
          <h2
            class="text-xs font-bold text-n-slate-10 uppercase tracking-widest mb-4"
          >
            {{ $t('B2C_DASHBOARD.LOYALTY.TITLE') }}
          </h2>

          <!-- Loyalty KPIs -->
          <div
            class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-5 gap-4 mb-6"
          >
            <div
              class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <p class="text-xs text-n-slate-10 mb-1">
                {{ $t('B2C_DASHBOARD.LOYALTY.REGISTERED_CLIENTS') }}
              </p>
              <p class="text-2xl font-bold text-n-slate-12">
                {{ formatNumber(loyalty.total_registered) }}
              </p>
            </div>
            <div
              class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <p class="text-xs text-n-slate-10 mb-1">
                {{ $t('B2C_DASHBOARD.LOYALTY.POINTS_ISSUED') }}
              </p>
              <p class="text-2xl font-bold text-amber-600 dark:text-amber-400">
                {{ formatNumber(loyalty.puntos_emitidos) }}
              </p>
            </div>
            <div
              class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <p class="text-xs text-n-slate-10 mb-1">
                {{ $t('B2C_DASHBOARD.LOYALTY.POINTS_REDEEMED') }}
              </p>
              <p class="text-2xl font-bold text-n-slate-12">
                {{ formatNumber(loyalty.puntos_canjeados) }}
              </p>
            </div>
            <div
              class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <p class="text-xs text-n-slate-10 mb-1">
                {{ $t('B2C_DASHBOARD.LOYALTY.PERIOD_REDEMPTIONS') }}
              </p>
              <p class="text-2xl font-bold text-n-slate-12">
                {{ loyalty.canjes_count || 0 }}
              </p>
            </div>
            <div
              class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <p class="text-xs text-n-slate-10 mb-1">
                {{ $t('B2C_DASHBOARD.LOYALTY.REDEMPTION_RATE') }}
              </p>
              <p class="text-2xl font-bold text-teal-600 dark:text-teal-400">
                {{ formatPct(loyalty.tasa_canje) }}
              </p>
            </div>
          </div>

          <!-- Tiers + Segments + Products -->
          <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
            <!-- Tiers -->
            <div
              class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
                {{ $t('B2C_DASHBOARD.LOYALTY.CLIENTS_BY_TIER') }}
              </h3>
              <div class="flex flex-col gap-3">
                <div
                  v-for="tier in tierEntries"
                  :key="tier.name"
                  class="flex items-center justify-between p-3 rounded-lg bg-n-alpha-2 dark:bg-n-alpha-3"
                >
                  <div class="flex items-center gap-2">
                    <span>{{ tier.emoji }}</span>
                    <span class="text-sm font-medium text-n-slate-12">
                      {{ tier.name }}
                    </span>
                  </div>
                  <div class="text-right">
                    <span class="text-lg font-bold text-n-slate-12">
                      {{ tier.count }}
                    </span>
                    <span class="text-xs text-n-slate-10 ml-1">
                      {{
                        $t('B2C_DASHBOARD.LOYALTY.PERCENT_PARENS', {
                          value: tier.pct,
                        })
                      }}
                    </span>
                  </div>
                </div>
              </div>
            </div>

            <!-- Segments + Contactability -->
            <div
              class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
                {{ $t('B2C_DASHBOARD.LOYALTY.SEGMENTATION') }}
              </h3>
              <div class="flex flex-col gap-3 mb-4">
                <div
                  v-for="seg in segmentEntries"
                  :key="seg.name"
                  class="flex items-center justify-between"
                >
                  <div class="flex items-center gap-2">
                    <span class="size-2.5 rounded-full" :class="seg.color" />
                    <span class="text-sm text-n-slate-12">{{ seg.name }}</span>
                  </div>
                  <span class="text-sm font-bold text-n-slate-12">
                    {{ seg.count }}
                    <span class="text-xs text-n-slate-10 font-normal">
                      {{
                        $t('B2C_DASHBOARD.LOYALTY.PERCENT_PARENS', {
                          value: seg.pct,
                        })
                      }}
                    </span>
                  </span>
                </div>
              </div>

              <!-- Contactability -->
              <div class="pt-3 border-t border-n-strong">
                <p class="text-xs text-n-slate-10 mb-2">
                  {{ $t('B2C_DASHBOARD.LOYALTY.CONTACTABILITY') }}
                </p>
                <div class="flex flex-col gap-1.5">
                  <div
                    class="flex items-center justify-between text-xs text-n-slate-11"
                  >
                    <span>
                      {{ $t('B2C_DASHBOARD.LOYALTY.WHATSAPP_OPTIN') }}
                    </span>
                    <span class="font-bold text-n-slate-12">
                      {{ formatPct(loyalty.contactability?.whatsapp_pct) }}
                    </span>
                  </div>
                  <div
                    class="flex items-center justify-between text-xs text-n-slate-11"
                  >
                    <span>
                      {{ $t('B2C_DASHBOARD.LOYALTY.WITH_EMAIL') }}
                    </span>
                    <span class="font-bold text-n-slate-12">
                      {{ formatPct(loyalty.contactability?.email_pct) }}
                    </span>
                  </div>
                  <div
                    class="flex items-center justify-between text-xs text-n-slate-11"
                  >
                    <span>
                      {{ $t('B2C_DASHBOARD.LOYALTY.WITH_PHONE') }}
                    </span>
                    <span class="font-bold text-n-slate-12">
                      {{ formatPct(loyalty.contactability?.phone_pct) }}
                    </span>
                  </div>
                </div>
              </div>
            </div>

            <!-- Top products -->
            <div
              class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
                {{ $t('B2C_DASHBOARD.LOYALTY.TOP_REDEEMED_PRODUCTS') }}
              </h3>
              <div class="flex flex-col gap-2">
                <div
                  v-for="(prod, idx) in topProducts"
                  :key="prod.name"
                  class="flex items-center gap-2 py-1.5"
                  :class="
                    idx < topProducts.length - 1 ? 'border-b border-n-weak' : ''
                  "
                >
                  <span
                    class="text-xs font-bold text-n-slate-10 w-5 flex-shrink-0"
                  >
                    {{ $t('B2C_DASHBOARD.LOYALTY.RANK', { value: idx + 1 }) }}
                  </span>
                  <span class="text-sm text-n-slate-12 flex-1 truncate">
                    {{ prod.name }}
                  </span>
                  <span class="text-xs text-n-slate-10 flex-shrink-0">
                    {{
                      $t('B2C_DASHBOARD.LOYALTY.REDEMPTIONS_COUNT', {
                        count: prod.canjes,
                      })
                    }}
                  </span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- GEOGRAFIA & ALCANCE -->
        <div>
          <h2
            class="text-xs font-bold text-n-slate-10 uppercase tracking-widest mb-4"
          >
            {{ $t('B2C_DASHBOARD.GEOGRAPHY.TITLE') }}
          </h2>

          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <!-- By postal code -->
            <div
              class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <h3 class="text-sm font-semibold text-n-slate-12 mb-1">
                {{ $t('B2C_DASHBOARD.GEOGRAPHY.CLIENTS_BY_POSTAL') }}
              </h3>
              <p class="text-xs text-n-slate-10 mb-4">
                {{
                  $t('B2C_DASHBOARD.GEOGRAPHY.POSTAL_CODES_WITH_CLIENTS', {
                    count: geo.total_postal_codes || 0,
                  })
                }}
              </p>
              <div class="flex flex-col gap-1.5">
                <div
                  v-for="cp in postalEntries"
                  :key="cp.cp"
                  class="flex items-center gap-3"
                >
                  <span
                    class="text-xs font-mono font-medium text-n-slate-12 w-14 flex-shrink-0"
                  >
                    {{ cp.cp }}
                  </span>
                  <div
                    class="flex-1 h-5 bg-slate-100 dark:bg-slate-800 rounded-md overflow-hidden"
                  >
                    <div
                      class="h-full rounded-md"
                      :style="hBarStyle(cp.pct, '#6366f1')"
                    />
                  </div>
                  <span
                    class="text-xs text-n-slate-10 w-10 text-right flex-shrink-0"
                  >
                    {{ cp.count }}
                  </span>
                </div>
              </div>
            </div>

            <!-- By favorite station -->
            <div
              class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
                {{ $t('B2C_DASHBOARD.GEOGRAPHY.FAVORITE_STATION') }}
              </h3>
              <div class="flex flex-col gap-1.5">
                <div
                  v-for="st in favoriteStationEntries"
                  :key="st.name"
                  class="flex items-center gap-3"
                >
                  <span
                    class="text-xs font-medium text-n-slate-12 w-44 truncate flex-shrink-0"
                  >
                    {{ st.name }}
                  </span>
                  <div
                    class="flex-1 h-5 bg-slate-100 dark:bg-slate-800 rounded-md overflow-hidden"
                  >
                    <div
                      class="h-full rounded-md"
                      :style="hBarStyle(st.pct, '#14b8a6')"
                    />
                  </div>
                  <span
                    class="text-xs text-n-slate-10 w-10 text-right flex-shrink-0"
                  >
                    {{ st.count }}
                  </span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- RETENCION & COMPORTAMIENTO -->
        <div>
          <h2
            class="text-xs font-bold text-n-slate-10 uppercase tracking-widest mb-4"
          >
            {{ $t('B2C_DASHBOARD.RETENTION.TITLE') }}
          </h2>

          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <!-- Activity buckets -->
            <div
              class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
                {{ $t('B2C_DASHBOARD.RETENTION.CLIENT_ACTIVITY') }}
              </h3>
              <div class="flex flex-col gap-3">
                <div
                  v-for="bucket in activityBuckets"
                  :key="bucket.label"
                  class="flex items-center gap-3"
                >
                  <span
                    class="size-3 rounded-full flex-shrink-0"
                    :class="bucket.color"
                  />
                  <span class="text-sm text-n-slate-12 flex-1">
                    {{ bucket.label }}
                  </span>
                  <span class="text-sm font-bold text-n-slate-12">
                    {{ bucket.count }}
                  </span>
                  <span class="text-xs text-n-slate-10 w-12 text-right">
                    {{ formatPct(bucket.pct) }}
                  </span>
                </div>
              </div>
              <div class="mt-4 pt-3 border-t border-n-strong">
                <div
                  class="flex items-center justify-between text-xs text-n-slate-11"
                >
                  <span>
                    {{ $t('B2C_DASHBOARD.RETENTION.NEW_THIS_MONTH') }}
                  </span>
                  <span class="font-bold text-green-600 dark:text-green-400">
                    {{
                      $t('B2C_DASHBOARD.RETENTION.PLUS_COUNT', {
                        count: retention.new_this_month || 0,
                      })
                    }}
                  </span>
                </div>
              </div>
            </div>

            <!-- LTV by tier -->
            <div
              class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
            >
              <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
                {{ $t('B2C_DASHBOARD.RETENTION.VALUE_BY_TIER') }}
              </h3>
              <div class="flex flex-col gap-3">
                <div
                  v-for="ltv in ltvEntries"
                  :key="ltv.tier"
                  class="p-3 rounded-lg bg-n-alpha-2 dark:bg-n-alpha-3"
                >
                  <div class="flex items-center gap-2 mb-2">
                    <span>{{ ltv.emoji }}</span>
                    <span class="text-sm font-semibold text-n-slate-12">
                      {{ ltv.tier }}
                    </span>
                    <span class="text-xs text-n-slate-10">
                      {{
                        $t('B2C_DASHBOARD.RETENTION.CLIENTS_COUNT', {
                          count: ltv.count,
                        })
                      }}
                    </span>
                  </div>
                  <div class="grid grid-cols-3 gap-2 text-xs">
                    <div>
                      <p class="text-n-slate-10">
                        {{ $t('B2C_DASHBOARD.RETENTION.ACCUMULATED_LITERS') }}
                      </p>
                      <p class="font-bold text-n-slate-12">
                        {{ formatNumber(ltv.avg_litros_acumulados) }}
                      </p>
                    </div>
                    <div>
                      <p class="text-n-slate-10">
                        {{ $t('B2C_DASHBOARD.RETENTION.AVG_REFILLS') }}
                      </p>
                      <p class="font-bold text-n-slate-12">
                        {{ ltv.avg_recargas }}
                      </p>
                    </div>
                    <div>
                      <p class="text-n-slate-10">
                        {{ $t('B2C_DASHBOARD.RETENTION.AVG_TICKET') }}
                      </p>
                      <p class="font-bold text-green-600 dark:text-green-400">
                        {{ formatMXN(ltv.avg_recarga_value) }}
                      </p>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- TENDENCIAS -->
        <div v-if="weeklyVolume.length > 0">
          <h2
            class="text-xs font-bold text-n-slate-10 uppercase tracking-widest mb-4"
          >
            {{ $t('B2C_DASHBOARD.TRENDS.TITLE') }}
          </h2>

          <div
            class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
              {{ $t('B2C_DASHBOARD.TRENDS.WEEKLY_VOLUME') }}
            </h3>
            <div class="flex gap-2 items-end">
              <div
                v-for="week in weeklyVolume"
                :key="week.week"
                class="flex-1 text-center"
              >
                <p class="text-[10px] text-n-slate-10 font-medium mb-1">
                  {{ formatNumber(week.litros) }}
                </p>
                <div class="w-full rounded-t" :style="barStyle(week.pct)" />
                <p class="text-[9px] text-n-slate-10 mt-1">
                  {{ week.week }}
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Error state -->
    <div v-else class="flex items-center justify-center flex-1">
      <p class="text-n-slate-11">
        {{ $t('B2C_DASHBOARD.ERROR.LOAD_FAILED') }}
      </p>
    </div>
  </div>
</template>
