<script setup>
import { ref, computed, onMounted, h } from 'vue';
import { useI18n } from 'vue-i18n';
import { useStore, useMapGetter } from 'dashboard/composables/store';
import { useLiveRefresh } from 'dashboard/composables/useLiveRefresh';
import {
  useVueTable,
  createColumnHelper,
  getCoreRowModel,
  getPaginationRowModel,
} from '@tanstack/vue-table';

import PipelineAPI from 'dashboard/api/pipelines';
import {
  STATUS_OPTIONS,
  ACTIVITY_TYPES,
} from 'dashboard/components-next/Pipelines/pipelineConstants';

import ReportHeader from './components/ReportHeader.vue';
import MetricCard from './components/overview/MetricCard.vue';
import AgentCell from './components/overview/AgentCell.vue';
import Table from 'dashboard/components/table/Table.vue';
import Pagination from 'dashboard/components/table/Pagination.vue';
import Spinner from 'shared/components/Spinner.vue';

const store = useStore();
const { t } = useI18n();

// ── Existing conversation/agent data ──
const uiFlags = useMapGetter('getOverviewUIFlags');
const agentStatus = useMapGetter('agents/getAgentStatus');
const accountConversationMetric = useMapGetter('getAccountConversationMetric');
const agentConversationMetric = useMapGetter('getAgentConversationMetric');
const agents = useMapGetter('agents/getAgents');

// ── Pipeline data ──
const pipelineStats = ref(null);
const agentPipelineMetrics = ref([]);
const isPipelineLoading = ref(true);

const fetchConversationData = () => {
  store.dispatch('fetchAccountConversationMetric');
  store.dispatch('fetchAgentConversationMetric');
};

const fetchPipelineData = async () => {
  try {
    const [statsRes, agentRes] = await Promise.all([
      PipelineAPI.getStatsAll(),
      PipelineAPI.getAgentSummary(),
    ]);
    pipelineStats.value = statsRes.data;
    agentPipelineMetrics.value = agentRes.data;
  } catch {
    // Pipeline overview fetch failed — silently ignored
  } finally {
    isPipelineLoading.value = false;
  }
};

const { startRefetching } = useLiveRefresh(fetchConversationData);

onMounted(() => {
  store.dispatch('agents/get');
  fetchConversationData();
  fetchPipelineData();
  startRefetching();
});

// ── Formatters ──
const formatMXN = val =>
  Number(val || 0).toLocaleString('es-MX', {
    style: 'currency',
    currency: 'MXN',
    minimumFractionDigits: 0,
  });

const formatMXNCompact = val => {
  const n = Number(val || 0);
  if (n >= 1_000_000) return `$${(n / 1_000_000).toFixed(1)}M`;
  if (n >= 1_000) return `$${(n / 1_000).toFixed(0)}K`;
  return `$${n}`;
};

// ── Conversation metrics ──
const convMetrics = computed(() => {
  const m = accountConversationMetric.value;
  return {
    open: m.open || 0,
    unattended: m.unattended || 0,
    unassigned: m.unassigned || 0,
    pending: m.pending || 0,
  };
});

// ── Agent status ──
const agentStatusMetrics = computed(() => agentStatus.value);

// ── Pipeline KPIs ──
const pipeKpis = computed(() => {
  if (!pipelineStats.value) return null;
  const s = pipelineStats.value;
  const clientes = s.status_distribution?.cliente || 0;
  const total = s.total_count || 0;
  return {
    total_count: total,
    total_value: s.total_value || 0,
    win_rate: total > 0 ? Math.round((clientes / total) * 100) : 0,
    overdue: s.overdue_count || 0,
    activities: Object.values(s.activity_totals || {}).reduce(
      (a, b) => a + b,
      0
    ),
  };
});

// ── Status distribution ──
const statusDistribution = computed(() => {
  if (!pipelineStats.value) return [];
  return STATUS_OPTIONS.map(opt => ({
    ...opt,
    count: pipelineStats.value.status_distribution?.[opt.value] || 0,
    value: pipelineStats.value.status_values?.[opt.value] || 0,
  })).filter(s => s.count > 0);
});

const STATUS_BG = {
  teal: 'bg-teal-500',
  blue: 'bg-blue-500',
  amber: 'bg-amber-500',
  iris: 'bg-yellow-400',
  ruby: 'bg-red-500',
  slate: 'bg-gray-500',
};

