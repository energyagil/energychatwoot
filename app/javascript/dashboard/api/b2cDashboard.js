/* global axios */
import ApiClient from './ApiClient';

class B2cDashboardAPI extends ApiClient {
  constructor() {
    super('b2c_dashboard', { accountScoped: true });
  }

  get({ startDate, endDate, station } = {}) {
    const params = {};
    if (startDate) params.start_date = startDate;
    if (endDate) params.end_date = endDate;
    if (station) params.station = station;
    return axios.get(this.url, { params });
  }
}

export default new B2cDashboardAPI();
