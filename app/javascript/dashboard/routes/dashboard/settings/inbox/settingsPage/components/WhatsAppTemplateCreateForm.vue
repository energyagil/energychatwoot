<script setup>
import { ref, computed, onMounted, nextTick } from 'vue';
import { useI18n } from 'vue-i18n';
import { useStore } from 'vuex';
import { useAlert } from 'dashboard/composables';
import Dialog from 'dashboard/components-next/dialog/Dialog.vue';
import NextButton from 'dashboard/components-next/button/Button.vue';

const props = defineProps({
  inbox: {
    type: Object,
    required: true,
  },
});

const emit = defineEmits(['close', 'created']);

const { t } = useI18n();
const store = useStore();

const dialogRef = ref(null);
const isSubmitting = ref(false);

// Form fields
const templateName = ref('');
const category = ref('UTILITY');
const language = ref('en');
const headerFormat = ref('NONE');
const headerText = ref('');
const headerExample = ref('');
const headerExampleUrl = ref('');
const bodyText = ref('');
const bodyExamples = ref([]);
const footerText = ref('');
const buttons = ref([]);

const NAME_REGEX = /^[a-z][a-z0-9_]*$/;

const isNameValid = computed(() => {
  return templateName.value.length > 0 && NAME_REGEX.test(templateName.value);
});

const bodyVariables = computed(() => {
  const matches = bodyText.value.match(/\{\{(\d+)\}\}/g) || [];
  return [...new Set(matches)];
});

const isFormValid = computed(() => {
  return isNameValid.value && bodyText.value.trim().length > 0;
});

const languageOptions = [
  { value: 'en', label: 'English' },
  { value: 'es', label: 'Spanish' },
  { value: 'pt_BR', label: 'Portuguese (BR)' },
  { value: 'fr', label: 'French' },
  { value: 'de', label: 'German' },
  { value: 'it', label: 'Italian' },
  { value: 'ar', label: 'Arabic' },
  { value: 'hi', label: 'Hindi' },
  { value: 'zh_CN', label: 'Chinese (Simplified)' },
  { value: 'ja', label: 'Japanese' },
];

function addVariable() {
  const nextNum = bodyVariables.value.length + 1;
  bodyText.value += `{{${nextNum}}}`;
}

function addButton() {
  if (buttons.value.length >= 3) return;
  buttons.value.push({
    type: 'QUICK_REPLY',
    text: '',
    url: '',
    phone_number: '',
    example: '',
  });
}

function removeButton(index) {
  buttons.value.splice(index, 1);
}

