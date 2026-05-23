<script setup>
import { ref, computed, onMounted, watch } from 'vue';
import { useRouter } from 'vue-router';
import { useI18n } from 'vue-i18n';
import PipelineAPI from 'dashboard/api/pipelines';
import {
  STATUS_OPTIONS,
  PRIORITY_OPTIONS,
  ACTIVITY_TYPES,
} from 'dashboard/components-next/Pipelines/pipelineConstants';

import Button from 'dashboard/components-next/button/Button.vue';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';

const { t } = useI18n();
const router = useRouter();
const stats = ref(null);
const isLoading = ref(true);

// -- Period filter --
const PERIOD_PRESETS = computed(() => [
  { key: 'all', label: t('PIPELINES.PERIODS.ALL_TIME') },
  { key: '7d', label: t('PIPELINES.PERIODS.LAST_7_DAYS') },
  { key: '30d', label: t('PIPELINES.PERIODS.LAST_30_DAYS') },
  { key: 'this_month', label: t('PIPELINES.PERIODS.THIS_MONTH') },
  { key: 'last_month', label: t('PIPELINES.PERIODS.LAST_MONTH') },
  { key: 'this_quarter', label: t('PIPELINES.PERIODS.THIS_QUARTER') },
  { key: 'this_year', label: t('PIPELINES.PERIODS.THIS_YEAR') },
  { key: 'custom', label: t('PIPELINES.PERIODS.CUSTOM') },
]);

const selectedPeriod = ref('all');
const customStartDate = ref('');
const customEndDate = ref('');
const showPeriodMenu = ref(false);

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
    return `${s}  →  ${e}`;
  }
  return preset?.label || t('PIPELINES.PERIODS.ALL_TIME');
});

const selectPeriod = key => {
  selectedPeriod.value = key;
  if (key !== 'custom') showPeriodMenu.value = false;
};

// -- Data fetch --
const fetchStats = async () => {
  isLoading.value = true;
  try {
    const { data } = await PipelineAPI.getStatsAll(dateRange.value);
    stats.value = data;
  } catch {
    stats.value = null;
  } finally {
    isLoading.value = false;
  }
};

// Re-fetch when period changes
watch(dateRange, () => fetchStats(), { deep: true });
onMounted(fetchStats);

// -- Formatters --
const formatMXN = val =>
  Number(val || 0).toLocaleString('es-MX', {
    style: 'currency',
    currency: 'MXN',
    minimumFractionDigits: 0,
  });

// -- Computed stats --
const statusDistribution = computed(() => {
  if (!stats.value) return [];
  return STATUS_OPTIONS.map(opt => ({
    ...opt,
    count: stats.value.status_distribution?.[opt.value] || 0,
    value: stats.value.status_values?.[opt.value] || 0,
  })).filter(s => s.count > 0);
});

const stageFunnel = computed(() => {
  if (!stats.value) return [];
  const dist = stats.value.stage_distribution || {};
  const vals = stats.value.stage_values || {};
  const maxCount = Math.max(...Object.values(dist), 1);
  return Object.entries(dist).map(([name, count]) => ({
    name,
    count,
    value: vals[name] || 0,
    percent: Math.round((count / maxCount) * 100),
  }));
});

const activityTotals = computed(() => {
  if (!stats.value) return [];
  const totals = stats.value.activity_totals || {};
  return ACTIVITY_TYPES.map(at => ({
    ...at,
    count: totals[at.value] || 0,
  }));
});

const totalActivities = computed(() =>
  activityTotals.value.reduce((sum, a) => sum + a.count, 0)
);

const priorityDistribution = computed(() => {
  if (!stats.value) return [];
  return PRIORITY_OPTIONS.map(opt => ({
    ...opt,
    count: stats.value.priority_distribution?.[opt.value] || 0,
  })).filter(p => p.count > 0);
});

const pipelineSummaries = computed(() => stats.value?.pipelines || []);

const winRate = computed(() => {
  if (!stats.value || !stats.value.total_count) return '0%';
  const clientes = stats.value.status_distribution?.cliente || 0;
  return `${Math.round((clientes / stats.value.total_count) * 100)}%`;
});

const avgDealValue = computed(() => {
  if (!stats.value || !stats.value.total_count) return formatMXN(0);
  return formatMXN(stats.value.total_value / stats.value.total_count);
});

const STATUS_BG = {
  teal: 'bg-teal-500',
  blue: 'bg-blue-500',
  amber: 'bg-amber-500',
  iris: 'bg-yellow-400',
  ruby: 'bg-red-500',
  slate: 'bg-gray-500',
};

const ACTIVITY_COLORS = {
  blue: 'text-blue-500',
  teal: 'text-teal-500',
  amber: 'text-amber-500',
  iris: 'text-indigo-500',
};

