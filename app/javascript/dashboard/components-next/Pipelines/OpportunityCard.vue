<script setup>
import { computed } from 'vue';
import Avatar from 'dashboard/components-next/avatar/Avatar.vue';
import {
  getStatusOption,
  getPriorityOption,
  ACTIVITY_TYPES,
} from './pipelineConstants';

const props = defineProps({
  opportunity: { type: Object, required: true },
});

defineEmits(['click']);

const formatMXN = val =>
  Number(val || 0).toLocaleString('es-MX', {
    style: 'currency',
    currency: 'MXN',
    minimumFractionDigits: 0,
  });

const displayValue = computed(() => formatMXN(props.opportunity.value));

const statusOption = computed(() => getStatusOption(props.opportunity.status));
const priorityOption = computed(() =>
  getPriorityOption(props.opportunity.priority)
);

const STATUS_COLOR_CLASSES = {
  teal: 'bg-teal-500',
  blue: 'bg-blue-500',
  amber: 'bg-amber-500',
  iris: 'bg-yellow-400',
  ruby: 'bg-red-500',
  slate: 'bg-gray-500',
};

const PRIORITY_ICON_CLASSES = {
  ruby: 'text-red-500',
  amber: 'text-amber-500',
  slate: 'text-n-slate-10',
};

const isOverdue = computed(() => {
  if (!props.opportunity.nextActionDate) return false;
  return (
    new Date(props.opportunity.nextActionDate) <
    new Date(new Date().toDateString())
  );
});

const activityCounts = computed(() => props.opportunity.activityCounts || {});
const hasActivities = computed(() =>
  Object.values(activityCounts.value).some(c => c > 0)
);
const activeTypes = computed(() =>
  ACTIVITY_TYPES.filter(at => (activityCounts.value[at.value] || 0) > 0)
);
</script>

<template>
  <div
    class="p-3 rounded-lg border border-n-strong bg-n-surface-1 hover:shadow-md cursor-grab active:cursor-grabbing transition-shadow group"
    @click.stop="$emit('click', opportunity)"
  >
    <p class="text-sm font-medium text-n-slate-12 mb-1 line-clamp-2">
      {{ opportunity.name }}
    </p>

    <!-- Status + Priority row -->
    <div class="flex items-center gap-1.5 mb-1.5">
      <span
        class="size-2 rounded-full flex-shrink-0"
        :class="STATUS_COLOR_CLASSES[statusOption.color] || 'bg-blue-500'"
      />
      <span class="text-[11px] text-n-slate-11 truncate">
        {{ statusOption.label }}
      </span>
      <span
        v-if="priorityOption.value === 'alta'"
        class="size-3 ml-auto flex-shrink-0"
        :class="[
          priorityOption.icon,
          PRIORITY_ICON_CLASSES[priorityOption.color],
        ]"
      />
    </div>

    <!-- Next action indicator -->
    <div v-if="opportunity.nextAction" class="flex items-center gap-1 mb-1.5">
      <span
        class="i-lucide-calendar-clock size-3 flex-shrink-0"
        :class="isOverdue ? 'text-red-500' : 'text-n-slate-10'"
      />
      <span
        class="text-[11px] truncate"
        :class="isOverdue ? 'text-red-500 font-medium' : 'text-n-slate-10'"
      >
        {{ opportunity.nextAction }}
      </span>
    </div>

    <p
      v-if="opportunity.value > 0"
      class="text-sm font-semibold text-green-600 dark:text-green-400 mb-2"
    >
      {{ displayValue }}
    </p>

    <div class="flex items-center gap-2 flex-wrap">
      <!-- Contact -->
      <div
        v-if="opportunity.contact"
        class="flex items-center gap-1.5 text-xs text-n-slate-11"
      >
        <Avatar
          :name="opportunity.contact.name"
          :src="opportunity.contact.thumbnail"
          :size="18"
          rounded-full
        />
        <span class="truncate max-w-[100px]">
          {{ opportunity.contact.name }}
        </span>
      </div>

      <!-- Company -->
      <span
        v-if="opportunity.company"
        class="text-xs text-n-slate-10 truncate max-w-[100px]"
      >
        {{ opportunity.company.name }}
      </span>
    </div>

    <!-- Activity counts -->
    <div
      v-if="hasActivities"
      class="flex items-center gap-2.5 mt-1.5 flex-wrap"
    >
      <span
        v-for="at in activeTypes"
        :key="at.value"
        class="flex items-center gap-0.5 text-[10px] text-n-slate-10"
      >
        <span class="size-2.5" :class="[at.icon]" />
        {{ activityCounts[at.value] }}
      </span>
    </div>

    <!-- Footer: assignee + notes -->
    <div class="flex items-center justify-between mt-2">
      <div
        v-if="opportunity.assignee"
        class="flex items-center gap-1 text-xs text-n-slate-10"
      >
        <Avatar
          :name="opportunity.assignee.name"
          :src="opportunity.assignee.thumbnail"
          :size="16"
          rounded-full
        />
        <span class="truncate max-w-[80px]">
          {{ opportunity.assignee.name }}
        </span>
      </div>
      <span
        v-if="opportunity.notesCount > 0"
        class="flex items-center gap-0.5 text-xs text-n-slate-10"
      >
        <span class="i-lucide-message-square size-3" />
        {{ opportunity.notesCount }}
      </span>
    </div>
  </div>
</template>
