<script setup>
import { computed } from 'vue';

const props = defineProps({
  status: {
    type: String,
    default: 'PENDING',
  },
});

const statusConfig = computed(() => {
  const s = (props.status || '').toUpperCase();
  const configs = {
    APPROVED: {
      label: 'Approved',
      bgClass: 'bg-n-50 dark:bg-n-800',
      textClass: 'text-n-600 dark:text-n-200',
      dotClass: 'bg-green-500',
    },
    PENDING: {
      label: 'Pending',
      bgClass: 'bg-n-50 dark:bg-n-800',
      textClass: 'text-n-600 dark:text-n-200',
      dotClass: 'bg-yellow-500',
    },
    REJECTED: {
      label: 'Rejected',
      bgClass: 'bg-n-50 dark:bg-n-800',
      textClass: 'text-n-600 dark:text-n-200',
      dotClass: 'bg-red-500',
    },
  };
  return configs[s] || configs.PENDING;
});
</script>

<template>
  <span
    class="inline-flex items-center gap-1.5 rounded-full px-2.5 py-0.5 text-xs font-medium"
    :class="[statusConfig.bgClass, statusConfig.textClass]"
  >
    <span class="h-1.5 w-1.5 rounded-full" :class="statusConfig.dotClass" />
    {{ statusConfig.label }}
  </span>
</template>
