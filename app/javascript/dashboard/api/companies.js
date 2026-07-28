/* global axios */
import ApiClient from './ApiClient';

export const buildCompanyParams = (page, sort) => {
  let params = `page=${page}`;
  if (sort) {
    params = `${params}&sort=${sort}`;
  }
  return params;
};

export const buildSearchParams = (query, page, sort) => {
  let params = `q=${encodeURIComponent(query)}&page=${page}`;
  if (sort) {
    params = `${params}&sort=${sort}`;
  }
  return params;
};

class CompanyAPI extends ApiClient {
  constructor() {
    super('companies', { accountScoped: true });
  }

  get(params = {}) {
    const { page = 1, sort = 'name', semaforo = null } = params;
    let requestURL = `${this.url}?${buildCompanyParams(page, sort)}`;
    if (semaforo) {
      requestURL = `${requestURL}&semaforo=${semaforo}`;
    }
    return axios.get(requestURL);
  }

  search(query = '', page = 1, sort = 'name', semaforo = null) {
    let requestURL = `${this.url}/search?${buildSearchParams(query, page, sort)}`;
    if (semaforo) {
      requestURL = `${requestURL}&semaforo=${semaforo}`;
    }
    return axios.get(requestURL);
  }

  getContacts(companyId, page = 1) {
    return axios.get(`${this.url}/${companyId}/contacts?page=${page}`);
  }

  getStats(companyId) {
    return axios.get(`${this.url}/${companyId}/stats`);
  }

  getFinancials(companyId) {
    return axios.get(`${this.url}/${companyId}/financials`);
  }

  getMovements(companyId, page = 1, tipo = null) {
    let requestURL = `${this.url}/${companyId}/movements?page=${page}`;
    if (tipo) {
      requestURL = `${requestURL}&tipo=${tipo}`;
    }
    return axios.get(requestURL);
  }
}

export default new CompanyAPI();
