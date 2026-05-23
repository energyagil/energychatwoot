<script setup>
import { computed } from 'vue';
import draggable from 'vuedraggable';
import OpportunityCard from './OpportunityCard.vue';
import Button from 'dashboard/components-next/button/Button.vue';

const props = defineProps({
  stage: { type: Object, required: true },
  opportunities: { type: Array, default: () => [] },
});

const emit = defineEmits([
  'addOpportunity',
  'clickOpportunity',
  'moveOpportunity',
  'update:opportunities',
]);

const formatMXN = val =>
  Number(val || 0).toLocaleString('es-MX', {
    style: 'currency',
    currency: 'MXN',
    minimumFractionDigits: 0,
  });

const totalValue = computed(() => {
  const sum = props.opportunities.reduce(
    (acc, o) => acc + Number(o.value || 0),
    0
  );
  return formatMXN(sum);
});

const onDragChange = evt => {
  // 'added' fires on the DESTINATION column when an item is dropped into it
  if (evt.added) {
    const opp = evt.added.element;
    emit('moveOpportunity', {
      opportunityId: opp.id,
      stageId: props.stage.id,
      position: evt.added.newIndex,
    });
  }
  // 'moved' fires when reordering within the SAME column
  if (evt.moved) {
    const opp = evt.moved.element;
    emit('moveOpportunity', {
      opportunityId: opp.id,
      stageId: props.stage.id,
      position: evt.moved.newIndex,
    });
  }
};
</script>

<template>
  <div
    class="flex flex-col w-72 flex-shrink-0 rounded-xl border border-n-strong bg-n-alpha-1 dark:bg-n-alpha-2"
  >
    <!-- Column Header -->
    <div class="px-3 py-3 border-b border-n-strong">
      <div class="flex items-center justify-between mb-1">
        <h3 class="text-sm font-semibold text-n-slate-12 truncate">
          {{ stage.name }}
        </h3>
        <span
          class="flex items-center justify-center min-w-[20px] h-5 px-1.5 rounded-full bg-n-alpha-3 text-xs font-medium text-n-slate-11"
        >
          {{ opportunities.length }}
        </span>
      </div>
      <p class="text-xs font-medium text-green-600 dark:text-green-400">
        {{ totalValue }}
      </p>
    </div>

    <!-- Draggable list -->
    <div class="flex-1 overflow-y-auto p-2 min-h-[100px]">
      <draggable
        :model-value="opportunities"
        group="opportunities"
        item-key="id"
        :animation="200"
        ghost-class="opacity-30"
        drag-class="shadow-lg"
        class="flex flex-col gap-2 min-h-[80px]"
        @change="onDragChange"
        @update:model-value="$emit('update:opportunities', $event)"
      >
        <template #item="{ element }">
          <div :data-opp-id="element.id">
            <OpportunityCard
              :opportunity="element"
              @click="emit('clickOpportunity', element)"
            />
          </div>
        </template>
      </draggable>
    </div>

    <!-- Add button -->
    <div class="px-2 pb-2">
      <Button
        :label="$t('PIPELINES.OPPORTUNITY.ADD_BTN')"
        variant="ghost"
        color="slate"
        size="xs"
        class="w-full"
        @click="emit('addOpportunity', stage.id)"
      />
    </div>
  </div>
</template>
