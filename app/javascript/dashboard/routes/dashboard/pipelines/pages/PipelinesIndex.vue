<script setup>
import { computed, onMounted, ref } from 'vue';
import { useRouter } from 'vue-router';
import { usePipelinesStore } from 'dashboard/stores/pipelines';
import camelcaseKeys from 'camelcase-keys';

import Button from 'dashboard/components-next/button/Button.vue';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';
import Icon from 'dashboard/components-next/icon/Icon.vue';
import PipelineFormDialog from 'dashboard/components-next/Pipelines/PipelineFormDialog.vue';

const router = useRouter();
const store = usePipelinesStore();

const createDialogRef = ref(null);

const pipelines = computed(() =>
  camelcaseKeys(store.records || [], { deep: true })
);
const isLoading = computed(() => store.uiFlags.fetchingList);

const formatMXN = val => {
  return Number(val || 0).toLocaleString('es-MX', {
    style: 'currency',
    currency: 'MXN',
    minimumFractionDigits: 0,
    maximumFractionDigits: 0,
  });
};

const totalOpps = pipeline => {
  return (pipeline.stages || []).reduce(
    (sum, s) => sum + (s.opportunitiesCount || 0),
    0
  );
};

const totalValue = pipeline => {
  return (pipeline.stages || []).reduce(
    (sum, s) => sum + (s.totalValue || 0),
    0
  );
};

const goToBoard = pipelineId => {
  router.push({
    name: 'pipelines_board_view',
    params: { pipelineId },
  });
};

const onPipelineCreated = () => {
  store.fetchPipelines();
};

onMounted(() => {
  store.fetchPipelines();
});
</script>

<template>
  <div class="flex flex-col flex-1 h-full overflow-auto bg-n-surface-1">
    <!-- Header -->
    <header class="sticky top-0 z-10 px-6">
      <div
        class="flex items-center justify-between w-full py-6 mx-auto max-w-5xl"
      >
        <span class="text-heading-1 text-n-slate-12">
          {{ $t('PIPELINES.HEADER') }}
        </span>
        <Button
          :label="$t('PIPELINES.NEW_PIPELINE')"
          icon="i-lucide-plus"
          color="blue"
          size="sm"
          @click="createDialogRef?.open()"
        />
      </div>
    </header>

    <!-- Loading -->
    <div v-if="isLoading" class="flex items-center justify-center flex-1 py-10">
      <Spinner />
    </div>

    <!-- Empty -->
    <div
      v-else-if="pipelines.length === 0"
      class="flex flex-col items-center justify-center flex-1 py-10 gap-3"
    >
      <Icon icon="i-lucide-kanban" size="size-12 text-n-slate-9" />
      <p class="text-n-slate-11 text-base">
        {{ $t('PIPELINES.EMPTY_STATE') }}
      </p>
      <Button
        :label="$t('PIPELINES.CREATE_FIRST')"
        icon="i-lucide-plus"
        color="blue"
        @click="createDialogRef?.open()"
      />
    </div>

    <!-- Pipeline cards -->
    <main v-else class="flex-1 px-6 overflow-y-auto">
      <div class="w-full mx-auto max-w-5xl py-4 flex flex-col gap-4">
        <div
          v-for="pipeline in pipelines"
          :key="pipeline.id"
          class="flex items-center justify-between p-5 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2 hover:bg-n-alpha-2 dark:hover:bg-n-alpha-3 cursor-pointer transition-colors group"
          @click="goToBoard(pipeline.id)"
        >
          <div class="flex flex-col gap-1 min-w-0 flex-1">
            <span class="text-base font-semibold text-n-slate-12">
              {{ pipeline.name }}
            </span>
            <span
              v-if="pipeline.description"
              class="text-sm text-n-slate-11 truncate"
            >
              {{ pipeline.description }}
            </span>
            <div class="flex items-center gap-4 mt-1 text-xs text-n-slate-10">
              <span class="flex items-center gap-1">
                <span class="i-lucide-layers size-3.5" />
                {{ (pipeline.stages || []).length }}
                {{ $t('PIPELINES.INDEX.STAGES_COUNT') }}
              </span>
              <span class="flex items-center gap-1">
                <span class="i-lucide-target size-3.5" />
                {{ totalOpps(pipeline) }}
                {{ $t('PIPELINES.INDEX.OPPORTUNITIES_COUNT') }}
              </span>
              <span
                class="flex items-center gap-1 font-medium text-green-600 dark:text-green-400"
              >
                {{ formatMXN(totalValue(pipeline)) }}
              </span>
            </div>
          </div>
          <Icon
            icon="i-lucide-chevron-right"
            size="size-5 text-n-slate-10 group-hover:text-n-slate-12 transition-colors"
          />
        </div>
      </div>
    </main>

    <PipelineFormDialog ref="createDialogRef" @success="onPipelineCreated" />
  </div>
</template>
