<script setup>
import { ref, computed, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useAlert } from 'dashboard/composables';
import { usePipelinesStore } from 'dashboard/stores/pipelines';
import { STATUS_OPTIONS, PRIORITY_OPTIONS } from './pipelineConstants';

import Dialog from 'dashboard/components-next/dialog/Dialog.vue';
import Input from 'dashboard/components-next/input/Input.vue';

const props = defineProps({
  pipelineId: { type: [Number, String], default: null },
  stages: { type: Array, default: () => [] },
  opportunity: { type: Object, default: null },
  defaultStageId: { type: [Number, String], default: null },
});

const emit = defineEmits(['success']);

const { t } = useI18n();

const store = usePipelinesStore();
const dialogRef = ref(null);
const isSubmitting = ref(false);

const form = ref({
  name: '',
  value: '',
  pipeline_stage_id: '',
  contact_id: '',
  company_id: '',
  assignee_id: '',
  status: 'en_proceso',
  priority: 'media',
  next_action: '',
  next_action_date: '',
  tipo_de_negocio: '',
  ubicacion: '',
  litros_mensuales: '',
  unidades: '',
  empresa_actual: '',
  estaciones_interes: '',
});

const isEditing = computed(() => !!props.opportunity);
const dialogTitle = computed(() =>
  isEditing.value
    ? t('PIPELINES.OPPORTUNITY.EDIT_TITLE')
    : t('PIPELINES.OPPORTUNITY.NEW_TITLE')
);
const confirmLabel = computed(() =>
  isEditing.value
    ? t('PIPELINES.OPPORTUNITY.SAVE')
    : t('PIPELINES.OPPORTUNITY.CREATE')
);
const isFormValid = computed(
  () => form.value.name.trim().length > 0 && form.value.pipeline_stage_id
);

const resetForm = () => {
  if (props.opportunity) {
    form.value = {
      name: props.opportunity.name || '',
      value: props.opportunity.value || '',
      pipeline_stage_id: props.opportunity.pipelineStageId || '',
      contact_id: props.opportunity.contact?.id || '',
      company_id: props.opportunity.company?.id || '',
      assignee_id: props.opportunity.assignee?.id || '',
      status: props.opportunity.status || 'en_proceso',
      priority: props.opportunity.priority || 'media',
      next_action: props.opportunity.nextAction || '',
      next_action_date: props.opportunity.nextActionDate || '',
      tipo_de_negocio:
        props.opportunity.customAttributes?.tipo_de_negocio ||
        props.opportunity.customAttributes?.tipoDeNegocio ||
        '',
      ubicacion: props.opportunity.customAttributes?.ubicacion || '',
      litros_mensuales:
        props.opportunity.customAttributes?.litros_mensuales ||
        props.opportunity.customAttributes?.litrosMensuales ||
        '',
      unidades: props.opportunity.customAttributes?.unidades || '',
      empresa_actual:
        props.opportunity.customAttributes?.empresa_actual ||
        props.opportunity.customAttributes?.empresaActual ||
        '',
      estaciones_interes:
        props.opportunity.customAttributes?.estaciones_interes ||
        props.opportunity.customAttributes?.estacionesInteres ||
        '',
    };
  } else {
    form.value = {
      name: '',
      value: '',
      pipeline_stage_id: props.defaultStageId || props.stages[0]?.id || '',
      contact_id: '',
      company_id: '',
      assignee_id: '',
      status: 'en_proceso',
      priority: 'media',
      next_action: '',
      next_action_date: '',
      tipo_de_negocio: '',
      ubicacion: '',
      litros_mensuales: '',
      unidades: '',
      empresa_actual: '',
      estaciones_interes: '',
    };
  }
};

const open = stageId => {
  if (stageId) form.value.pipeline_stage_id = stageId;
  resetForm();
  if (stageId) form.value.pipeline_stage_id = stageId;
  dialogRef.value?.open();
};

