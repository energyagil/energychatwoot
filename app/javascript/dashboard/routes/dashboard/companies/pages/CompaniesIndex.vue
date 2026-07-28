<script setup>
import { ref, computed, onMounted, reactive } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { useI18n } from 'vue-i18n';
import { useUISettings } from 'dashboard/composables/useUISettings';
import { debounce } from '@chatwoot/utils';
import { useCompaniesStore } from 'dashboard/stores/companies';

import CompaniesListLayout from 'dashboard/components-next/Companies/CompaniesListLayout.vue';
import CompaniesCard from 'dashboard/components-next/Companies/CompaniesCard/CompaniesCard.vue';
import CompanyFormDialog from 'dashboard/components-next/Companies/CompanyFormDialog.vue';
import { SEMAFORO_OPTIONS } from 'dashboard/components-next/Companies/commercialConstants';

const DEFAULT_SORT_FIELD = 'name';
const DEBOUNCE_DELAY = 300;

const companiesStore = useCompaniesStore();

const route = useRoute();
const router = useRouter();
const { t } = useI18n();

const { updateUISettings, uiSettings } = useUISettings();

const companies = computed(() => companiesStore.getCompaniesList);
const meta = computed(() => companiesStore.getMeta);
const uiFlags = computed(() => companiesStore.getUIFlags);

const searchQuery = computed(() => route.query?.search || '');
const searchValue = ref(searchQuery.value);
const pageNumber = computed(() => Number(route.query?.page) || 1);
const selectedSemaforo = ref(null);

const parseSortSettings = (sortString = '') => {
  const hasDescending = sortString.startsWith('-');
  const sortField = hasDescending ? sortString.slice(1) : sortString;
  return {
    sort: sortField || DEFAULT_SORT_FIELD,
    order: hasDescending ? '-' : '',
  };
};

const { companies_sort_by: companySortBy = DEFAULT_SORT_FIELD } =
  uiSettings.value ?? {};
const { sort: initialSort, order: initialOrder } =
  parseSortSettings(companySortBy);

const sortState = reactive({
  activeSort: initialSort,
  activeOrdering: initialOrder,
});

const activeSort = computed(() => sortState.activeSort);
const activeOrdering = computed(() => sortState.activeOrdering);

const isFetchingList = computed(() => uiFlags.value.fetchingList);

const buildSortAttr = () =>
  `${sortState.activeOrdering}${sortState.activeSort}`;

const sortParam = computed(() => buildSortAttr());

const updateURLParams = (page, search = '', sort = '') => {
  const query = {
    ...route.query,
    page: page.toString(),
  };

  if (search) {
    query.search = search;
  } else {
    delete query.search;
  }

  if (sort) {
    query.sort = sort;
  } else {
    delete query.sort;
  }

  router.replace({ query });
};

const fetchCompanies = async (page, search, sort) => {
  const currentPage = page ?? pageNumber.value;
  const currentSearch = search ?? searchQuery.value;
  const currentSort = sort ?? sortParam.value;

  // Only update URL if arguments were explicitly provided
  if (page !== undefined || search !== undefined || sort !== undefined) {
    updateURLParams(currentPage, currentSearch, currentSort);
  }

  const currentSemaforo = selectedSemaforo.value;

  if (currentSearch) {
    await companiesStore.search({
      search: currentSearch,
      page: currentPage,
      sort: currentSort,
      semaforo: currentSemaforo,
    });
  } else {
    await companiesStore.get({
      page: currentPage,
      sort: currentSort,
      semaforo: currentSemaforo,
    });
  }
};

const onSemaforoFilter = value => {
  selectedSemaforo.value = selectedSemaforo.value === value ? null : value;
  fetchCompanies(1, searchValue.value, sortParam.value);
};

const onSearch = debounce(query => {
  searchValue.value = query;
  fetchCompanies(1, query, sortParam.value);
}, DEBOUNCE_DELAY);

const onPageChange = page => {
  fetchCompanies(page, searchValue.value, sortParam.value);
};

const handleSort = async ({ sort, order }) => {
  Object.assign(sortState, { activeSort: sort, activeOrdering: order });

  await updateUISettings({
    companies_sort_by: buildSortAttr(),
  });

  fetchCompanies(1, searchValue.value, buildSortAttr());
};

const createDialogRef = ref(null);

const openCreateDialog = () => {
  createDialogRef.value?.open();
};

const onCompanyCreated = () => {
  fetchCompanies(1, '', sortParam.value);
};

const handleShowCompany = companyId => {
  router.push({
    name: 'companies_dashboard_detail',
    params: { companyId },
  });
};

onMounted(() => {
  searchValue.value = searchQuery.value;
  fetchCompanies();
});
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <CompaniesListLayout
    :search-value="searchValue"
    :header-title="t('COMPANIES.HEADER')"
    :current-page="pageNumber"
    :total-items="Number(meta.totalCount || 0)"
    :active-sort="activeSort"
    :active-ordering="activeOrdering"
    :is-fetching-list="isFetchingList"
    :show-pagination-footer="!!companies.length"
    @update:current-page="onPageChange"
    @update:sort="handleSort"
    @search="onSearch"
    @create-company="openCreateDialog"
  >
    <div class="flex flex-wrap items-center gap-2 mb-4">
      <span class="text-xs font-medium text-n-slate-11">Semáforo:</span>
      <button
        class="px-2.5 py-1 text-xs rounded-full border transition-colors"
        :class="
          selectedSemaforo === null
            ? 'border-n-strong bg-n-alpha-2 text-n-slate-12'
            : 'border-n-weak text-n-slate-11 hover:bg-n-alpha-2'
        "
        @click="onSemaforoFilter(null)"
      >
        Todos
      </button>
      <button
        v-for="opt in SEMAFORO_OPTIONS"
        :key="opt.value"
        class="inline-flex items-center gap-1.5 px-2.5 py-1 text-xs rounded-full border transition-colors"
        :class="
          selectedSemaforo === opt.value
            ? 'border-n-strong bg-n-alpha-2'
            : 'border-n-weak hover:bg-n-alpha-2'
        "
        @click="onSemaforoFilter(opt.value)"
      >
        <span class="rounded-full size-2" :class="opt.dotClass" />
        <span
          :class="
            selectedSemaforo === opt.value ? opt.textClass : 'text-n-slate-11'
          "
        >
          {{ opt.label }}
        </span>
      </button>
    </div>

    <div v-if="isFetchingList" class="flex items-center justify-center p-8">
      <span class="text-n-slate-11 text-base">{{
        t('COMPANIES.LOADING')
      }}</span>
    </div>
    <div
      v-else-if="companies.length === 0"
      class="flex items-center justify-center p-8"
    >
      <span class="text-n-slate-11 text-base">{{
        t('COMPANIES.EMPTY_STATE.TITLE')
      }}</span>
    </div>
    <div v-else class="flex flex-col gap-4">
      <CompaniesCard
        v-for="company in companies"
        :id="company.id"
        :key="company.id"
        :name="company.name"
        :domain="company.domain"
        :contacts-count="company.contactsCount || 0"
        :description="company.description"
        :avatar-url="company.avatarUrl"
        :updated-at="company.updatedAt"
        :financial="company.financial"
        @show-company="handleShowCompany"
      />
    </div>
  </CompaniesListLayout>

  <CompanyFormDialog ref="createDialogRef" @success="onCompanyCreated" />
</template>
