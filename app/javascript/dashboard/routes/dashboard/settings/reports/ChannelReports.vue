<script setup>
import { ref, computed, onMounted, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import PipelineAPI from 'dashboard/api/pipelines';

import Button from 'dashboard/components-next/button/Button.vue';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';

const { t } = useI18n();

const data = ref(null);
const isLoading = ref(true);

// ── Period filter (reuse same pattern as PipelineDashboard) ──
const PERIOD_PRESETS = computed(() => [
  { key: 'all', label: t('CHANNEL_REPORTS.PERIOD.ALL_TIME') },
  { key: '7d', label: t('CHANNEL_REPORTS.PERIOD.LAST_7_DAYS') },
  { key: '30d', label: t('CHANNEL_REPORTS.PERIOD.LAST_30_DAYS') },
  { key: 'this_month', label: t('CHANNEL_REPORTS.PERIOD.THIS_MONTH') },
  { key: 'last_month', label: t('CHANNEL_REPORTS.PERIOD.LAST_MONTH') },
  { key: 'this_quarter', label: t('CHANNEL_REPORTS.PERIOD.THIS_QUARTER') },
  { key: 'this_year', label: t('CHANNEL_REPORTS.PERIOD.THIS_YEAR') },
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
    end = toISODate(new Date(today.getFullYear(), today.getMonth(), 0));
  } else if (key === 'this_quarter') {
    start = new Date(
      today.getFullYear(),
      Math.floor(today.getMonth() / 3) * 3,
      1
    );
  } else if (key === 'this_year') {
    start = new Date(today.getFullYear(), 0, 1);
  }
  return { startDate: start ? toISODate(start) : undefined, endDate: end };
});

const periodLabel = computed(() => {
  const preset = PERIOD_PRESETS.value.find(p => p.key === selectedPeriod.value);
  if (selectedPeriod.value === 'custom') {
    return `${customStartDate.value || '...'} → ${customEndDate.value || '...'}`;
  }
  return preset?.label || t('CHANNEL_REPORTS.PERIOD.ALL_TIME');
});

const selectPeriod = key => {
  selectedPeriod.value = key;
  if (key !== 'custom') showPeriodMenu.value = false;
};

// ── Fetch ──
const fetchReport = async () => {
  isLoading.value = true;
  try {
    const { data: result } = await PipelineAPI.getChannelReport(
      dateRange.value
    );
    data.value = result;
  } catch {
    data.value = null;
  } finally {
    isLoading.value = false;
  }
};

watch(dateRange, () => fetchReport(), { deep: true });
onMounted(fetchReport);

// ── Helpers ──
const CHANNEL_META = {
  'Channel::Whatsapp': {
    emoji: '📱',
    label: 'WhatsApp',
    color: 'bg-green-500',
  },
  'Channel::Email': { emoji: '✉️', label: 'Email', color: 'bg-blue-500' },
  'Channel::WebWidget': { emoji: '🌐', label: 'Web', color: 'bg-purple-500' },
  'Channel::Api': { emoji: '🔌', label: 'API', color: 'bg-gray-500' },
  'Channel::TwilioSms': { emoji: '💬', label: 'SMS', color: 'bg-amber-500' },
  'Channel::Telegram': { emoji: '✈️', label: 'Telegram', color: 'bg-sky-500' },
  'Channel::FacebookPage': {
    emoji: '📘',
    label: 'Facebook',
    color: 'bg-indigo-500',
  },
};

const channelLabel = type =>
  CHANNEL_META[type]?.label || type.replace('Channel::', '');
const channelEmoji = type => CHANNEL_META[type]?.emoji || '📨';
const channelColor = type => CHANNEL_META[type]?.color || 'bg-slate-500';

// ── Computed data ──
const channels = computed(() => data.value?.channels || []);
const totalConversations = computed(() =>
  channels.value.reduce((s, c) => s + c.conversations_count, 0)
);
const totalIncoming = computed(() =>
  channels.value.reduce((s, c) => s + c.incoming_messages, 0)
);
const totalOutgoing = computed(() =>
  channels.value.reduce((s, c) => s + c.outgoing_messages, 0)
);
const totalMessages = computed(() => totalIncoming.value + totalOutgoing.value);
const totalResolutions = computed(() =>
  channels.value.reduce((s, c) => s + c.resolutions_count, 0)
);