const close = () => dialogRef.value?.close();

const handleConfirm = async () => {
  if (!isFormValid.value) return;
  isSubmitting.value = true;

  try {
    const payload = {
      opportunity: {
        name: form.value.name,
        value: Number(form.value.value) || 0,
        pipeline_stage_id: form.value.pipeline_stage_id,
        status: form.value.status,
        priority: form.value.priority,
        ...(form.value.next_action
          ? { next_action: form.value.next_action }
          : {}),
        ...(form.value.next_action_date
          ? { next_action_date: form.value.next_action_date }
          : {}),
        ...(form.value.contact_id ? { contact_id: form.value.contact_id } : {}),
        ...(form.value.company_id ? { company_id: form.value.company_id } : {}),
        ...(form.value.assignee_id
          ? { assignee_id: form.value.assignee_id }
          : {}),
        custom_attributes: {
          tipo_de_negocio: form.value.tipo_de_negocio || '',
          ubicacion: form.value.ubicacion || '',
          litros_mensuales: form.value.litros_mensuales || '',
          unidades: form.value.unidades || '',
          empresa_actual: form.value.empresa_actual || '',
          estaciones_interes: form.value.estaciones_interes || '',
        },
      },
    };

    if (isEditing.value) {
      await store.updateOpportunity(
        props.pipelineId,
        props.opportunity.id,
        payload
      );
      useAlert(t('PIPELINES.OPPORTUNITY.UPDATED_SUCCESS'));
    } else {
      await store.createOpportunity(props.pipelineId, payload);
      useAlert(t('PIPELINES.OPPORTUNITY.CREATED_SUCCESS'));
    }
    emit('success');
    close();
  } catch {
    useAlert(t('PIPELINES.OPPORTUNITY.SAVE_ERROR'));
  } finally {
    isSubmitting.value = false;
  }
};

watch(() => props.opportunity, resetForm, { immediate: true });

defineExpose({ open, close });
</script>

