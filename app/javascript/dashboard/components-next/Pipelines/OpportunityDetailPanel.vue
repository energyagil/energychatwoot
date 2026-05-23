<script setup>
import { ref, computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useAlert } from 'dashboard/composables';
import { usePipelinesStore } from 'dashboard/stores/pipelines';
import { getStatusOption, getPriorityOption } from './pipelineConstants';

import Dialog from 'dashboard/components-next/dialog/Dialog.vue';
import Avatar from 'dashboard/components-next/avatar/Avatar.vue';
import Button from 'dashboard/components-next/button/Button.vue';
import Label from 'dashboard/components-next/label/Label.vue';
import OpportunityActivities from './OpportunityActivities.vue';
import OpportunityNotesList from './OpportunityNotesList.vue';

const props = defineProps({
  pipelineId: { type: [Number, String], default: null },
  stages: { type: Array, default: () => [] },
});

const emit = defineEmits(['edit', 'deleted']);

const { t } = useI18n();
const store = usePipelinesStore();
const dialogRef = ref(null);
const opportunity = ref(null);
const isDeleting = ref(false);
const showDeleteConfirm = ref(false);

const formatMXN = val =>
  Number(val || 0).toLocaleString('es-MX', {
    style: 'currency',
    currency: 'MXN',
    minimumFractionDigits: 0,
  });

const displayValue = computed(() => formatMXN(opportunity.value?.value));

const statusOption = computed(() => getStatusOption(opportunity.value?.status));
const priorityOption = computed(() =>
  getPriorityOption(opportunity.value?.priority)
);

const currentStageName = computed(() => {
  if (!opportunity.value) return '';
  const stage = props.stages.find(
    s => s.id === opportunity.value.pipelineStageId
  );
  return stage?.name || '';
});

const isOverdue = computed(() => {
  if (!opportunity.value?.nextActionDate) return false;
  return (
    new Date(opportunity.value.nextActionDate) <
    new Date(new Date().toDateString())
  );
});

const formatDate = dateStr => {
  if (!dateStr) return '';
  return new Date(dateStr).toLocaleDateString('es-MX', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  });
};

const open = opp => {
  opportunity.value = opp;
  showDeleteConfirm.value = false;
  dialogRef.value?.open();
};

const close = () => {
  dialogRef.value?.close();
};

const handleEdit = () => {
  emit('edit', opportunity.value);
  close();
};

const handleDelete = async () => {
  if (!showDeleteConfirm.value) {
    showDeleteConfirm.value = true;
    return;
  }
  isDeleting.value = true;
  try {
    await store.deleteOpportunity(props.pipelineId, opportunity.value.id);
    useAlert(t('PIPELINES.OPPORTUNITY.DELETED_SUCCESS'));
    emit('deleted');
    close();
  } catch {
    useAlert(t('PIPELINES.OPPORTUNITY.DELETE_ERROR'));
  } finally {
    isDeleting.value = false;
    showDeleteConfirm.value = false;
  }
};

defineExpose({ open, close });
</script>

