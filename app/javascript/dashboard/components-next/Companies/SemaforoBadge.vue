<script setup>
import { computed } from 'vue';
import { getSemaforoOption } from './commercialConstants';

const props = defineProps({
  value: {
    type: String,
    default: null,
  },
  showLabel: {
    type: Boolean,
    default: true,
  },
});

const option = computed(() => getSemaforoOption(props.value));
</script>

<template>
  <span
    v-if="option"
    class="inline-flex items-center gap-1.5 px-2 py-0.5 rounded-full text-xs font-medium"
    :class="[option.bgClass, option.textClass]"
    :title="option.description"
  >
    <span class="rounded-full size-2" :class="option.dotClass" />
    <span v-if="showLabel">{{ option.label }}</span>
  </span>
</template>
