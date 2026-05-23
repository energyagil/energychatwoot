<script setup>
import { ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useAlert } from 'dashboard/composables';
import { useCompaniesStore } from 'dashboard/stores/companies';

import Dialog from 'dashboard/components-next/dialog/Dialog.vue';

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

const handleConfirm = async () => {
  if (!props.company?.id) return;

  try {
    await companiesStore.delete(props.company.id);
    useAlert(t('COMPANIES.CONFIRM_DELETE.SUCCESS'));
    emit('success');
    dialogRef.value?.close();
  } catch (error) {
    useAlert(t('COMPANIES.CONFIRM_DELETE.ERROR'));
  }
};

const open = () => dialogRef.value?.open();
const close = () => dialogRef.value?.close();

defineExpose({ open, close });
</script>

<template>
  <Dialog
    ref="dialogRef"
    type="alert"
    :title="$t('COMPANIES.CONFIRM_DELETE.TITLE')"
    :description="
      $t('COMPANIES.CONFIRM_DELETE.DESCRIPTION', {
        name: company?.name || '',
      })
    "
    :confirm-button-label="$t('COMPANIES.CONFIRM_DELETE.CONFIRM_LABEL')"
    @confirm="handleConfirm"
  />
</template>
