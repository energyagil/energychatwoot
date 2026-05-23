<script setup>
import { computed, onMounted, ref, watch } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { useI18n } from 'vue-i18n';
import { usePipelinesStore } from 'dashboard/stores/pipelines';
import { useAlert } from 'dashboard/composables';
import camelcaseKeys from 'camelcase-keys';

import Button from 'dashboard/components-next/button/Button.vue';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';
import Dialog from 'dashboard/components-next/dialog/Dialog.vue';
import PipelineBoard from 'dashboard/components-next/Pipelines/PipelineBoard.vue';
import PipelineFormDialog from 'dashboard/components-next/Pipelines/PipelineFormDialog.vue';
import OpportunityFormDialog from 'dashboard/components-next/Pipelines/OpportunityFormDialog.vue';
import OpportunityDetailPanel from 'dashboard/components-next/Pipelines/OpportunityDetailPanel.vue';

const { t } = useI18n();
const route = useRoute();
const router = useRouter();
const store = usePipelinesStore();

const editDialogRef = ref(null);
const oppDialogRef = ref(null);
const detailPanelRef = ref(null);
const deleteDialogRef = ref(null);
const editingOpp = ref(null);
const isDeletingPipeline = ref(false);

const pipeline = ref(null);
const stages = ref([]);
const isLoading = ref(true);
const opportunitiesByStage = ref({});

const pipelineId = computed(() => route.params.pipelineId);

watch(
  () => ({
    cp: store.currentPipeline,
    st: store.stages,
    opp: store.opportunities,
    loading: store.uiFlags.fetchingBoard,
  }),
  ({ cp, st, opp, loading }) => {
    isLoading.value = loading;
    pipeline.value = cp ? camelcaseKeys(cp, { deep: true }) : null;
    stages.value = camelcaseKeys(st || [], { deep: true });
    const map = {};
    (stages.value || []).forEach(s => {
      map[s.id] = camelcaseKeys(opp[s.id] || [], { deep: true });
    });
    opportunitiesByStage.value = map;
  },
  { deep: true, immediate: true }
);

const goBack = () => {
  router.push({ name: 'pipelines_dashboard_index' });
};

const onAddOpportunity = stageId => {
  editingOpp.value = null;
  oppDialogRef.value?.open(stageId);
};

const onClickOpportunity = opp => {
  detailPanelRef.value?.open(opp);
};

const onEditFromDetail = opp => {
  editingOpp.value = opp;
  oppDialogRef.value?.open();
};

const onMoveOpportunity = ({ opportunityId, stageId, position }) => {
  store.moveOpportunity(pipelineId.value, opportunityId, {
    pipeline_stage_id: stageId,
    position: position || 0,
  });
};

const onOpportunitySuccess = () => {
  store.fetchBoard(pipelineId.value);
};

const onPipelineUpdated = () => {
  store.fetchBoard(pipelineId.value);
};

const confirmDeletePipeline = () => {
  deleteDialogRef.value?.open();
};

const handleDeletePipeline = async () => {
  isDeletingPipeline.value = true;
  try {
    await store.deletePipeline(pipelineId.value);
    useAlert(t('PIPELINES.BOARD.DELETED_SUCCESS'));
    goBack();
  } catch {
    useAlert(t('PIPELINES.BOARD.DELETE_ERROR'));
  } finally {
    isDeletingPipeline.value = false;
  }
};

onMounted(() => {
  store.fetchBoard(pipelineId.value);
});
</script>

<template>
  <div class="flex flex-col flex-1 h-full overflow-hidden bg-n-surface-1">
    <div v-if="isLoading" class="flex items-center justify-center flex-1">
      <Spinner />
    </div>
    <div v-else-if="pipeline" class="flex flex-col flex-1 overflow-hidden">
      <div
        class="flex items-center justify-between px-4 py-3 border-b border-n-strong bg-n-surface-1"
      >
        <div class="flex items-center gap-3">
          <Button
            icon="i-lucide-arrow-left"
            variant="ghost"
            color="slate"
            size="sm"
            @click="goBack"
          />
          <div>
            <h1 class="text-lg font-semibold text-n-slate-12">
              {{ pipeline.name }}
            </h1>
            <p v-if="pipeline.description" class="text-xs text-n-slate-11">
              {{ pipeline.description }}
            </p>
          </div>
        </div>
        <div class="flex items-center gap-2">
          <Button
            label="Dashboard"
            icon="i-lucide-bar-chart-3"
            variant="faded"
            color="blue"
            size="sm"
            @click="router.push({ name: 'pipelines_dashboard_enterprise' })"
          />
          <Button
            :label="$t('PIPELINES.BOARD.EDIT_PIPELINE')"
            icon="i-lucide-settings"
            variant="faded"
            color="slate"
            size="sm"
            @click="editDialogRef?.open()"
          />
          <Button
            icon="i-lucide-trash-2"
            variant="faded"
            color="ruby"
            size="sm"
            @click="confirmDeletePipeline"
          />
        </div>
      </div>
      <PipelineBoard
        :stages="stages"
        :opportunities-by-stage="opportunitiesByStage"
        @add-opportunity="onAddOpportunity"
        @click-opportunity="onClickOpportunity"
        @move-opportunity="onMoveOpportunity"
      />
    </div>
    <div v-else class="flex items-center justify-center flex-1">
      <p class="text-n-slate-11">
        {{ $t('PIPELINES.PIPELINE_NOT_FOUND') }}
      </p>
    </div>

    <PipelineFormDialog
      ref="editDialogRef"
      :pipeline="pipeline"
      @success="onPipelineUpdated"
    />
    <OpportunityFormDialog
      ref="oppDialogRef"
      :pipeline-id="pipelineId"
      :stages="stages"
      :opportunity="editingOpp"
      @success="onOpportunitySuccess"
    />
    <OpportunityDetailPanel
      ref="detailPanelRef"
      :pipeline-id="pipelineId"
      :stages="stages"
      @edit="onEditFromDetail"
      @deleted="onOpportunitySuccess"
    />
    <Dialog
      ref="deleteDialogRef"
      type="alert"
      :title="$t('PIPELINES.BOARD.DELETE_TITLE')"
      :description="$t('PIPELINES.BOARD.DELETE_DESCRIPTION')"
      :confirm-button-label="$t('PIPELINES.BOARD.DELETE_CONFIRM')"
      :is-loading="isDeletingPipeline"
      @confirm="handleDeletePipeline"
    />
  </div>
</template>
