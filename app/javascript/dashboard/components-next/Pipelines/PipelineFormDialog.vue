<script setup>
import { ref, computed, watch, nextTick } from 'vue';
import { useI18n } from 'vue-i18n';
import { useAlert } from 'dashboard/composables';
import { usePipelinesStore } from 'dashboard/stores/pipelines';

import Dialog from 'dashboard/components-next/dialog/Dialog.vue';
import Input from 'dashboard/components-next/input/Input.vue';
import Button from 'dashboard/components-next/button/Button.vue';
import Icon from 'dashboard/components-next/icon/Icon.vue';

const props = defineProps({
  pipeline: { type: Object, default: null },
});

const emit = defineEmits(['success']);

const { t } = useI18n();

const store = usePipelinesStore();
const dialogRef = ref(null);
const isSubmitting = ref(false);

const form = ref({
  name: '',
  description: '',
  stages: [
    { name: t('PIPELINES.DEFAULT_STAGES.PROSPECT'), _key: 1 },
    { name: t('PIPELINES.DEFAULT_STAGES.CONTACTED'), _key: 2 },
    { name: t('PIPELINES.DEFAULT_STAGES.QUOTE'), _key: 3 },
    { name: t('PIPELINES.DEFAULT_STAGES.NEGOTIATION'), _key: 4 },
    { name: t('PIPELINES.DEFAULT_STAGES.CLOSED'), _key: 5 },
  ],
});

let keyCounter = 100;

const isEditing = computed(() => !!props.pipeline);
const dialogTitle = computed(() =>
  isEditing.value
    ? t('PIPELINES.PIPELINE_FORM.EDIT_TITLE')
    : t('PIPELINES.PIPELINE_FORM.NEW_TITLE')
);
const confirmLabel = computed(() =>
  isEditing.value
    ? t('PIPELINES.PIPELINE_FORM.SAVE_CHANGES')
    : t('PIPELINES.PIPELINE_FORM.CREATE')
);
const isFormValid = computed(
  () =>
    form.value.name.trim().length > 0 &&
    form.value.stages.length > 0 &&
    form.value.stages.every(s => s.name.trim().length > 0)
);

const resetForm = () => {
  if (props.pipeline) {
    form.value = {
      name: props.pipeline.name || '',
      description: props.pipeline.description || '',
      stages: (props.pipeline.stages || []).map(s => {
        keyCounter += 1;
        return {
          id: s.id,
          name: s.name,
          _key: keyCounter,
        };
      }),
    };
  } else {
    keyCounter = 100;
    form.value = {
      name: '',
      description: '',
      stages: [
        { name: t('PIPELINES.DEFAULT_STAGES.PROSPECT'), _key: 1 },
        { name: t('PIPELINES.DEFAULT_STAGES.CONTACTED'), _key: 2 },
        { name: t('PIPELINES.DEFAULT_STAGES.QUOTE'), _key: 3 },
        { name: t('PIPELINES.DEFAULT_STAGES.NEGOTIATION'), _key: 4 },
        { name: t('PIPELINES.DEFAULT_STAGES.CLOSED'), _key: 5 },
      ],
    };
  }
};

const addStage = () => {
  keyCounter += 1;
  form.value.stages.push({ name: '', _key: keyCounter });
  nextTick(() => {
    const inputs = document.querySelectorAll('[data-stage-input]');
    inputs[inputs.length - 1]?.focus();
  });
};

const removeStage = index => {
  form.value.stages.splice(index, 1);
};

const open = () => {
  resetForm();
  dialogRef.value?.open();
};

const close = () => {
  dialogRef.value?.close();
};

const handleConfirm = async () => {
  if (!isFormValid.value) return;
  isSubmitting.value = true;

  try {
    const stagesAttrs = form.value.stages.map((s, i) => ({
      ...(s.id ? { id: s.id } : {}),
      name: s.name,
      position: i,
    }));

    const payload = {
      pipeline: {
        name: form.value.name,
        description: form.value.description,
        pipeline_stages_attributes: stagesAttrs,
      },
    };

    if (isEditing.value) {
      await store.updatePipeline(props.pipeline.id, payload);
      useAlert(t('PIPELINES.PIPELINE_FORM.UPDATED_SUCCESS'));
    } else {
      await store.createPipeline(payload);
      useAlert(t('PIPELINES.PIPELINE_FORM.CREATED_SUCCESS'));
    }
    emit('success');
    close();
  } catch {
    useAlert(t('PIPELINES.PIPELINE_FORM.SAVE_ERROR'));
  } finally {
    isSubmitting.value = false;
  }
};

watch(() => props.pipeline, resetForm, { immediate: true });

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
    width="xl"
    @confirm="handleConfirm"
  >
    <div class="flex flex-col gap-5">
      <!-- Name -->
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('PIPELINES.FORM.NAME_LABEL') }}
        </label>
        <Input
          v-model="form.name"
          type="text"
          :placeholder="$t('PIPELINES.PIPELINE_FORM.PIPELINE_NAME_PLACEHOLDER')"
        />
      </div>

      <!-- Description -->
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('PIPELINES.FORM.DESCRIPTION_LABEL') }}
        </label>
        <Input
          v-model="form.description"
          type="text"
          :placeholder="$t('PIPELINES.FORM.DESCRIPTION_PLACEHOLDER')"
        />
      </div>

      <!-- Stages -->
      <div>
        <div class="flex items-center justify-between mb-2">
          <label class="text-sm font-medium text-n-slate-11">
            {{ $t('PIPELINES.FORM.STAGES_LABEL') }}
          </label>
          <Button
            :label="$t('PIPELINES.FORM.ADD_STAGE')"
            icon="i-lucide-plus"
            variant="ghost"
            color="slate"
            size="xs"
            @click="addStage"
          />
        </div>
        <div class="flex flex-col gap-2">
          <div
            v-for="(stage, index) in form.stages"
            :key="stage._key"
            class="flex items-center gap-2"
          >
            <span
              class="flex items-center justify-center w-6 h-6 rounded-full bg-n-alpha-2 text-xs font-medium text-n-slate-11 flex-shrink-0"
            >
              {{ index + 1 }}
            </span>
            <Input
              v-model="stage.name"
              data-stage-input
              type="text"
              :placeholder="
                $t('PIPELINES.FORM.STAGE_N_PLACEHOLDER', { index: index + 1 })
              "
              class="flex-1"
            />
            <button
              v-if="form.stages.length > 1"
              class="flex items-center justify-center w-7 h-7 rounded-md hover:bg-n-alpha-2 text-n-slate-10 hover:text-ruby-9 transition-colors"
              @click="removeStage(index)"
            >
              <Icon icon="i-lucide-x" size="size-4" />
            </button>
          </div>
        </div>
      </div>
    </div>
  </Dialog>
</template>