<template>
  <Dialog
    ref="dialogRef"
    type="edit"
    :title="dialogTitle"
    :confirm-button-label="confirmLabel"
    :disable-confirm-button="!isFormValid"
    :is-loading="isSubmitting"
    width="lg"
    @confirm="handleConfirm"
  >
    <div class="flex flex-col gap-4">
      <!-- Name -->
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('PIPELINES.FORM.NAME_LABEL') }}
        </label>
        <Input
          v-model="form.name"
          type="text"
          :placeholder="$t('PIPELINES.FORM.NAME_PLACEHOLDER')"
        />
      </div>

      <!-- Value -->
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('PIPELINES.FORM.VALUE_LABEL') }}
        </label>
        <Input v-model="form.value" type="number" placeholder="0" />
      </div>

      <!-- Stage -->
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('PIPELINES.FORM.STAGE_LABEL') }}
        </label>
        <select
          v-model="form.pipeline_stage_id"
          class="w-full h-8 px-3 rounded-lg border border-n-strong bg-n-alpha-2 text-sm text-n-slate-12 outline-none focus:border-blue-500"
        >
          <option value="" disabled>
            {{ $t('PIPELINES.FORM.SELECT_STAGE') }}
          </option>
          <option v-for="stage in stages" :key="stage.id" :value="stage.id">
            {{ stage.name }}
          </option>
        </select>
      </div>

      <!-- Status + Priority row -->
      <div class="grid grid-cols-2 gap-4">
        <!-- Status -->
        <div>
          <label class="block text-sm font-medium text-n-slate-11 mb-1">
            {{ $t('PIPELINES.FORM.STATUS_LABEL') }}
          </label>
          <select
            v-model="form.status"
            class="w-full h-8 px-3 rounded-lg border border-n-strong bg-n-alpha-2 text-sm text-n-slate-12 outline-none focus:border-blue-500"
          >
            <option
              v-for="opt in STATUS_OPTIONS"
              :key="opt.value"
              :value="opt.value"
            >
              {{ opt.emoji }} {{ opt.label }}
            </option>
          </select>
        </div>

        <!-- Priority -->
        <div>
          <label class="block text-sm font-medium text-n-slate-11 mb-1">
            {{ $t('PIPELINES.FORM.PRIORITY_LABEL') }}
          </label>
          <select
            v-model="form.priority"
            class="w-full h-8 px-3 rounded-lg border border-n-strong bg-n-alpha-2 text-sm text-n-slate-12 outline-none focus:border-blue-500"
          >
            <option
              v-for="opt in PRIORITY_OPTIONS"
              :key="opt.value"
              :value="opt.value"
            >
              {{ opt.label }}
            </option>
          </select>
        </div>
      </div>

      <!-- Next Action -->
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('PIPELINES.FORM.NEXT_ACTION_LABEL') }}
        </label>
        <Input
          v-model="form.next_action"
          type="text"
          :placeholder="$t('PIPELINES.FORM.NEXT_ACTION_PLACEHOLDER')"
        />
      </div>

      <!-- Next Action Date -->
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('PIPELINES.FORM.DEADLINE_LABEL') }}
        </label>
        <Input v-model="form.next_action_date" type="date" />
      </div>

      <!-- Business fields -->
      <div class="border-t border-n-strong pt-4 mt-1">
        <p
          class="text-xs font-semibold text-n-slate-10 uppercase tracking-wide mb-3"
        >
          {{ $t('PIPELINES.FORM.BUSINESS_DATA_HEADER') }}
        </p>
        <div class="flex flex-col gap-4">
          <div>
            <label class="block text-sm font-medium text-n-slate-11 mb-1">
              {{ $t('PIPELINES.FORM.BUSINESS_TYPE_LABEL') }}
            </label>
            <Input
              v-model="form.tipo_de_negocio"
              type="text"
              :placeholder="$t('PIPELINES.FORM.BUSINESS_TYPE_PLACEHOLDER')"
            />
          </div>
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-n-slate-11 mb-1">
                {{ $t('PIPELINES.FORM.MONTHLY_LITERS_LABEL') }}
              </label>
              <Input
                v-model="form.litros_mensuales"
                type="number"
                :placeholder="$t('PIPELINES.FORM.MONTHLY_LITERS_PLACEHOLDER')"
              />
            </div>
            <div>
              <label class="block text-sm font-medium text-n-slate-11 mb-1">
                {{ $t('PIPELINES.FORM.UNITS_LABEL') }}
              </label>
              <Input
                v-model="form.unidades"
                type="number"
                :placeholder="$t('PIPELINES.FORM.UNITS_PLACEHOLDER')"
              />
            </div>
          </div>
          <div>
            <label class="block text-sm font-medium text-n-slate-11 mb-1">
              {{ $t('PIPELINES.FORM.CURRENT_COMPANY_LABEL') }}
            </label>
            <Input
              v-model="form.empresa_actual"
              type="text"
              :placeholder="$t('PIPELINES.FORM.CURRENT_COMPANY_PLACEHOLDER')"
            />
          </div>
          <div>
            <label class="block text-sm font-medium text-n-slate-11 mb-1">
              {{ $t('PIPELINES.FORM.STATIONS_LABEL') }}
            </label>
            <Input
              v-model="form.estaciones_interes"
              type="text"
              :placeholder="$t('PIPELINES.FORM.STATIONS_PLACEHOLDER')"
            />
          </div>
          <div>
            <label class="block text-sm font-medium text-n-slate-11 mb-1">
              {{ $t('PIPELINES.FORM.LOCATION_LABEL') }}
            </label>
            <Input
              v-model="form.ubicacion"
              type="text"
              :placeholder="$t('PIPELINES.FORM.LOCATION_PLACEHOLDER')"
            />
          </div>
        </div>
      </div>
    </div>
  </Dialog>
</template>
