/* global axios */
import ApiClient from './ApiClient';

class EnergyClubAPI extends ApiClient {
  constructor() {
    super('energy_club_contacts', { accountScoped: true });
  }

  lookup(folio) {
    return axios.get(`${this.url}/lookup`, { params: { folio } });
  }

  complete(payload) {
    return axios.post(`${this.url}/complete`, payload);
  }

  merge(baseContactId, mergeeContactId) {
    return axios.post(`${this.url}/merge`, {
      base_contact_id: baseContactId,
      mergee_contact_id: mergeeContactId,
    });
  }
}

export default new EnergyClubAPI();
