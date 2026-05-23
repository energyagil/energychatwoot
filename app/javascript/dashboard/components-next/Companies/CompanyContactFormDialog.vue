<script setup>
import { ref, computed, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useAlert } from 'dashboard/composables';
import ContactAPI from 'dashboard/api/contacts';

import Dialog from 'dashboard/components-next/dialog/Dialog.vue';
import Input from 'dashboard/components-next/input/Input.vue';

const props = defineProps({
  companyId: { type: [Number, String], required: true },
  contact: { type: Object, default: null },
});

const emit = defineEmits(['success']);

const { t } = useI18n();

const dialogRef = ref(null);
const isSubmitting = ref(false);

const form = ref({
  name: '',
  email: '',
  phone_number: '',
  vehiculo_modelo: '',
  vehiculo_anio: '',
  vehiculo_placa: '',
  litros_acumulados: '',
  estacion_favorita: '',
});

const isEditing = computed(() => !!props.contact);

const dialogTitle = computed(() =>
  isEditing.value
    ? t('COMPANIES.CONTACT_FORM.TITLE_EDIT')
    : t('COMPANIES.CONTACT_FORM.TITLE_NEW')
);

const confirmLabel = computed(() =>
  isEditing.value
    ? t('COMPANIES.CONTACT_FORM.CONFIRM_EDIT')
    : t('COMPANIES.CONTACT_FORM.CONFIRM_NEW')
);

const isFormValid = computed(() => form.value.name.trim().length > 0);

const getAttr = (contact, key) => {
  if (!contact) return '';
  const attrs =
    contact.additionalAttributes || contact.additional_attributes || {};
  return attrs[key] || '';
};

const resetForm = () => {
  if (props.contact) {
    form.value = {
      name: props.contact.name || '',
      email: props.contact.email || '',
      phone_number:
        props.contact.phoneNumber || props.contact.phone_number || '',
      vehiculo_modelo:
        getAttr(props.contact, 'vehiculoModelo') ||
        getAttr(props.contact, 'vehiculo_modelo') ||
        '',
      vehiculo_anio:
        getAttr(props.contact, 'vehiculoAnio') ||
        getAttr(props.contact, 'vehiculo_anio') ||
        '',
      vehiculo_placa:
        getAttr(props.contact, 'vehiculoPlaca') ||
        getAttr(props.contact, 'vehiculo_placa') ||
        '',
      litros_acumulados:
        getAttr(props.contact, 'litrosAcumulados') ||
        getAttr(props.contact, 'litros_acumulados') ||
        '',
      estacion_favorita:
        getAttr(props.contact, 'estacionFavorita') ||
        getAttr(props.contact, 'estacion_favorita') ||
        '',
    };
  } else {
    form.value = {
      name: '',
      email: '',
      phone_number: '',
      vehiculo_modelo: '',
      vehiculo_anio: '',
      vehiculo_placa: '',
      litros_acumulados: '',
      estacion_favorita: '',
    };
  }
};

watch(() => props.contact, resetForm, { immediate: true });

const open = () => {
  resetForm();
  dialogRef.value?.open();
};

const close = () => {
  dialogRef.value?.close();
};

const buildPayload = () => ({
  name: form.value.name,
  email: form.value.email || undefined,
  phone_number: form.value.phone_number || undefined,
  company_id: props.companyId,
  additional_attributes: {
    vehiculoModelo: form.value.vehiculo_modelo || '',
    vehiculoAnio: form.value.vehiculo_anio || '',
    vehiculoPlaca: form.value.vehiculo_placa || '',
    litrosAcumulados: form.value.litros_acumulados || '',
    estacionFavorita: form.value.estacion_favorita || '',
  },
});

