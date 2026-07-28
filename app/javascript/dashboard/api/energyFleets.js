/* global axios */
import ApiClient from './ApiClient';

class EnergyFleetAPI extends ApiClient {
  constructor() {
    super('energy_fleets', { accountScoped: true });
  }

  get(page = 1) {
    return axios.get(`${this.url}?page=${page}`);
  }

  getDashboard() {
    return axios.get(`${this.url}/dashboard`);
  }

  show(id) {
    return axios.get(`${this.url}/${id}`);
  }

  getFinancials(id) {
    return axios.get(`${this.url}/${id}/financials`);
  }

  getMovements(id, page = 1) {
    return axios.get(`${this.url}/${id}/movements?page=${page}`);
  }

  getMembers(id, page = 1) {
    return axios.get(`${this.url}/${id}/members?page=${page}`);
  }
}

export default new EnergyFleetAPI();