<template>
  <Dialog
    ref="dialogRef"
    type="edit"
    :title="opportunity?.name || $t('PIPELINES.OPPORTUNITY.DETAIL_TITLE')"
    :show-confirm-button="false"
    :show-cancel-button="false"
    width="3xl"
  >
    <div v-if="opportunity" class="flex flex-col gap-5">
      <!-- Action buttons -->
      <div class="flex items-center gap-2 justify-end">
        <Button
          :label="$t('PIPELINES.OPPORTUNITY.EDIT_BTN')"
          icon="i-lucide-pencil"
          variant="faded"
          color="slate"
          size="sm"
          @click="handleEdit"
        />
        <Button
          :label="
            showDeleteConfirm
              ? $t('PIPELINES.OPPORTUNITY.DELETE_CONFIRM_BTN')
              : $t('PIPELINES.OPPORTUNITY.DELETE_BTN')
          "
          icon="i-lucide-trash-2"
          :variant="showDeleteConfirm ? 'solid' : 'faded'"
          :color="showDeleteConfirm ? 'ruby' : 'slate'"
          size="sm"
          :is-loading="isDeleting"
          @click="handleDelete"
        />
      </div>

      <!-- Main info grid -->
      <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
        <!-- Value -->
        <div class="flex flex-col gap-1">
          <span class="text-xs text-n-slate-10">
            {{ $t('PIPELINES.OPPORTUNITY.VALUE_LABEL') }}
          </span>
          <span
            class="text-lg font-semibold text-green-600 dark:text-green-400"
          >
            {{ displayValue }}
          </span>
        </div>

        <!-- Stage -->
        <div class="flex flex-col gap-1">
          <span class="text-xs text-n-slate-10">
            {{ $t('PIPELINES.OPPORTUNITY.STAGE_LABEL') }}
          </span>
          <span
            class="inline-flex items-center gap-1.5 text-sm font-medium text-n-slate-12"
          >
            <span class="i-lucide-layers size-3.5 text-n-slate-10" />
            {{ currentStageName }}
          </span>
        </div>

        <!-- Status -->
        <div class="flex flex-col gap-1">
          <span class="text-xs text-n-slate-10">
            {{ $t('PIPELINES.OPPORTUNITY.STATUS_LABEL') }}
          </span>
          <Label
            :label="`${statusOption.emoji} ${statusOption.label}`"
            :color="statusOption.color"
            compact
          />
        </div>

        <!-- Priority -->
        <div class="flex flex-col gap-1">
          <span class="text-xs text-n-slate-10">
            {{ $t('PIPELINES.OPPORTUNITY.PRIORITY_LABEL') }}
          </span>
          <span
            class="inline-flex items-center gap-1.5 text-sm font-medium text-n-slate-12"
          >
            <span
              class="size-4"
              :class="priorityOption.icon"
              :style="{
                color:
                  priorityOption.color === 'ruby'
                    ? '#e54666'
                    : priorityOption.color === 'amber'
                      ? '#f59e0b'
                      : '#64748b',
              }"
            />
            {{ priorityOption.label }}
          </span>
        </div>

        <!-- Contact -->
        <div class="flex flex-col gap-1">
          <span class="text-xs text-n-slate-10">
            {{ $t('PIPELINES.OPPORTUNITY.CONTACT_LABEL') }}
          </span>
          <div v-if="opportunity.contact" class="flex items-center gap-2">
            <Avatar
              :name="opportunity.contact.name"
              :src="opportunity.contact.thumbnail"
              :size="24"
              rounded-full
            />
            <span class="text-sm text-n-slate-12">
              {{ opportunity.contact.name }}
            </span>
          </div>
          <span v-else class="text-sm text-n-slate-10">&mdash;</span>
        </div>

        <!-- Company -->
        <div class="flex flex-col gap-1">
          <span class="text-xs text-n-slate-10">
            {{ $t('PIPELINES.OPPORTUNITY.COMPANY_LABEL') }}
          </span>
          <div v-if="opportunity.company" class="flex items-center gap-2">
            <span class="i-lucide-building-2 size-4 text-n-slate-10" />
            <span class="text-sm text-n-slate-12">
              {{ opportunity.company.name }}
            </span>
          </div>
          <span v-else class="text-sm text-n-slate-10">&mdash;</span>
        </div>

        <!-- Assignee -->
        <div class="flex flex-col gap-1">
          <span class="text-xs text-n-slate-10">
            {{ $t('PIPELINES.OPPORTUNITY.ASSIGNEE_LABEL') }}
          </span>
          <div v-if="opportunity.assignee" class="flex items-center gap-2">
            <Avatar
              :name="opportunity.assignee.name"
              :src="opportunity.assignee.thumbnail"
              :size="24"
              rounded-full
            />
            <span class="text-sm text-n-slate-12">
              {{ opportunity.assignee.name }}
            </span>
          </div>
          <span v-else class="text-sm text-n-slate-10">&mdash;</span>
        </div>

        <!-- Next Action -->
        <div class="flex flex-col gap-1">
          <span class="text-xs text-n-slate-10">
            {{ $t('PIPELINES.OPPORTUNITY.NEXT_ACTION_LABEL') }}
          </span>
          <span
            v-if="opportunity.nextAction"
            class="text-sm"
            :class="isOverdue ? 'text-red-500 font-medium' : 'text-n-slate-12'"
          >
            <span
              class="i-lucide-calendar-clock size-3.5 mr-1"
              :class="isOverdue ? 'text-red-500' : 'text-n-slate-10'"
            />
            {{ opportunity.nextAction }}
          </span>
          <span v-else class="text-sm text-n-slate-10">&mdash;</span>
        </div>

        <!-- Next Action Date -->
        <div class="flex flex-col gap-1">
          <span class="text-xs text-n-slate-10">
            {{ $t('PIPELINES.OPPORTUNITY.DEADLINE_LABEL') }}
          </span>
          <span
            v-if="opportunity.nextActionDate"
            class="text-sm"
            :class="isOverdue ? 'text-red-500 font-medium' : 'text-n-slate-11'"
          >
            {{ formatDate(opportunity.nextActionDate) }}
            <span v-if="isOverdue" class="text-[10px] ml-1">
              {{ $t('PIPELINES.OPPORTUNITY.OVERDUE_TAG') }}
            </span>
          </span>
          <span v-else class="text-sm text-n-slate-10">&mdash;</span>
        </div>

        <!-- Created at -->
        <div class="flex flex-col gap-1">
          <span class="text-xs text-n-slate-10">
            {{ $t('PIPELINES.OPPORTUNITY.CREATED_LABEL') }}
          </span>
          <span class="text-sm text-n-slate-11">
            {{
              opportunity.createdAt
                ? new Date(opportunity.createdAt).toLocaleDateString('es-MX', {
                    day: 'numeric',
                    month: 'long',
                    year: 'numeric',
                  })
                : '—'
            }}
          </span>
        </div>
      </div>

      <!-- Business data -->
      <div
        v-if="
          opportunity.customAttributes &&
          Object.values(opportunity.customAttributes).some(v => v)
        "
        class="flex flex-col gap-3"
      >
        <h4
          class="text-xs font-semibold text-n-slate-10 uppercase tracking-wide"
        >
          {{ $t('PIPELINES.OPPORTUNITY.BUSINESS_DATA_HEADER') }}
        </h4>
        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div
            v-if="
              opportunity.customAttributes?.tipo_de_negocio ||
              opportunity.customAttributes?.tipoDeNegocio
            "
            class="flex flex-col gap-1"
          >
            <span class="text-xs text-n-slate-10">
              {{ $t('PIPELINES.OPPORTUNITY.BUSINESS_TYPE_LABEL') }}
            </span>
            <span class="text-sm text-n-slate-12">
              {{
                opportunity.customAttributes?.tipo_de_negocio ||
                opportunity.customAttributes?.tipoDeNegocio
              }}
            </span>
          </div>
          <div
            v-if="
              opportunity.customAttributes?.litros_mensuales ||
              opportunity.customAttributes?.litrosMensuales
            "
            class="flex flex-col gap-1"
          >
            <span class="text-xs text-n-slate-10">
              {{ $t('PIPELINES.OPPORTUNITY.MONTHLY_LITERS_LABEL') }}
            </span>
            <span class="text-sm text-n-slate-12 flex items-center gap-1">
              <span class="i-lucide-fuel size-3.5 text-n-slate-10" />
              {{
                Number(
                  opportunity.customAttributes?.litros_mensuales ||
                    opportunity.customAttributes?.litrosMensuales ||
                    0
                ).toLocaleString('es-MX')
              }}
              {{ $t('PIPELINES.OPPORTUNITY.LITERS_SUFFIX') }}
            </span>
          </div>
          <div
            v-if="opportunity.customAttributes?.unidades"
            class="flex flex-col gap-1"
          >
            <span class="text-xs text-n-slate-10">
              {{ $t('PIPELINES.OPPORTUNITY.UNITS_LABEL') }}
            </span>
            <span class="text-sm text-n-slate-12 flex items-center gap-1">
              <span class="i-lucide-truck size-3.5 text-n-slate-10" />
              {{ opportunity.customAttributes.unidades }}
            </span>
          </div>
          <div
            v-if="
              opportunity.customAttributes?.empresa_actual ||
              opportunity.customAttributes?.empresaActual
            "
            class="flex flex-col gap-1"
          >
            <span class="text-xs text-n-slate-10">
              {{ $t('PIPELINES.OPPORTUNITY.CURRENT_COMPANY_LABEL') }}
            </span>
            <span class="text-sm text-n-slate-12 flex items-center gap-1">
              <span class="i-lucide-building-2 size-3.5 text-n-slate-10" />
              {{
                opportunity.customAttributes?.empresa_actual ||
                opportunity.customAttributes?.empresaActual
              }}
            </span>
          </div>
          <div
            v-if="
              opportunity.customAttributes?.estaciones_interes ||
              opportunity.customAttributes?.estacionesInteres
            "
            class="flex flex-col gap-1"
          >
            <span class="text-xs text-n-slate-10">
              {{ $t('PIPELINES.OPPORTUNITY.STATIONS_LABEL') }}
            </span>
            <span class="text-sm text-n-slate-12 flex items-center gap-1">
              <span class="i-lucide-map-pin size-3.5 text-n-slate-10" />
              {{
                opportunity.customAttributes?.estaciones_interes ||
                opportunity.customAttributes?.estacionesInteres
              }}
            </span>
          </div>
          <div
            v-if="opportunity.customAttributes?.ubicacion"
            class="flex flex-col gap-1"
          >
            <span class="text-xs text-n-slate-10">
              {{ $t('PIPELINES.OPPORTUNITY.LOCATION_LABEL') }}
            </span>
            <span class="text-sm text-n-slate-12 flex items-center gap-1">
              <span class="i-lucide-navigation size-3.5 text-n-slate-10" />
              {{ opportunity.customAttributes.ubicacion }}
            </span>
          </div>
        </div>
      </div>

      <!-- Activities -->
      <hr class="border-n-strong" />
      <OpportunityActivities
        :pipeline-id="pipelineId"
        :opportunity-id="opportunity.id"
      />

      <!-- Notes -->
      <hr class="border-n-strong" />
      <OpportunityNotesList
        :pipeline-id="pipelineId"
        :opportunity-id="opportunity.id"
      />
    </div>
  </Dialog>
</template>