// ── Stage funnel ──
const stageFunnel = computed(() => {
  if (!pipelineStats.value) return [];
  const dist = pipelineStats.value.stage_distribution || {};
  const vals = pipelineStats.value.stage_values || {};
  const maxCount = Math.max(...Object.values(dist), 1);
  return Object.entries(dist).map(([name, count]) => ({
    name,
    count,
    value: vals[name] || 0,
    percent: Math.round((count / maxCount) * 100),
  }));
});

// ── Activity totals ──
const activityTotals = computed(() => {
  if (!pipelineStats.value) return [];
  const totals = pipelineStats.value.activity_totals || {};
  return ACTIVITY_TYPES.map(at => ({
    ...at,
    count: totals[at.value] || 0,
  }));
});

const ACTIVITY_COLORS = {
  blue: 'text-blue-500',
  teal: 'text-teal-500',
  amber: 'text-amber-500',
  iris: 'text-indigo-500',
};

// ── Combined Agent Table ──
const getAgentConvMetric = id =>
  agentConversationMetric.value.find(m => m.assignee_id === Number(id)) || {};
const getAgentPipeMetric = id =>
  agentPipelineMetrics.value.find(m => m.assignee_id === Number(id)) || {};

const tableData = computed(() =>
  agents.value
    .map(agent => {
      const conv = getAgentConvMetric(agent.id);
      const pipe = getAgentPipeMetric(agent.id);
      return {
        agent: agent.available_name || agent.name,
        email: agent.email,
        thumbnail: agent.thumbnail,
        status: agent.availability_status,
        conv_open: conv.open || 0,
        conv_unattended: conv.unattended || 0,
        opp_count: pipe.opportunities_count || 0,
        opp_value: pipe.total_value || 0,
        opp_won: pipe.won_count || 0,
        activities: pipe.activities_count || 0,
        overdue: pipe.overdue_count || 0,
      };
    })
    .sort((a, b) => {
      // Sort by pipeline value desc, then conv_open desc
      const valDiff = b.opp_value - a.opp_value;
      if (valDiff !== 0) return valDiff;
      return b.conv_open - a.conv_open;
    })
);

const numRender = cellProps =>
  h(
    'span',
    {
      class: cellProps.getValue()
        ? 'text-n-slate-12 font-medium'
        : 'text-n-slate-10',
    },
    cellProps.getValue() || '—'
  );

const mxnRender = cellProps =>
  h(
    'span',
    {
      class: cellProps.getValue()
        ? 'text-green-600 dark:text-green-400 font-medium text-xs'
        : 'text-n-slate-10',
    },
    cellProps.getValue() ? formatMXN(cellProps.getValue()) : '—'
  );

const overdueRender = cellProps =>
  h(
    'span',
    {
      class:
        cellProps.getValue() > 0 ? 'text-red-500 font-bold' : 'text-n-slate-10',
    },
    cellProps.getValue() || '—'
  );

const columnHelper = createColumnHelper();
const columns = computed(() => [
  columnHelper.accessor('agent', {
    header: t('LIVE_REPORTS.AGENT_TABLE.SELLER'),
    cell: cellProps => h(AgentCell, cellProps),
    size: 200,
  }),
  columnHelper.accessor('conv_open', {
    header: t('LIVE_REPORTS.AGENT_TABLE.OPEN_CONV'),
    cell: numRender,
    size: 90,
  }),
  columnHelper.accessor('conv_unattended', {
    header: t('LIVE_REPORTS.AGENT_TABLE.UNATTENDED'),
    cell: numRender,
    size: 90,
  }),
  columnHelper.accessor('opp_count', {
    header: t('LIVE_REPORTS.AGENT_TABLE.OPPORTUNITIES'),
    cell: numRender,
    size: 95,
  }),
  columnHelper.accessor('opp_value', {
    header: t('LIVE_REPORTS.AGENT_TABLE.PIPELINE_VALUE'),
    cell: mxnRender,
    size: 110,
  }),
  columnHelper.accessor('opp_won', {
    header: t('LIVE_REPORTS.AGENT_TABLE.WON'),
    cell: numRender,
    size: 70,
  }),
  columnHelper.accessor('activities', {
    header: t('LIVE_REPORTS.AGENT_TABLE.ACTIVITIES'),
    cell: numRender,
    size: 80,
  }),
  columnHelper.accessor('overdue', {
    header: t('LIVE_REPORTS.AGENT_TABLE.OVERDUE'),
    cell: overdueRender,
    size: 70,
  }),
]);