async function handleSubmit() {
  if (!isFormValid.value || isSubmitting.value) return;

  isSubmitting.value = true;
  try {
    const templatePayload = {
      name: templateName.value,
      category: category.value,
      language: language.value,
      body_text: bodyText.value,
    };

    if (headerFormat.value !== 'NONE') {
      templatePayload.header_format = headerFormat.value;
      if (headerFormat.value === 'TEXT') {
        templatePayload.header_text = headerText.value;
        if (headerText.value.includes('{{')) {
          templatePayload.header_example = headerExample.value;
        }
      } else {
        templatePayload.header_example_url = headerExampleUrl.value;
      }
    }

    if (footerText.value) {
      templatePayload.footer_text = footerText.value;
    }

    if (bodyVariables.value.length > 0 && bodyExamples.value.length > 0) {
      templatePayload.body_examples = bodyExamples.value;
    }

    if (buttons.value.length > 0) {
      templatePayload.buttons = buttons.value.map(btn => ({
        type: btn.type,
        text: btn.text,
        ...(btn.type === 'URL' && { url: btn.url, example: btn.example }),
        ...(btn.type === 'PHONE_NUMBER' && {
          phone_number: btn.phone_number,
        }),
      }));
    }

    await store.dispatch('inboxes/createWhatsAppTemplate', {
      inboxId: props.inbox.id,
      template: templatePayload,
    });

    useAlert(t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.SUCCESS'));
    emit('created');
  } catch {
    useAlert(t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.ERROR'));
  } finally {
    isSubmitting.value = false;
  }
}

function handleClose() {
  emit('close');
}

onMounted(async () => {
  await nextTick();
  dialogRef.value?.open();
});
</script>

<template>
  <Dialog
    ref="dialogRef"
    :title="t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.TITLE')"
    :show-confirm-button="false"
    :show-cancel-button="false"
    width="2xl"
    overflow-y-auto
    @close="handleClose"
  >
    <div class="flex flex-col gap-5">
      <!-- Template Name -->
      <div>
        <label class="mb-1 block text-sm font-medium text-n-slate-12">
          {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.NAME.LABEL') }}
        </label>
        <input
          v-model="templateName"
          type="text"
          class="w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-2 text-sm text-n-slate-12"
          :placeholder="
            t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.NAME.PLACEHOLDER')
          "
        />
        <p class="mt-1 text-xs text-n-slate-10">
          {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.NAME.HELP') }}
        </p>
        <p
          v-if="templateName && !isNameValid"
          class="mt-1 text-xs text-red-500"
        >
          {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.NAME.ERROR') }}
        </p>
      </div>

      <!-- Category + Language row -->
      <div class="grid grid-cols-2 gap-4">
        <div>
          <label class="mb-1 block text-sm font-medium text-n-slate-12">
            {{
              t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.CATEGORY.LABEL')
            }}
          </label>
          <select
            v-model="category"
            class="w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-2 text-sm text-n-slate-12"
          >
            <option value="UTILITY">
              {{
                t(
                  'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.CATEGORY.UTILITY'
                )
              }}
            </option>
            <option value="MARKETING">
              {{
                t(
                  'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.CATEGORY.MARKETING'
                )
              }}
            </option>
          </select>
        </div>
        <div>
          <label class="mb-1 block text-sm font-medium text-n-slate-12">
            {{
              t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.LANGUAGE.LABEL')
            }}
          </label>
          <select
            v-model="language"
            class="w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-2 text-sm text-n-slate-12"
          >
            <option
              v-for="lang in languageOptions"
              :key="lang.value"
              :value="lang.value"
            >
              {{ lang.label }}
            </option>
          </select>
        </div>
      </div>

      <!-- Header -->
      <div>
        <label class="mb-1 block text-sm font-medium text-n-slate-12">
          {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.HEADER.LABEL') }}
        </label>
        <select
          v-model="headerFormat"
          class="w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-2 text-sm text-n-slate-12"
        >
          <option value="NONE">
            {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.HEADER.NONE') }}
          </option>
          <option value="TEXT">
            {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.HEADER.TEXT') }}
          </option>
          <option value="IMAGE">
            {{
              t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.HEADER.IMAGE')
            }}
          </option>
          <option value="VIDEO">
            {{
              t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.HEADER.VIDEO')
            }}
          </option>
          <option value="DOCUMENT">
            {{
              t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.HEADER.DOCUMENT')
            }}
          </option>
        </select>
        <input
          v-if="headerFormat === 'TEXT'"
          v-model="headerText"
          type="text"
          class="mt-2 w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-2 text-sm text-n-slate-12"
          :placeholder="
            t(
              'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.HEADER.TEXT_PLACEHOLDER'
            )
          "
        />
        <input
          v-if="headerFormat === 'TEXT' && headerText.includes('{{')"
          v-model="headerExample"
          type="text"
          class="mt-2 w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-2 text-sm text-n-slate-12"
          :placeholder="
            t(
              'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.HEADER.EXAMPLE_PLACEHOLDER'
            )
          "
        />
        <input
          v-if="['IMAGE', 'VIDEO', 'DOCUMENT'].includes(headerFormat)"
          v-model="headerExampleUrl"
          type="text"
          class="mt-2 w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-2 text-sm text-n-slate-12"
          :placeholder="
            t(
              'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.HEADER.MEDIA_URL_PLACEHOLDER'
            )
          "
        />
      </div>

      <!-- Body -->
      <div>
        <div class="mb-1 flex items-center justify-between">
          <label class="text-sm font-medium text-n-slate-12">
            {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BODY.LABEL') }}
          </label>
          <button
            type="button"
            class="text-xs text-blue-500 hover:text-blue-600"
            @click="addVariable"
          >
            {{
              t(
                'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BODY.ADD_VARIABLE'
              )
            }}
          </button>
        </div>
        <textarea
          v-model="bodyText"
          rows="4"
          class="w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-2 text-sm text-n-slate-12"
          :placeholder="
            t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BODY.PLACEHOLDER')
          "
        />

        <!-- Variable examples -->
        <div v-if="bodyVariables.length" class="mt-2 flex flex-col gap-2">
          <label class="text-xs font-medium text-n-slate-11">
            {{
              t(
                'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BODY.EXAMPLES_LABEL'
              )
            }}
          </label>
          <input
            v-for="(variable, index) in bodyVariables"
            :key="variable"
            v-model="bodyExamples[index]"
            type="text"
            class="w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-1.5 text-sm text-n-slate-12"
            :placeholder="`Example for ${variable}`"
          />
        </div>
      </div>

      <!-- Footer -->
      <div>
        <label class="mb-1 block text-sm font-medium text-n-slate-12">
          {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.FOOTER.LABEL') }}
        </label>
        <input
          v-model="footerText"
          type="text"
          maxlength="60"
          class="w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-2 text-sm text-n-slate-12"
          :placeholder="
            t(
              'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.FOOTER.PLACEHOLDER'
            )
          "
        />
      </div>

      <!-- Buttons -->
      <div>
        <div class="mb-2 flex items-center justify-between">
          <label class="text-sm font-medium text-n-slate-12">
            {{
              t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BUTTONS.LABEL')
            }}
          </label>
          <button
            v-if="buttons.length < 3"
            type="button"
            class="text-xs text-blue-500 hover:text-blue-600"
            @click="addButton"
          >
            {{
              t(
                'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BUTTONS.ADD_BUTTON'
              )
            }}
          </button>
          <span v-else class="text-xs text-n-slate-10">
            {{
              t(
                'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BUTTONS.MAX_REACHED'
              )
            }}
          </span>
        </div>

        <div
          v-for="(button, index) in buttons"
          :key="index"
          class="mb-3 rounded-lg border border-n-weak p-3"
        >
          <div class="mb-2 flex items-center justify-between">
            <select
              v-model="button.type"
              class="rounded-lg border border-n-weak bg-n-alpha-1 px-2 py-1 text-sm text-n-slate-12"
            >
              <option value="QUICK_REPLY">
                {{
                  t(
                    'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BUTTONS.QUICK_REPLY'
                  )
                }}
              </option>
              <option value="URL">
                {{
                  t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BUTTONS.URL')
                }}
              </option>
              <option value="PHONE_NUMBER">
                {{
                  t(
                    'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BUTTONS.PHONE_NUMBER'
                  )
                }}
              </option>
            </select>
            <button
              type="button"
              class="text-red-500 hover:text-red-600"
              @click="removeButton(index)"
            >
              <div class="i-lucide-x h-4 w-4" />
            </button>
          </div>
          <input
            v-model="button.text"
            type="text"
            class="mb-2 w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-1.5 text-sm text-n-slate-12"
            :placeholder="
              t(
                'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BUTTONS.TEXT_PLACEHOLDER'
              )
            "
          />
          <input
            v-if="button.type === 'URL'"
            v-model="button.url"
            type="text"
            class="mb-2 w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-1.5 text-sm text-n-slate-12"
            :placeholder="
              t(
                'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BUTTONS.URL_PLACEHOLDER'
              )
            "
          />
          <input
            v-if="
              button.type === 'URL' && button.url && button.url.includes('{{')
            "
            v-model="button.example"
            type="text"
            class="w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-1.5 text-sm text-n-slate-12"
            :placeholder="
              t(
                'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BUTTONS.EXAMPLE_PLACEHOLDER'
              )
            "
          />
          <input
            v-if="button.type === 'PHONE_NUMBER'"
            v-model="button.phone_number"
            type="text"
            class="w-full rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-1.5 text-sm text-n-slate-12"
            :placeholder="
              t(
                'INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.BUTTONS.PHONE_PLACEHOLDER'
              )
            "
          />
        </div>
      </div>
    </div>

    <template #footer>
      <div class="flex w-full items-center justify-between gap-3">
        <NextButton
          variant="faded"
          color="slate"
          class="w-full"
          :label="t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.CANCEL')"
          @click="handleClose"
        />
        <NextButton
          color="blue"
          class="w-full"
          :label="t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.SUBMIT')"
          :is-loading="isSubmitting"
          :disabled="!isFormValid || isSubmitting"
          @click="handleSubmit"
        />
      </div>
    </template>
  </Dialog>
</template>
