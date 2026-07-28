<script setup>
import { computed, onMounted, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';
import { useCompaniesStore } from 'dashboard/stores/companies';
import { useAccount } from 'dashboard/composables/useAccount';

import Button from 'dashboard/components-next/button/Button.vue';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';
import Avatar from 'dashboard/components-next/avatar/Avatar.vue';
import CompanyStatsCards from 'dashboard/components-next/Companies/CompanyStatsCards.vue';
import CompanyContactsTable from 'dashboard/components-next/Companies/CompanyContactsTable.vue';
import CompanyFormDialog from 'dashboard/components-next/Companies/CompanyFormDialog.vue';
import ConfirmDeleteCompanyDialog from 'dashboard/components-next/Companies/ConfirmDeleteCompanyDialog.vue';
import CompanyContactFormDialog from 'dashboard/components-next/Companies/CompanyContactFormDialog.vue';
import SemaforoBadge from 'dashboard/components-next/Companies/SemaforoBadge.vue';
import CompanyFinancialPanel from 'dashboard/components-next/Companies/CompanyFinancialPanel.vue';
import CompanyHealthPanel from 'dashboard/components-next/Companies/CompanyHealthPanel.vue';
import CompanyStatementTable from 'dashboard/components-next/Companies/CompanyStatementTable.vue';
import CompanyConsumptionChart from 'dashboard/components-next/Companies/CompanyConsumptionChart.vue';
import ContactAPI from 'dashboard/api/contacts';
import { useAlert } from 'dashboard/composables';

const { t } = useI18n();

const route = useRoute();
const router = useRouter();
const companiesStore = useCompaniesStore();
const { accountId } = useAccount();

const isLoading = ref(true);
const contactsPage = ref(1);
const editDialogRef = ref(null);
const deleteDialogRef = ref(null);
const contactFormDialogRef = ref(null);
const editingContact = ref(null);

const companyId = computed(() => route.params.companyId);
const company = computed(() => companiesStore.getCompanyById(companyId.value));
const stats = computed(() => companiesStore.getCompanyStats);
const contacts = computed(() => companiesStore.getCompanyContacts);
const contactsMeta = computed(() => companiesStore.getCompanyContactsMeta);
const isFetchingContacts = computed(
  () => companiesStore.getUIFlags.fetchingItem
);
const overview = computed(() => companiesStore.getCompanyFinancials);
const movements = computed(() => companiesStore.getCompanyMovements);
const movementsMeta = computed(() => companiesStore.getCompanyMovementsMeta);
const movementsPage = ref(1);

const onMovementsPageChange = page => {
  movementsPage.value = page;
  companiesStore.fetchMovements(companyId.value, page);
};

const openEditDialog = () => editDialogRef.value?.open();
const openDeleteDialog = () => deleteDialogRef.value?.open();

const goBack = () => {
  router.push({
    name: 'companies_dashboard_index',
    query: { page: 1 },
  });
};

const goToContact = contactId => {
  router.push(`/app/accounts/${accountId.value}/contacts/${contactId}`);
};

const refreshContacts = () => {
  companiesStore.fetchContacts(companyId.value, contactsPage.value);
  companiesStore.fetchStats(companyId.value);
};

const onCompanyUpdated = () => {
  companiesStore.show(companyId.value);
};

const onCompanyDeleted = () => {
  goBack();
};

const openAddContact = () => {
  editingContact.value = null;
  contactFormDialogRef.value?.open();
};

const openEditContact = contact => {
  editingContact.value = contact;
  contactFormDialogRef.value?.open();
};

const deleteContact = async contact => {
  const message = t('COMPANIES.DETAIL.DELETE_CONFIRM', { name: contact.name });
  if (!window.confirm(message)) return;
  try {
    await ContactAPI.delete(contact.id);
    useAlert(t('COMPANIES.DETAIL.DELETE_SUCCESS'));
    refreshContacts();
  } catch {
    useAlert(t('COMPANIES.DETAIL.DELETE_ERROR'));
  }
};

const onContactSaved = () => {
  refreshContacts();
};

const onContactsPageChange = page => {
  contactsPage.value = page;
  companiesStore.fetchContacts(companyId.value, page);
};

const fetchData = async () => {
  isLoading.value = true;
  try {
    await companiesStore.show(companyId.value);
    await Promise.allSettled([
      companiesStore.fetchStats(companyId.value),
      companiesStore.fetchContacts(companyId.value, 1),
      companiesStore.fetchFinancials(companyId.value),
      companiesStore.fetchMovements(companyId.value, 1),
    ]);
  } finally {
    isLoading.value = false;
  }
};

onMounted(fetchData);
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div class="flex flex-col flex-1 h-full overflow-auto bg-n-surface-1">
    <!-- Loading -->
    <div
      v-if="isLoading"
      class="flex items-center justify-center flex-1 py-10 text-n-slate-11"
    >
      <Spinner />
    </div>

    <template v-else-if="company">
      <!-- Header -->
      <div class="sticky top-0 z-10 bg-n-surface-1 border-b border-n-strong">
        <div class="flex items-center justify-between px-6 py-4">
          <div class="flex items-center gap-4">
            <Button
              icon="i-lucide-arrow-left"
              variant="ghost"
              color="slate"
              size="sm"
              @click="goBack"
            />
            <Avatar
              :name="company.name"
              :src="company.avatarUrl"
              :size="48"
              rounded-full
            />
            <div>
              <h1 class="text-lg font-semibold text-n-slate-12">
                {{ company.name }}
              </h1>
              <div class="flex items-center gap-3 text-sm text-n-slate-11">
                <span v-if="company.domain" class="flex items-center gap-1">
                  <span class="i-lucide-globe size-3.5" />
                  {{ company.domain }}
                </span>
                <span v-if="company.description" class="truncate max-w-md">
                  {{ company.description }}
                </span>
              </div>
            </div>
            <SemaforoBadge v-if="overview" :value="overview.semaforo" />
          </div>
          <div class="flex items-center gap-2">
            <Button
              :label="$t('COMPANIES.EDIT')"
              icon="i-lucide-pencil"
              variant="faded"
              color="slate"
              size="sm"
              @click="openEditDialog"
            />
            <Button
              :label="$t('COMPANIES.DELETE')"
              icon="i-lucide-trash-2"
              variant="faded"
              color="ruby"
              size="sm"
              @click="openDeleteDialog"
            />
          </div>
        </div>
      </div>

      <!-- Panel comercial: salud, semaforo, financiero, estado de cuenta -->
      <div v-if="overview && overview.financial" class="px-6 pt-6 space-y-6">
        <div class="grid grid-cols-1 gap-6 lg:grid-cols-2">
          <CompanyHealthPanel
            :score="overview.healthScore"
            :factors="overview.healthFactors"
            :semaforo="overview.semaforo"
            :comportamiento="overview.comportamiento"
          />
          <CompanyConsumptionChart :data="overview.comparativoMensual || []" />
        </div>
        <CompanyFinancialPanel :financial="overview.financial" />
        <div>
          <h2 class="mb-3 text-base font-semibold text-n-slate-12">
            Estado de cuenta
          </h2>
          <CompanyStatementTable
            :movements="movements"
            :meta="movementsMeta"
            @page-change="onMovementsPageChange"
          />
        </div>
      </div>

      <!-- Stats Cards -->
      <div class="px-6 pt-6">
        <CompanyStatsCards :stats="stats" />
      </div>

      <!-- Contacts Table -->
      <div class="flex-1 px-6 py-6">
        <div class="flex items-center justify-between mb-4">
          <h2 class="text-base font-semibold text-n-slate-12">
            {{ $t('COMPANIES.COLLABORATORS') }}
          </h2>
          <div class="flex items-center gap-3">
            <span class="text-sm text-n-slate-11">
              {{ contactsMeta.totalCount || 0 }}
              {{ $t('COMPANIES.CONTACTS_LABEL') }}
            </span>
            <Button
              :label="$t('COMPANIES.ADD_COLLABORATOR')"
              icon="i-lucide-user-plus"
              variant="faded"
              color="blue"
              size="sm"
              @click="openAddContact"
            />
          </div>
        </div>
        <CompanyContactsTable
          :contacts="contacts"
          :is-loading="isFetchingContacts"
          :current-page="contactsPage"
          :total-count="Number(contactsMeta.totalCount || 0)"
          @page-change="onContactsPageChange"
          @show-contact="goToContact"
          @edit-contact="openEditContact"
          @delete-contact="deleteContact"
        />
      </div>
    </template>

    <!-- Not found -->
    <div v-else class="flex items-center justify-center flex-1 py-10">
      <p class="text-n-slate-11">{{ $t('COMPANIES.NOT_FOUND') }}</p>
    </div>

    <CompanyFormDialog
      ref="editDialogRef"
      :company="company"
      @success="onCompanyUpdated"
    />
    <ConfirmDeleteCompanyDialog
      ref="deleteDialogRef"
      :company="company"
      @success="onCompanyDeleted"
    />
    <CompanyContactFormDialog
      ref="contactFormDialogRef"
      :company-id="companyId"
      :contact="editingContact"
      @success="onContactSaved"
    />
  </div>
</template>
