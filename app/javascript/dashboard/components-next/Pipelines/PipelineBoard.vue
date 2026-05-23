<script setup>
import PipelineColumn from './PipelineColumn.vue';

defineProps({
  stages: { type: Array, default: () => [] },
  opportunitiesByStage: { type: Object, default: () => ({}) },
});

const emit = defineEmits([
  'addOpportunity',
  'clickOpportunity',
  'moveOpportunity',
]);
</script>

<template>
  <div class="flex-1 overflow-x-auto overflow-y-hidden">
    <div class="flex gap-4 p-4 h-full min-w-max">
      <PipelineColumn
        v-for="stage in stages"
        :key="stage.id"
        :stage="stage"
        :opportunities="opportunitiesByStage[stage.id] || []"
        @add-opportunity="emit('addOpportunity', $event)"
        @click-opportunity="emit('clickOpportunity', $event)"
        @move-opportunity="emit('moveOpportunity', $event)"
      />

      <!-- Empty state -->
      <div
        v-if="stages.length === 0"
        class="flex items-center justify-center w-full text-n-slate-11 text-sm"
      >
        {{ $t('PIPELINES.NO_STAGES') }}
      </div>
    </div>
  </div>
</template>
