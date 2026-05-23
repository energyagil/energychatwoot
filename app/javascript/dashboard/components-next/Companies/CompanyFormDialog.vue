<script setup>
import { ref, computed, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useAlert } from 'dashboard/composables';
import { useCompaniesStore } from 'dashboard/stores/companies';

import Dialog from 'dashboard/components-next/dialog/Dialog.vue';
import Input from 'dashboard/components-next/input/Input.vue';

const props = defineProps({
  company: {
    type: Object,
    default: null,
  },
});

const emit = defineEmits(['success']);

const { t } = useI18n();

const companiesStore = useCompaniesStore();
const dialogRef = ref(null);
const isSubmitting = ref(false);

const form = ref({
  name: '',
  domain: '',
  description: '',
});

const isEditing = computed(() => !!props.company);

const dialogTitle = computed(() =>
  isEditing.value
    ? t('COMPANIES.FORM.EDIT_TITLE')
    : t('COMPANIES.FORM.NEW_TITLE')
);

const confirmLabel = computed(() =>
  isEditing.value
    ? t('COMPANIES.FORM.SAVE_CHANGES')
    : t('COMPANIES.FORM.CREATE')
);

const isFormValid = computed(() => form.value.name.trim().length > 0);

const resetForm = () => {
  if (props.company) {
    form.value = {
      name: props.company.name || '',
      domain: props.company.domain || '',
      description: props.company.description || '',
    };
  } else {
    form.value = { name: '', domain: '', description: '' };
  }
};

watch(() => props.company, resetForm, { immediate: true });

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
    if (isEditing.value) {
      await companiesStore.update({
        id: props.company.id,
        company: form.value,
      });
      useAlert(t('COMPANIES.FORM.SUCCESS_UPDATE'));
    } else {
      await companiesStore.create({ company: form.value });
      useAlert(t('COMPANIES.FORM.SUCCESS_CREATE'));
    }
    emit('success');
    close();
  } catch (error) {
    useAlert(
      isEditing.value
        ? t('COMPANIES.FORM.ERROR_UPDATE')
        : t('COMPANIES.FORM.ERROR_CREATE')
    );
  } finally {
    isSubmitting.value = false;
  }
};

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
    @confirm="handleConfirm"
  >
    <div class="flex flex-col gap-4">
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('COMPANIES.FORM.NAME_LABEL') }}
        </label>
        <Input
          v-model="form.name"
          type="text"
          placeholder="Ej. Flotilla DiDi Otay"
        />
      </div>
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('COMPANIES.FORM.DOMAIN_LABEL') }}
        </label>
        <Input v-model="form.domain" type="text" placeholder="Ej. didi.com" />
      </div>
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('COMPANIES.FORM.DESCRIPTION_LABEL') }}
        </label>
        <Input
          v-model="form.description"
          type="text"
          placeholder="Descripción breve de la empresa"
        />
      </div>
    </div>
  </Dialog>
</template>