// Matrix
const matrix = computed(() => data.value?.channel_stage_matrix || {});
const matrixChannels = computed(() => Object.keys(matrix.value));
const matrixStages = computed(() => {
  const stages = new Set();
  Object.values(matrix.value).forEach(m =>
    Object.keys(m).forEach(s => stages.add(s))
  );
  return [...stages];
});

// Agent breakdown
const agentBreakdown = computed(
  () => data.value?.agent_channel_breakdown || []
);

// Timeseries
const timeseries = computed(() => data.value?.channel_timeseries || {});
const tsChannels = computed(() => Object.keys(timeseries.value));
const tsWeeks = computed(() => {
  const allTs = new Set();
  Object.values(timeseries.value).forEach(arr =>
    arr.forEach(p => allTs.add(p.timestamp))
  );
  return [...allTs].sort((a, b) => a - b);
});
const tsMaxWeekly = computed(() => {
  let max = 1;
  tsWeeks.value.forEach(ts => {
    let total = 0;
    tsChannels.value.forEach(ch => {
      const entry = timeseries.value[ch]?.find(e => e.timestamp === ts);
      total += entry?.count || 0;
    });
    if (total > max) max = total;
  });
  return max;
});
const formatWeek = ts => {
  const d = new Date(ts * 1000);
  return d.toLocaleDateString('es-MX', { day: 'numeric', month: 'short' });
};
</script>

