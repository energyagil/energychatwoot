<script setup>
import { ref, computed, onMounted } from 'vue';
import { useI18n } from 'vue-i18n';
import { useStore } from 'vuex';
import { useAlert } from 'dashboard/composables';
import NextButton from 'dashboard/components-next/button/Button.vue';
import TemplateStatusBadge from './components/TemplateStatusBadge.vue';
import WhatsAppTemplateCreateForm from './components/WhatsAppTemplateCreateForm.vue';

const props = defineProps({
  inbox: {
    type: Object,
    required: true,
  },
});

const { t } = useI18n();
const store = useStore();

const isSyncing = ref(false);
const showCreateForm = ref(false);
const deletingTemplate = ref(null);
const statusFilter = ref('');
const categoryFilter = ref('');
const searchQuery = ref('');

const templates = computed(() => {
  const all = props.inbox.message_templates || [];
  let filtered = all;

  if (statusFilter.value) {
    const s = statusFilter.value.toUpperCase();
    filtered = filtered.filter(tmpl => (tmpl.status || '').toUpperCase() === s);
  }

  if (categoryFilter.value) {
    const c = categoryFilter.value.toUpperCase();
    filtered = filtered.filter(
      tmpl => (tmpl.category || '').toUpperCase() === c
    );
  }

  if (searchQuery.value) {
    const q = searchQuery.value.toLowerCase();
    filtered = filtered.filter(tmpl =>
      (tmpl.name || '').toLowerCase().includes(q)
    );
  }

  return filtered;
});

const totalCount = computed(() => {
  return (props.inbox.message_templates || []).length;
});