const handleConfirm = async () => {
  if (!isFormValid.value) return;
  isSubmitting.value = true;

  try {
    if (isEditing.value) {
      await ContactAPI.update(props.contact.id, buildPayload());
      useAlert(t('COMPANIES.CONTACT_FORM.SUCCESS_UPDATE'));
    } else {
      await ContactAPI.create(buildPayload());
      useAlert(t('COMPANIES.CONTACT_FORM.SUCCESS_CREATE'));
    }
    emit('success');
    close();
  } catch (error) {
    const msg =
      error?.response?.data?.message ||
      (isEditing.value
        ? t('COMPANIES.CONTACT_FORM.ERROR_UPDATE')
        : t('COMPANIES.CONTACT_FORM.ERROR_CREATE'));
    useAlert(msg);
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
      <!-- Personal info -->
      <p class="text-xs font-semibold text-n-slate-10 uppercase tracking-wide">
        {{ $t('COMPANIES.CONTACT_FORM.PERSONAL_DATA') }}
      </p>
      <div>
        <label class="block text-sm font-medium text-n-slate-11 mb-1">
          {{ $t('COMPANIES.CONTACT_FORM.NAME_LABEL') }}
        </label>
        <Input
          v-model="form.name"
          type="text"
          :placeholder="$t('COMPANIES.CONTACT_FORM.NAME_PLACEHOLDER')"
        />
      </div>
      <div class="grid grid-cols-2 gap-4">
        <div>
          <label class="block text-sm font-medium text-n-slate-11 mb-1">
            {{ $t('COMPANIES.CONTACT_FORM.EMAIL_LABEL') }}
          </label>
          <Input
            v-model="form.email"
            type="email"
            :placeholder="$t('COMPANIES.CONTACT_FORM.EMAIL_PLACEHOLDER')"
          />
        </div>
        <div>
          <label class="block text-sm font-medium text-n-slate-11 mb-1">
            {{ $t('COMPANIES.CONTACT_FORM.PHONE_LABEL') }}
          </label>
          <Input
            v-model="form.phone_number"
            type="tel"
            :placeholder="$t('COMPANIES.CONTACT_FORM.PHONE_PLACEHOLDER')"
          />
        </div>
      </div>

      <!-- Vehicle info -->
      <div class="border-t border-n-strong pt-4 mt-1">
        <p
          class="text-xs font-semibold text-n-slate-10 uppercase tracking-wide mb-3"
        >
          {{ $t('COMPANIES.CONTACT_FORM.VEHICLE_DATA') }}
        </p>
        <div class="grid grid-cols-2 gap-4">
          <div>
            <label class="block text-sm font-medium text-n-slate-11 mb-1">
              {{ $t('COMPANIES.CONTACT_FORM.MODEL_LABEL') }}
            </label>
            <Input
              v-model="form.vehiculo_modelo"
              type="text"
              :placeholder="$t('COMPANIES.CONTACT_FORM.MODEL_PLACEHOLDER')"
            />
          </div>
          <div>
            <label class="block text-sm font-medium text-n-slate-11 mb-1">
              {{ $t('COMPANIES.CONTACT_FORM.YEAR_LABEL') }}
            </label>
            <Input
              v-model="form.vehiculo_anio"
              type="text"
              :placeholder="$t('COMPANIES.CONTACT_FORM.YEAR_PLACEHOLDER')"
            />
          </div>
        </div>
        <div class="grid grid-cols-2 gap-4 mt-4">
          <div>
            <label class="block text-sm font-medium text-n-slate-11 mb-1">
              {{ $t('COMPANIES.CONTACT_FORM.PLATE_LABEL') }}
            </label>
            <Input
              v-model="form.vehiculo_placa"
              type="text"
              :placeholder="$t('COMPANIES.CONTACT_FORM.PLATE_PLACEHOLDER')"
            />
          </div>
          <div>
            <label class="block text-sm font-medium text-n-slate-11 mb-1">
              {{ $t('COMPANIES.CONTACT_FORM.LITERS_LABEL') }}
            </label>
            <Input
              v-model="form.litros_acumulados"
              type="number"
              :placeholder="$t('COMPANIES.CONTACT_FORM.LITERS_PLACEHOLDER')"
            />
          </div>
        </div>
        <div class="mt-4">
          <label class="block text-sm font-medium text-n-slate-11 mb-1">
            {{ $t('COMPANIES.CONTACT_FORM.STATION_LABEL') }}
          </label>
          <Input
            v-model="form.estacion_favorita"
            type="text"
            :placeholder="$t('COMPANIES.CONTACT_FORM.STATION_PLACEHOLDER')"
          />
        </div>
      </div>
    </div>
  </Dialog>
</template>
