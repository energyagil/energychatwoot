import CompanyAPI from 'dashboard/api/companies';
import { createStore } from 'dashboard/store/storeFactory';
import { throwErrorMessage } from 'dashboard/store/utils/api';
import camelcaseKeys from 'camelcase-keys';

export const useCompaniesStore = createStore({
  name: 'companies',
  type: 'pinia',
  API: CompanyAPI,
  state: () => ({
    companyStats: {},
    companyContacts: [],
    companyContactsMeta: {},
    companyFinancials: null,
    companyMovements: [],
    companyMovementsMeta: {},
  }),
  getters: {
    getCompaniesList: state => {
      return camelcaseKeys(state.records, { deep: true });
    },
    getCompanyById: state => id => {
      const record = state.records.find(r => r.id === Number(id));
      return record ? camelcaseKeys(record, { deep: true }) : null;
    },
    getCompanyStats: state => camelcaseKeys(state.companyStats, { deep: true }),
    getCompanyContacts: state =>
      camelcaseKeys(state.companyContacts, { deep: true }),
    getCompanyContactsMeta: state =>
      camelcaseKeys(state.companyContactsMeta, { deep: true }),
    getCompanyFinancials: state =>
      state.companyFinancials
        ? camelcaseKeys(state.companyFinancials, { deep: true })
        : null,
    getCompanyMovements: state =>
      camelcaseKeys(state.companyMovements, { deep: true }),
    getCompanyMovementsMeta: state =>
      camelcaseKeys(state.companyMovementsMeta, { deep: true }),
  },
  actions: () => ({
    async search({ search, page, sort, semaforo = null }) {
      this.setUIFlag({ fetchingList: true });
      try {
        const {
          data: { payload, meta },
        } = await CompanyAPI.search(search, page, sort, semaforo);
        this.records = payload;
        this.setMeta(meta);
      } catch (error) {
        throwErrorMessage(error);
      } finally {
        this.setUIFlag({ fetchingList: false });
      }
    },

    async fetchStats(companyId) {
      try {
        const { data } = await CompanyAPI.getStats(companyId);
        this.companyStats = data;
      } catch (error) {
        throwErrorMessage(error);
      }
    },

    async fetchContacts(companyId, page = 1) {
      this.setUIFlag({ fetchingItem: true });
      try {
        const {
          data: { payload, meta },
        } = await CompanyAPI.getContacts(companyId, page);
        this.companyContacts = payload;
        this.companyContactsMeta = meta;
      } catch (error) {
        throwErrorMessage(error);
      } finally {
        this.setUIFlag({ fetchingItem: false });
      }
    },

    async fetchFinancials(companyId) {
      try {
        const { data } = await CompanyAPI.getFinancials(companyId);
        this.companyFinancials = data;
      } catch (error) {
        throwErrorMessage(error);
      }
    },

    async fetchMovements(companyId, page = 1, tipo = null) {
      try {
        const {
          data: { movements, meta },
        } = await CompanyAPI.getMovements(companyId, page, tipo);
        this.companyMovements = movements;
        this.companyMovementsMeta = meta;
      } catch (error) {
        throwErrorMessage(error);
      }
    },
  }),
});