async function syncTemplates() {
  isSyncing.value = true;
  try {
    await store.dispatch('inboxes/syncTemplates', props.inbox.id);
    useAlert(t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.SYNC_SUCCESS'));
    // Refresh inbox data to get updated templates
    await store.dispatch('inboxes/get', { inboxId: props.inbox.id });
  } catch {
    useAlert(t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_FORM.ERROR'));
  } finally {
    isSyncing.value = false;
  }
}

async function handleDelete(templateName) {
  if (!templateName) return;
  deletingTemplate.value = templateName;
  try {
    await store.dispatch('inboxes/deleteWhatsAppTemplate', {
      inboxId: props.inbox.id,
      templateName,
    });
    useAlert(t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.DELETE.SUCCESS'));
    await syncTemplates();
  } catch {
    useAlert(t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.DELETE.ERROR'));
  } finally {
    deletingTemplate.value = null;
  }
}

function handleTemplateCreated() {
  showCreateForm.value = false;
  syncTemplates();
}

onMounted(() => {
  if (!totalCount.value) {
    syncTemplates();
  }
});
</script>

<template>
  <div class="mx-6 max-w-6xl">
    <!-- Header -->
    <div class="mb-6">
      <h2 class="mb-1 text-lg font-medium text-n-slate-12">
        {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.TITLE') }}
      </h2>
      <p class="text-sm text-n-slate-11">
        {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.DESCRIPTION') }}
      </p>
    </div>

    <!-- Actions bar -->
    <div class="mb-4 flex flex-wrap items-center justify-between gap-3">
      <div class="flex flex-wrap items-center gap-2">
        <!-- Status filter -->
        <select
          v-model="statusFilter"
          class="rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-1.5 text-sm text-n-slate-12"
        >
          <option value="">
            {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.FILTERS.STATUS_ALL') }}
          </option>
          <option value="APPROVED">
            {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.FILTERS.STATUS_APPROVED') }}
          </option>
          <option value="PENDING">
            {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.FILTERS.STATUS_PENDING') }}
          </option>
          <option value="REJECTED">
            {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.FILTERS.STATUS_REJECTED') }}
          </option>
        </select>

        <!-- Category filter -->
        <select
          v-model="categoryFilter"
          class="rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-1.5 text-sm text-n-slate-12"
        >
          <option value="">
            {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.FILTERS.CATEGORY_ALL') }}
          </option>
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

        <!-- Search -->
        <input
          v-model="searchQuery"
          type="text"
          class="rounded-lg border border-n-weak bg-n-alpha-1 px-3 py-1.5 text-sm text-n-slate-12"
          :placeholder="
            t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.FILTERS.SEARCH_PLACEHOLDER')
          "
        />
      </div>

      <div class="flex items-center gap-2">
        <NextButton
          variant="faded"
          size="sm"
          icon="i-lucide-refresh-cw"
          :is-loading="isSyncing"
          @click="syncTemplates"
        >
          {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.SYNC_BUTTON') }}
        </NextButton>
        <NextButton
          variant="solid"
          size="sm"
          color-scheme="primary"
          icon="i-lucide-plus"
          @click="showCreateForm = true"
        >
          {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_BUTTON') }}
        </NextButton>
      </div>
    </div>

    <!-- Templates table -->
    <div
      v-if="templates.length"
      class="overflow-hidden rounded-xl border border-n-weak"
    >
      <table class="w-full">
        <thead>
          <tr class="border-b border-n-weak bg-n-alpha-1">
            <th class="px-4 py-3 text-left text-xs font-medium text-n-slate-11">
              {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.TABLE.NAME') }}
            </th>
            <th class="px-4 py-3 text-left text-xs font-medium text-n-slate-11">
              {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.TABLE.CATEGORY') }}
            </th>
            <th class="px-4 py-3 text-left text-xs font-medium text-n-slate-11">
              {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.TABLE.LANGUAGE') }}
            </th>
            <th class="px-4 py-3 text-left text-xs font-medium text-n-slate-11">
              {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.TABLE.STATUS') }}
            </th>
            <th
              class="px-4 py-3 text-right text-xs font-medium text-n-slate-11"
            >
              {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.TABLE.ACTIONS') }}
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="template in templates"
            :key="template.id || template.name"
            class="border-b border-n-weak last:border-b-0 hover:bg-n-alpha-1"
          >
            <td class="px-4 py-3">
              <span class="text-sm font-medium text-n-slate-12">
                {{ template.name }}
              </span>
            </td>
            <td class="px-4 py-3">
              <span class="text-sm text-n-slate-11">
                {{ template.category }}
              </span>
            </td>
            <td class="px-4 py-3">
              <span class="text-sm text-n-slate-11">
                {{ template.language }}
              </span>
            </td>
            <td class="px-4 py-3">
              <TemplateStatusBadge :status="template.status" />
            </td>
            <td class="px-4 py-3 text-right">
              <NextButton
                variant="ghost"
                size="xs"
                color-scheme="alert"
                icon="i-lucide-trash-2"
                :is-loading="deletingTemplate === template.name"
                @click="handleDelete(template.name)"
              />
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Empty state -->
    <div
      v-else
      class="flex flex-col items-center justify-center rounded-xl border border-n-weak py-16"
    >
      <div class="i-lucide-message-square-plus mb-3 text-3xl text-n-slate-9" />
      <p class="mb-4 text-sm text-n-slate-11">
        {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.EMPTY_STATE') }}
      </p>
      <NextButton
        variant="solid"
        size="sm"
        color-scheme="primary"
        icon="i-lucide-plus"
        @click="showCreateForm = true"
      >
        {{ t('INBOX_MGMT.WHATSAPP_TEMPLATE_MGMT.CREATE_BUTTON') }}
      </NextButton>
    </div>

    <!-- Total count -->
    <div v-if="templates.length" class="mt-3 text-xs text-n-slate-10">
      <!-- eslint-disable-next-line @intlify/vue-i18n/no-raw-text -->
      {{ `${templates.length} / ${totalCount}` }}
    </div>

    <!-- Create form dialog -->
    <WhatsAppTemplateCreateForm
      v-if="showCreateForm"
      :inbox="inbox"
      @close="showCreateForm = false"
      @created="handleTemplateCreated"
    />
  </div>
</template>