const goToBoard = pipelineId => {
  router.push({
    name: 'pipelines_board_view',
    params: { pipelineId },
  });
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
            {{ $t('PIPELINES.DASHBOARD.TITLE') }}
          </h1>
          <p class="text-xs text-n-slate-11">
            {{ $t('PIPELINES.DASHBOARD.SUBTITLE') }}
          </p>
        </div>
      </div>

      <!-- Period selector -->
      <div class="relative">
        <Button
          :label="periodLabel"
          icon="i-lucide-calendar"
          variant="faded"
          color="slate"
          size="sm"
          @click="showPeriodMenu = !showPeriodMenu"
        />

        <!-- Dropdown -->
        <div
          v-if="showPeriodMenu"
          class="absolute right-0 top-full mt-1 w-64 rounded-xl border border-n-strong bg-n-surface-2 shadow-lg z-50 overflow-hidden"
        >
          <!-- Presets -->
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

          <!-- Divider -->
          <div class="border-t border-n-strong" />

          <!-- Custom range -->
          <div class="p-3">
            <p class="text-xs font-medium text-n-slate-11 mb-2">
              {{ $t('PIPELINES.DASHBOARD.CUSTOM_RANGE') }}
            </p>
            <div class="flex flex-col gap-2">
              <div class="flex flex-col gap-1">
                <label class="text-[10px] text-n-slate-10">
                  {{ $t('PIPELINES.DASHBOARD.FROM_LABEL') }}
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
                  {{ $t('PIPELINES.DASHBOARD.TO_LABEL') }}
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
              :label="$t('PIPELINES.DASHBOARD.APPLY')"
              variant="faded"
              color="blue"
              size="xs"
              class="mt-2 w-full"
              @click="showPeriodMenu = false"
            />
          </div>
        </div>

        <!-- Click-away overlay -->
        <div
          v-if="showPeriodMenu"
          class="fixed inset-0 z-40"
          @click="showPeriodMenu = false"
        />
      </div>
    </div>

    <!-- Loading -->
    <div v-if="isLoading" class="flex items-center justify-center flex-1">
      <Spinner />
    </div>

    <!-- Content -->
    <div v-else-if="stats" class="flex-1 px-6 py-6 overflow-y-auto">
      <div class="w-full mx-auto max-w-6xl flex flex-col gap-6">
        <!-- KPI Cards -->
        <div class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-4">
          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('PIPELINES.DASHBOARD.TOTAL_OPPORTUNITIES') }}
            </p>
            <p class="text-2xl font-bold text-n-slate-12">
              {{ stats.total_count }}
            </p>
          </div>

          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('PIPELINES.DASHBOARD.TOTAL_PIPELINE_VALUE') }}
            </p>
            <p class="text-2xl font-bold text-green-600 dark:text-green-400">
              {{ formatMXN(stats.total_value) }}
            </p>
          </div>

          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('PIPELINES.DASHBOARD.WIN_RATE') }}
            </p>
            <p class="text-2xl font-bold text-teal-600 dark:text-teal-400">
              {{ winRate }}
            </p>
          </div>

          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('PIPELINES.DASHBOARD.AVG_DEAL') }}
            </p>
            <p class="text-2xl font-bold text-blue-600 dark:text-blue-400">
              {{ avgDealValue }}
            </p>
          </div>

          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('PIPELINES.DASHBOARD.OVERDUE_ACTIONS') }}
            </p>
            <p
              class="text-2xl font-bold"
              :class="
                stats.overdue_count > 0 ? 'text-red-500' : 'text-n-slate-12'
              "
            >
              {{ stats.overdue_count }}
            </p>
          </div>

          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('PIPELINES.DASHBOARD.TOTAL_ACTIVITIES') }}
            </p>
            <p class="text-2xl font-bold text-n-slate-12">
              {{ totalActivities }}
            </p>
          </div>
        </div>

        <!-- Status Distribution -->
        <div
          class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
        >
          <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
            {{ $t('PIPELINES.DASHBOARD.STATUS_DISTRIBUTION') }}
          </h3>
          <div class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-3">
            <div
              v-for="s in statusDistribution"
              :key="s.value"
              class="flex flex-col gap-1.5 p-3 rounded-lg bg-n-alpha-2 dark:bg-n-alpha-3"
            >
              <div class="flex items-center gap-1.5">
                <span
                  class="size-2.5 rounded-full flex-shrink-0"
                  :class="STATUS_BG[s.color]"
                />
                <span class="text-xs font-medium text-n-slate-11 truncate">
                  {{ s.label }}
                </span>
              </div>
              <p class="text-xl font-bold text-n-slate-12">{{ s.count }}</p>
              <p class="text-xs text-green-600 dark:text-green-400">
                {{ formatMXN(s.value) }}
              </p>
            </div>
          </div>
        </div>

        <!-- Stage Funnel + Priority side by side -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
          <!-- Stage Funnel (2 cols) -->
          <div
            class="md:col-span-2 p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
              {{ $t('PIPELINES.DASHBOARD.STAGE_FUNNEL') }}
            </h3>
            <div class="flex flex-col gap-2">
              <div
                v-for="stage in stageFunnel"
                :key="stage.name"
                class="flex items-center gap-3"
              >
                <span
                  class="text-xs font-medium text-n-slate-12 w-28 truncate flex-shrink-0"
                >
                  {{ stage.name }}
                </span>
                <div
                  class="flex-1 h-7 bg-slate-100 dark:bg-slate-800 rounded-md overflow-hidden relative"
                >
                  <div
                    class="h-full bg-blue-500 rounded-md transition-all duration-500"
                    :style="{ width: `${Math.max(stage.percent, 4)}%` }"
                  />
                  <span
                    class="absolute inset-0 flex items-center px-2.5 text-[11px] font-semibold"
                    :class="
                      stage.percent > 40 ? 'text-white' : 'text-n-slate-12'
                    "
                  >
                    {{ stage.count }} {{ $t('PIPELINES.DASHBOARD.OPS_SUFFIX') }}
                  </span>
                </div>
                <span
                  class="text-xs font-medium text-green-600 dark:text-green-400 w-24 text-right flex-shrink-0"
                >
                  {{ formatMXN(stage.value) }}
                </span>
              </div>
            </div>
          </div>

          <!-- Priority breakdown -->
          <div
            class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
              {{ $t('PIPELINES.DASHBOARD.BY_PRIORITY') }}
            </h3>
            <div class="flex flex-col gap-3">
              <div
                v-for="p in priorityDistribution"
                :key="p.value"
                class="flex items-center justify-between p-3 rounded-lg bg-n-alpha-2 dark:bg-n-alpha-3"
              >
                <div class="flex items-center gap-2">
                  <span
                    class="size-4"
                    :class="[p.icon]"
                    :style="{
                      color:
                        p.color === 'ruby'
                          ? '#e54666'
                          : p.color === 'amber'
                            ? '#f59e0b'
                            : '#64748b',
                    }"
                  />
                  <span class="text-sm font-medium text-n-slate-12">
                    {{ p.label }}
                  </span>
                </div>
                <span class="text-lg font-bold text-n-slate-12">
                  {{ p.count }}
                </span>
              </div>
            </div>
          </div>
        </div>

        <!-- Activity Breakdown + Per-Pipeline Summary side by side -->
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
          <!-- Activity Breakdown -->
          <div
            class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
              {{ $t('PIPELINES.DASHBOARD.ACTIVITIES_RECORDED') }}
            </h3>
            <div class="grid grid-cols-2 gap-4">
              <div
                v-for="at in activityTotals"
                :key="at.value"
                class="flex items-center gap-3 p-4 rounded-lg bg-n-alpha-2 dark:bg-n-alpha-3"
              >
                <span
                  class="size-6"
                  :class="[at.icon, ACTIVITY_COLORS[at.color]]"
                />
                <div class="flex flex-col">
                  <p class="text-xl font-bold text-n-slate-12">
                    {{ at.count }}
                  </p>
                  <p class="text-xs text-n-slate-10">{{ at.label }}</p>
                </div>
              </div>
            </div>
          </div>

          <!-- Per-Pipeline Summary -->
          <div
            v-if="pipelineSummaries.length > 0"
            class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
              {{ $t('PIPELINES.DASHBOARD.BY_PIPELINE') }}
            </h3>
            <div class="flex flex-col gap-3">
              <div
                v-for="pl in pipelineSummaries"
                :key="pl.id"
                class="flex items-center justify-between p-3 rounded-lg bg-n-alpha-2 dark:bg-n-alpha-3 hover:bg-n-alpha-3 dark:hover:bg-n-alpha-4 cursor-pointer transition-colors group"
                @click="goToBoard(pl.id)"
              >
                <div class="flex flex-col gap-0.5">
                  <span
                    class="text-sm font-medium text-n-slate-12 group-hover:text-blue-600 dark:group-hover:text-blue-400 transition-colors"
                  >
                    {{ pl.name }}
                  </span>
                  <span class="text-xs text-n-slate-10">
                    {{ pl.total_count }}
                    {{ $t('PIPELINES.OPPORTUNITY.OPPORTUNITIES_SUFFIX') }}
                  </span>
                </div>
                <div class="flex items-center gap-2">
                  <span
                    class="text-sm font-bold text-green-600 dark:text-green-400"
                  >
                    {{ formatMXN(pl.total_value) }}
                  </span>
                  <span
                    class="i-lucide-chevron-right size-4 text-n-slate-10 group-hover:text-n-slate-12 transition-colors"
                  />
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Error state -->
    <div v-else class="flex items-center justify-center flex-1">
      <p class="text-n-slate-11">
        {{ $t('PIPELINES.DASHBOARD.ERROR_STATE') }}
      </p>
    </div>
  </div>
</template>