const table = useVueTable({
  get data() {
    return tableData.value;
  },
  get columns() {
    return columns.value;
  },
  enableSorting: false,
  getCoreRowModel: getCoreRowModel(),
  getPaginationRowModel: getPaginationRowModel(),
  initialState: {
    pagination: { pageSize: 25 },
  },
});
</script>

<template>
  <ReportHeader :header-title="$t('LIVE_REPORTS.TITLE')" />
  <div class="flex flex-col gap-4 pb-6">
    <!-- ═══ ROW 1: KPI Grid ═══ -->
    <div class="grid grid-cols-2 md:grid-cols-4 lg:grid-cols-8 gap-3">
      <!-- Conversaciones -->
      <div
        class="px-4 py-3 rounded-xl shadow outline-1 outline outline-n-container bg-n-solid-2"
      >
        <p class="text-xs text-n-slate-10 mb-0.5">
          {{ $t('LIVE_REPORTS.KPI.OPEN_CONVERSATIONS') }}
        </p>
        <p class="text-2xl font-bold text-n-slate-12 mb-0">
          {{ convMetrics.open }}
        </p>
      </div>
      <div
        class="px-4 py-3 rounded-xl shadow outline-1 outline outline-n-container bg-n-solid-2"
      >
        <p class="text-xs text-n-slate-10 mb-0.5">
          {{ $t('LIVE_REPORTS.KPI.UNATTENDED') }}
        </p>
        <p class="text-2xl font-bold text-n-slate-12 mb-0">
          {{ convMetrics.unattended }}
        </p>
      </div>
      <div
        class="px-4 py-3 rounded-xl shadow outline-1 outline outline-n-container bg-n-solid-2"
      >
        <p class="text-xs text-n-slate-10 mb-0.5">
          {{ $t('LIVE_REPORTS.KPI.UNASSIGNED') }}
        </p>
        <p class="text-2xl font-bold text-n-slate-12 mb-0">
          {{ convMetrics.unassigned }}
        </p>
      </div>
      <!-- Pipeline -->
      <div
        class="px-4 py-3 rounded-xl shadow outline-1 outline outline-n-container bg-n-solid-2"
      >
        <p class="text-xs text-n-slate-10 mb-0.5">
          {{ $t('LIVE_REPORTS.KPI.OPPORTUNITIES') }}
        </p>
        <p class="text-2xl font-bold text-n-slate-12 mb-0">
          {{ pipeKpis?.total_count || 0 }}
        </p>
      </div>
      <div
        class="px-4 py-3 rounded-xl shadow outline-1 outline outline-n-container bg-n-solid-2"
      >
        <p class="text-xs text-n-slate-10 mb-0.5">
          {{ $t('LIVE_REPORTS.KPI.PIPELINE_VALUE') }}
        </p>
        <p class="text-2xl font-bold text-green-600 dark:text-green-400 mb-0">
          {{ formatMXNCompact(pipeKpis?.total_value) }}
        </p>
      </div>
      <div
        class="px-4 py-3 rounded-xl shadow outline-1 outline outline-n-container bg-n-solid-2"
      >
        <p class="text-xs text-n-slate-10 mb-0.5">
          {{ $t('LIVE_REPORTS.KPI.CLOSE_RATE') }}
        </p>
        <p class="text-2xl font-bold text-teal-600 dark:text-teal-400 mb-0">
          <!-- eslint-disable-next-line vue/no-bare-strings-in-template -->
          {{ pipeKpis?.win_rate || 0 }}%
        </p>
      </div>
      <div
        class="px-4 py-3 rounded-xl shadow outline-1 outline outline-n-container bg-n-solid-2"
      >
        <p class="text-xs text-n-slate-10 mb-0.5">
          {{ $t('LIVE_REPORTS.KPI.OVERDUE_ACTIONS') }}
        </p>
        <p
          class="text-2xl font-bold mb-0"
          :class="
            (pipeKpis?.overdue || 0) > 0 ? 'text-red-500' : 'text-n-slate-12'
          "
        >
          {{ pipeKpis?.overdue || 0 }}
        </p>
      </div>
      <!-- Equipo -->
      <div
        class="px-4 py-3 rounded-xl shadow outline-1 outline outline-n-container bg-n-solid-2"
      >
        <p class="text-xs text-n-slate-10 mb-0.5">
          {{ $t('LIVE_REPORTS.KPI.TEAM_ONLINE') }}
        </p>
        <p class="text-2xl font-bold mb-0">
          <span class="text-green-600">{{
            agentStatusMetrics.online || 0
          }}</span>
          <!-- eslint-disable-next-line vue/no-bare-strings-in-template -->
          <span class="text-n-slate-10 text-sm font-normal">
            /
            {{
              (agentStatusMetrics.online || 0) +
              (agentStatusMetrics.busy || 0) +
              (agentStatusMetrics.offline || 0)
            }}</span
          >
        </p>
      </div>
    </div>

    <!-- ═══ ROW 2: Agent Performance Table ═══ -->
    <MetricCard :header="$t('LIVE_REPORTS.AGENT_TABLE.TITLE')">
      <div class="flex flex-col flex-1 w-full">
        <div
          v-if="uiFlags.isFetchingAgentConversationMetric || isPipelineLoading"
          class="items-center flex text-base justify-center p-8"
        >
          <Spinner />
          <span class="text-n-slate-11 ml-2">{{
            $t('LIVE_REPORTS.AGENT_TABLE.LOADING')
          }}</span>
        </div>
        <template v-else-if="agents.length">
          <Table :table="table" class="max-h-[calc(100vh-21.875rem)]" />
          <Pagination class="mt-2" :table="table" />
        </template>
        <div v-else class="text-center py-8 text-n-slate-11">
          {{ $t('LIVE_REPORTS.AGENT_TABLE.EMPTY') }}
        </div>
      </div>
    </MetricCard>

    <!-- ═══ ROW 3: Status Distribution + Stage Funnel ═══ -->
    <div v-if="pipelineStats" class="flex flex-col md:flex-row gap-4">
      <!-- Status Distribution -->
      <div class="flex-1">
        <MetricCard :header="$t('LIVE_REPORTS.STATUS_DISTRIBUTION')">
          <div class="grid grid-cols-2 md:grid-cols-3 gap-3 w-full">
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
        </MetricCard>
      </div>

      <!-- Activity Breakdown -->
      <div class="md:w-[320px] md:max-w-[320px] flex-shrink-0">
        <MetricCard :header="$t('LIVE_REPORTS.ACTIVITIES')">
          <div class="grid grid-cols-2 gap-3 w-full">
            <div
              v-for="at in activityTotals"
              :key="at.value"
              class="flex items-center gap-2.5 p-3 rounded-lg bg-n-alpha-2 dark:bg-n-alpha-3"
            >
              <span
                class="size-5"
                :class="[at.icon, ACTIVITY_COLORS[at.color]]"
              />
              <div class="flex flex-col">
                <p class="text-lg font-bold text-n-slate-12 leading-none">
                  {{ at.count }}
                </p>
                <p class="text-[10px] text-n-slate-10 mt-0.5">{{ at.label }}</p>
              </div>
            </div>
          </div>
        </MetricCard>
      </div>
    </div>

    <!-- ═══ ROW 4: Stage Funnel ═══ -->
    <MetricCard
      v-if="stageFunnel.length"
      :header="$t('LIVE_REPORTS.STAGE_FUNNEL')"
    >
      <div class="flex flex-col gap-3 w-full">
        <div
          v-for="stage in stageFunnel"
          :key="stage.name"
          class="flex flex-col gap-1"
        >
          <div class="flex items-center justify-between text-xs">
            <span class="font-medium text-n-slate-12">{{ stage.name }}</span>
            <!-- eslint-disable-next-line vue/no-bare-strings-in-template -->
            <span class="text-n-slate-10">
              {{ stage.count }} — {{ formatMXN(stage.value) }}
            </span>
          </div>
          <div
            class="w-full h-6 bg-n-alpha-3 dark:bg-n-alpha-4 rounded-md overflow-hidden"
          >
            <div
              class="h-full bg-blue-500 dark:bg-blue-400 rounded-md transition-all duration-500 flex items-center justify-end pr-2"
              :style="{ width: `${Math.max(stage.percent, 5)}%` }"
            >
              <span
                v-if="stage.percent > 15"
                class="text-[10px] font-bold text-white"
              >
                {{ stage.count }}
              </span>
            </div>
          </div>
        </div>
      </div>
    </MetricCard>
  </div>
</template>
