/* global axios */
import ApiClient from './ApiClient';

class EnergyFraudAlertAPI extends ApiClient {
  constructor() {
    super('energy_fraud_alerts', { accountScoped: true });
  }

  get(params = {}) {
    const { page = 1, estatus = null, severidad = null } = params;
    let requestURL = `${this.url}?page=${page}`;
    if (estatus) requestURL += `&estatus=${estatus}`;
    if (severidad) requestURL += `&severidad=${severidad}`;
    return axios.get(requestURL);
  }

  updateStatus(id, estatus) {
    return axios.patch(`${this.url}/${id}`, { estatus });
  }
}

export default new EnergyFraudAlertAPI();
