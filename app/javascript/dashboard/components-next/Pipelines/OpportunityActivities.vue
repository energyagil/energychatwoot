<script setup>
import { ref, onMounted } from 'vue';
import { useI18n } from 'vue-i18n';
import { useAlert } from 'dashboard/composables';
import PipelineAPI from 'dashboard/api/pipelines';
import { ACTIVITY_TYPES } from './pipelineConstants';

import Button from 'dashboard/components-next/button/Button.vue';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';

const props = defineProps({
  pipelineId: { type: [Number, String], required: true },
  opportunityId: { type: [Number, String], required: true },
});

const { t } = useI18n();

const activities = ref([]);
const isLoading = ref(true);
const creatingType = ref(null);
const deletingId = ref(null);

const fetchActivities = async () => {
  try {
    const { data } = await PipelineAPI.getActivities(
      props.pipelineId,
      props.opportunityId
    );
    activities.value = data.payload || [];
  } catch {
    activities.value = [];
  } finally {
    isLoading.value = false;
  }
};

const createActivity = async type => {
  creatingType.value = type;
  try {
    await PipelineAPI.createActivity(props.pipelineId, props.opportunityId, {
      activity_type: type,
    });
    useAlert(t('PIPELINES.ACTIVITIES.CREATED_SUCCESS'));
    fetchActivities();
  } catch {
    useAlert(t('PIPELINES.ACTIVITIES.CREATE_ERROR'));
  } finally {
    creatingType.value = null;
  }
};

const deleteActivity = async activityId => {
  deletingId.value = activityId;
  try {
    await PipelineAPI.deleteActivity(
      props.pipelineId,
      props.opportunityId,
      activityId
    );
    activities.value = activities.value.filter(a => a.id !== activityId);
    useAlert(t('PIPELINES.ACTIVITIES.DELETED_SUCCESS'));
  } catch {
    useAlert(t('PIPELINES.ACTIVITIES.DELETE_ERROR'));
  } finally {
    deletingId.value = null;
  }
};

const getActivityType = value =>
  ACTIVITY_TYPES.find(a => a.value === value) || ACTIVITY_TYPES[0];

const formatDate = dateStr => {
  if (!dateStr) return '';
  const d = new Date(dateStr);
  return d.toLocaleDateString('es-MX', {
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
  });
};

const BUTTON_COLORS = {
  blue: 'blue',
  teal: 'teal',
  amber: 'amber',
  iris: 'slate',
};

const ACTIVITY_ICON_COLORS = {
  blue: '#3b82f6',
  teal: '#14b8a6',
  amber: '#f59e0b',
  iris: '#6366f1',
};

onMounted(fetchActivities);
</script>

<template>
  <div class="flex flex-col gap-3">
    <h4 class="text-sm font-semibold text-n-slate-12">
      {{ $t('PIPELINES.ACTIVITIES.TITLE') }}
    </h4>

    <!-- Quick action buttons -->
    <div class="flex items-center gap-2 flex-wrap">
      <Button
        v-for="at in ACTIVITY_TYPES"
        :key="at.value"
        :label="at.label"
        :icon="at.icon"
        variant="faded"
        :color="BUTTON_COLORS[at.color] || 'slate'"
        size="xs"
        :is-loading="creatingType === at.value"
        @click="createActivity(at.value)"
      />
    </div>

    <!-- Loading -->
    <div v-if="isLoading" class="flex items-center justify-center py-4">
      <Spinner />
    </div>

    <!-- Empty state -->
    <p v-else-if="activities.length === 0" class="text-sm text-n-slate-10 py-2">
      {{ $t('PIPELINES.ACTIVITIES.EMPTY_STATE') }}
    </p>

    <!-- Activity timeline -->
    <div v-else class="flex flex-col gap-1 max-h-60 overflow-y-auto">
      <div
        v-for="activity in activities"
        :key="activity.id"
        class="flex items-start gap-2.5 py-1.5 px-2 rounded-lg hover:bg-n-alpha-1 group"
      >
        <span
          class="size-4 flex-shrink-0 mt-0.5"
          :class="[getActivityType(activity.activity_type).icon]"
          :style="{
            color:
              ACTIVITY_ICON_COLORS[
                getActivityType(activity.activity_type).color
              ] || '#6366f1',
          }"
        />
        <div class="flex flex-col gap-0.5 min-w-0 flex-1">
          <div class="flex items-center gap-2">
            <span class="text-xs font-medium text-n-slate-12">
              {{ getActivityType(activity.activity_type).label }}
            </span>
            <span class="text-[10px] text-n-slate-10">
              {{ formatDate(activity.created_at) }}
            </span>
          </div>
          <span class="text-xs text-n-slate-10">
            {{ activity.user?.name || $t('PIPELINES.ACTIVITIES.SYSTEM_USER') }}
          </span>
          <p v-if="activity.note" class="text-xs text-n-slate-11 mt-0.5">
            {{ activity.note }}
          </p>
        </div>
        <!-- Delete button -->
        <button
          class="flex-shrink-0 mt-0.5 opacity-0 group-hover:opacity-100 transition-opacity p-0.5 rounded hover:bg-n-alpha-3"
          :disabled="deletingId === activity.id"
          @click.stop="deleteActivity(activity.id)"
        >
          <span
            class="i-lucide-x size-3.5"
            :class="
              deletingId === activity.id
                ? 'text-n-slate-8 animate-pulse'
                : 'text-n-slate-9 hover:text-red-500'
            "
          />
        </button>
      </div>
    </div>
  </div>
</template>