<template>
  <div class="flex flex-col flex-1 h-full overflow-auto bg-n-surface-1">
    <!-- Header -->
    <div
      class="flex items-center justify-between px-4 py-3 border-b border-n-strong bg-n-surface-1 sticky top-0 z-10"
    >
      <div class="flex items-center gap-3">
        <span class="i-lucide-radio-tower size-5 text-n-slate-11" />
        <div>
          <h1 class="text-lg font-semibold text-n-slate-12">
            {{ $t('CHANNEL_REPORTS.TITLE') }}
          </h1>
          <p class="text-xs text-n-slate-11">
            {{ $t('CHANNEL_REPORTS.SUBTITLE') }}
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
        <div
          v-if="showPeriodMenu"
          class="absolute right-0 top-full mt-1 w-64 rounded-xl border border-n-strong bg-n-surface-2 shadow-lg z-50 overflow-hidden"
        >
          <div class="p-1.5">
            <button
              v-for="preset in PERIOD_PRESETS"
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
              {{ $t('CHANNEL_REPORTS.PERIOD.CUSTOM_RANGE') }}
            </p>
            <div class="flex flex-col gap-2">
              <div class="flex flex-col gap-1">
                <label class="text-[10px] text-n-slate-10">{{
                  $t('CHANNEL_REPORTS.PERIOD.FROM')
                }}</label>
                <input
                  v-model="customStartDate"
                  type="date"
                  class="w-full px-2.5 py-1.5 text-xs rounded-lg border border-n-strong bg-n-alpha-1 text-n-slate-12 focus:outline-none focus:ring-1 focus:ring-blue-500"
                  @focus="selectedPeriod = 'custom'"
                />
              </div>
              <div class="flex flex-col gap-1">
                <label class="text-[10px] text-n-slate-10">{{
                  $t('CHANNEL_REPORTS.PERIOD.TO')
                }}</label>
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
              :label="$t('CHANNEL_REPORTS.PERIOD.APPLY')"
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

    <!-- Loading -->
    <div v-if="isLoading" class="flex items-center justify-center flex-1">
      <Spinner />
    </div>

    <!-- Content -->
    <div v-else-if="data" class="flex-1 px-6 py-6 overflow-y-auto">
      <div class="w-full mx-auto max-w-6xl flex flex-col gap-6">
        <!-- ROW 1: KPI Cards -->
        <div class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-5 gap-4">
          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('CHANNEL_REPORTS.KPI.TOTAL_CONVERSATIONS') }}
            </p>
            <p class="text-2xl font-bold text-n-slate-12">
              {{ totalConversations }}
            </p>
          </div>
          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('CHANNEL_REPORTS.KPI.INCOMING_MESSAGES') }}
            </p>
            <p class="text-2xl font-bold text-blue-600 dark:text-blue-400">
              {{ totalIncoming }}
            </p>
          </div>
          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('CHANNEL_REPORTS.KPI.OUTGOING_MESSAGES') }}
            </p>
            <p class="text-2xl font-bold text-teal-600 dark:text-teal-400">
              {{ totalOutgoing }}
            </p>
          </div>
          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('CHANNEL_REPORTS.KPI.TOTAL_MESSAGES') }}
            </p>
            <p class="text-2xl font-bold text-n-slate-12">
              {{ totalMessages }}
            </p>
          </div>
          <div
            class="p-4 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
          >
            <p class="text-xs text-n-slate-10 mb-1">
              {{ $t('CHANNEL_REPORTS.KPI.RESOLVED') }}
            </p>
            <p class="text-2xl font-bold text-green-600 dark:text-green-400">
              {{ totalResolutions }}
            </p>
          </div>
        </div>

        <!-- ROW 2: Channel Breakdown -->
        <div
          class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
        >
          <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
            {{ $t('CHANNEL_REPORTS.BREAKDOWN.TITLE') }}
          </h3>
          <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
            <!-- Table -->
            <div class="md:col-span-2 overflow-x-auto">
              <table class="w-full text-sm">
                <thead>
                  <tr class="border-b border-n-strong">
                    <th class="px-3 py-2 text-left font-medium text-n-slate-11">
                      {{ $t('CHANNEL_REPORTS.BREAKDOWN.TABLE.CHANNEL') }}
                    </th>
                    <th
                      class="px-3 py-2 text-right font-medium text-n-slate-11"
                    >
                      {{ $t('CHANNEL_REPORTS.BREAKDOWN.TABLE.CONVERSATIONS') }}
                    </th>
                    <th
                      class="px-3 py-2 text-right font-medium text-n-slate-11"
                    >
                      {{ $t('CHANNEL_REPORTS.BREAKDOWN.TABLE.INCOMING') }}
                    </th>
                    <th
                      class="px-3 py-2 text-right font-medium text-n-slate-11"
                    >
                      {{ $t('CHANNEL_REPORTS.BREAKDOWN.TABLE.OUTGOING') }}
                    </th>
                    <th
                      class="px-3 py-2 text-right font-medium text-n-slate-11"
                    >
                      {{ $t('CHANNEL_REPORTS.BREAKDOWN.TABLE.RESOLVED') }}
                    </th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="ch in channels"
                    :key="ch.channel_type"
                    class="border-b border-n-strong last:border-b-0"
                  >
                    <td class="px-3 py-2.5">
                      <div class="flex items-center gap-2">
                        <span
                          class="size-2.5 rounded-full flex-shrink-0"
                          :class="channelColor(ch.channel_type)"
                        />
                        <span class="text-sm font-medium text-n-slate-12">
                          {{ channelEmoji(ch.channel_type) }}
                          {{ channelLabel(ch.channel_type) }}
                        </span>
                      </div>
                    </td>
                    <td
                      class="px-3 py-2.5 text-right font-semibold text-n-slate-12"
                    >
                      {{ ch.conversations_count }}
                    </td>
                    <td class="px-3 py-2.5 text-right text-n-slate-11">
                      {{ ch.incoming_messages }}
                    </td>
                    <td class="px-3 py-2.5 text-right text-n-slate-11">
                      {{ ch.outgoing_messages }}
                    </td>
                    <td class="px-3 py-2.5 text-right text-n-slate-11">
                      {{ ch.resolutions_count }}
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>

            <!-- Visual proportions -->
            <div class="flex flex-col gap-3 justify-center">
              <div
                v-for="ch in channels"
                :key="ch.channel_type + '-bar'"
                class="flex items-center gap-2"
              >
                <span
                  class="text-xs w-20 text-right text-n-slate-11 flex-shrink-0"
                >
                  {{ channelLabel(ch.channel_type) }}
                </span>
                <div
                  class="flex-1 h-6 bg-slate-100 dark:bg-slate-800 rounded-md overflow-hidden relative"
                >
                  <div
                    class="h-full rounded-md transition-all duration-500"
                    :class="channelColor(ch.channel_type)"
                    :style="{
                      width: `${totalConversations ? Math.max((ch.conversations_count / totalConversations) * 100, 4) : 0}%`,
                    }"
                  />
                  <span
                    class="absolute inset-0 flex items-center px-2 text-[11px] font-semibold"
                    :class="
                      ch.conversations_count / totalConversations > 0.4
                        ? 'text-white'
                        : 'text-n-slate-12'
                    "
                  >
                    <!-- eslint-disable-next-line vue/no-bare-strings-in-template -->
                    {{
                      totalConversations
                        ? Math.round(
                            (ch.conversations_count / totalConversations) * 100
                          )
                        : 0
                    }}%
                  </span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- ROW 3: Channel × Pipeline Stage Matrix -->
        <div
          v-if="matrixChannels.length > 0"
          class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
        >
          <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
            {{ $t('CHANNEL_REPORTS.MATRIX.TITLE') }}
          </h3>
          <p class="text-xs text-n-slate-10 mb-3">
            {{ $t('CHANNEL_REPORTS.MATRIX.DESCRIPTION') }}
          </p>
          <div class="overflow-x-auto">
            <table class="w-full text-sm">
              <thead>
                <tr class="border-b border-n-strong">
                  <th class="px-3 py-2 text-left font-medium text-n-slate-11">
                    {{ $t('CHANNEL_REPORTS.BREAKDOWN.TABLE.CHANNEL') }}
                  </th>
                  <th
                    v-for="stage in matrixStages"
                    :key="stage"
                    class="px-3 py-2 text-center font-medium text-n-slate-11"
                  >
                    {{ stage }}
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr
                  v-for="ch in matrixChannels"
                  :key="ch"
                  class="border-b border-n-strong last:border-b-0"
                >
                  <td class="px-3 py-2.5">
                    <span class="text-sm font-medium text-n-slate-12">
                      {{ channelEmoji(ch) }} {{ channelLabel(ch) }}
                    </span>
                  </td>
                  <td
                    v-for="stage in matrixStages"
                    :key="stage"
                    class="px-3 py-2.5 text-center"
                  >
                    <span
                      v-if="matrix[ch]?.[stage]"
                      class="inline-flex items-center justify-center size-7 rounded-lg text-xs font-bold bg-blue-50 dark:bg-blue-950 text-blue-600 dark:text-blue-400"
                    >
                      {{ matrix[ch][stage] }}
                    </span>
                    <!-- eslint-disable-next-line vue/no-bare-strings-in-template -->
                    <span v-else class="text-xs text-n-slate-10">—</span>
                  </td>
                </tr>
                <!-- Totals row -->
                <tr
                  class="border-t-2 border-n-strong bg-n-alpha-2 dark:bg-n-alpha-3"
                >
                  <td class="px-3 py-2.5 font-semibold text-n-slate-12 text-sm">
                    {{ $t('CHANNEL_REPORTS.MATRIX.TOTAL') }}
                  </td>
                  <td
                    v-for="stage in matrixStages"
                    :key="'total-' + stage"
                    class="px-3 py-2.5 text-center"
                  >
                    <span class="text-sm font-bold text-n-slate-12">
                      {{
                        matrixChannels.reduce(
                          (sum, ch) => sum + (matrix[ch]?.[stage] || 0),
                          0
                        )
                      }}
                    </span>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <!-- Empty matrix placeholder -->
        <div
          v-else
          class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
        >
          <h3 class="text-sm font-semibold text-n-slate-12 mb-2">
            {{ $t('CHANNEL_REPORTS.MATRIX.TITLE') }}
          </h3>
          <p class="text-sm text-n-slate-10">
            {{ $t('CHANNEL_REPORTS.MATRIX.EMPTY') }}
          </p>
        </div>

        <!-- ROW 4: Agent × Channel Breakdown -->
        <div
          v-if="agentBreakdown.length > 0"
          class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
        >
          <h3 class="text-sm font-semibold text-n-slate-12 mb-4">
            {{ $t('CHANNEL_REPORTS.AGENT_BREAKDOWN.TITLE') }}
          </h3>
          <div class="overflow-x-auto">
            <table class="w-full text-sm">
              <thead>
                <tr class="border-b border-n-strong">
                  <th class="px-3 py-2 text-left font-medium text-n-slate-11">
                    {{ $t('CHANNEL_REPORTS.AGENT_BREAKDOWN.TABLE.AGENT') }}
                  </th>
                  <th class="px-3 py-2 text-left font-medium text-n-slate-11">
                    {{ $t('CHANNEL_REPORTS.AGENT_BREAKDOWN.TABLE.CHANNEL') }}
                  </th>
                  <th class="px-3 py-2 text-right font-medium text-n-slate-11">
                    {{
                      $t('CHANNEL_REPORTS.AGENT_BREAKDOWN.TABLE.CONVERSATIONS')
                    }}
                  </th>
                  <th class="px-3 py-2 text-right font-medium text-n-slate-11">
                    {{ $t('CHANNEL_REPORTS.AGENT_BREAKDOWN.TABLE.MESSAGES') }}
                  </th>
                  <th class="px-3 py-2 text-right font-medium text-n-slate-11">
                    {{ $t('CHANNEL_REPORTS.AGENT_BREAKDOWN.TABLE.RESOLVED') }}
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr
                  v-for="(row, idx) in agentBreakdown"
                  :key="`${row.agent_id}-${row.channel_type}`"
                  class="border-b border-n-strong last:border-b-0"
                  :class="
                    idx > 0 && agentBreakdown[idx - 1].agent_id !== row.agent_id
                      ? 'border-t-2'
                      : ''
                  "
                >
                  <td class="px-3 py-2.5">
                    <span
                      v-if="
                        idx === 0 ||
                        agentBreakdown[idx - 1].agent_id !== row.agent_id
                      "
                      class="text-sm font-medium text-n-slate-12"
                    >
                      {{ row.agent_name }}
                    </span>
                  </td>
                  <td class="px-3 py-2.5">
                    <div class="flex items-center gap-1.5">
                      <span
                        class="size-2 rounded-full flex-shrink-0"
                        :class="channelColor(row.channel_type)"
                      />
                      <span class="text-sm text-n-slate-11">
                        {{ channelEmoji(row.channel_type) }}
                        {{ channelLabel(row.channel_type) }}
                      </span>
                    </div>
                  </td>
                  <td
                    class="px-3 py-2.5 text-right font-semibold text-n-slate-12"
                  >
                    {{ row.conversations_count }}
                  </td>
                  <td class="px-3 py-2.5 text-right text-n-slate-11">
                    {{ row.messages_count }}
                  </td>
                  <td class="px-3 py-2.5 text-right text-n-slate-11">
                    {{ row.resolutions_count }}
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <!-- ROW 5: Timeseries (stacked bar chart) -->
        <div
          v-if="tsWeeks.length > 0"
          class="p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
        >
          <h3 class="text-sm font-semibold text-n-slate-12 mb-2">
            {{ $t('CHANNEL_REPORTS.TIMESERIES.TITLE') }}
          </h3>
          <!-- Legend -->
          <div class="flex items-center gap-4 mb-4">
            <div
              v-for="ch in tsChannels"
              :key="'legend-' + ch"
              class="flex items-center gap-1.5 text-xs text-n-slate-11"
            >
              <span class="size-2.5 rounded-full" :class="channelColor(ch)" />
              {{ channelLabel(ch) }}
            </div>
          </div>

          <!-- Stacked bars -->
          <div class="flex items-end gap-1.5 min-h-[180px]">
            <div
              v-for="ts in tsWeeks"
              :key="ts"
              class="flex-1 flex flex-col items-stretch justify-end min-h-[180px]"
            >
              <!-- Stacked segments -->
              <div class="flex flex-col-reverse flex-1 justify-start">
                <template v-for="ch in tsChannels" :key="ch + '-' + ts">
                  <div
                    v-if="
                      (timeseries[ch]?.find(e => e.timestamp === ts)?.count ||
                        0) > 0
                    "
                    class="rounded-sm transition-all duration-300"
                    :class="channelColor(ch)"
                    :style="{
                      height: `${((timeseries[ch]?.find(e => e.timestamp === ts)?.count || 0) / tsMaxWeekly) * 160}px`,
                    }"
                    :title="`${channelLabel(ch)}: ${timeseries[ch]?.find(e => e.timestamp === ts)?.count || 0}`"
                  />
                </template>
              </div>
              <!-- Label -->
              <p
                class="text-[10px] text-n-slate-10 text-center mt-1.5 truncate"
              >
                {{ formatWeek(ts) }}
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Error -->
    <div v-else class="flex items-center justify-center flex-1">
      <p class="text-n-slate-11">{{ $t('CHANNEL_REPORTS.ERROR_LOADING') }}</p>
    </div>
  </div>
</template>
