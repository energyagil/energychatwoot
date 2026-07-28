import { frontendURL } from '../../../helper/URLHelper';
import EnergyClubIndex from './pages/EnergyClubIndex.vue';
import { INSTALLATION_TYPES } from 'dashboard/constants/installationTypes';

const commonMeta = {
  permissions: ['administrator', 'agent'],
  installationTypes: [
    INSTALLATION_TYPES.CLOUD,
    INSTALLATION_TYPES.ENTERPRISE,
    INSTALLATION_TYPES.COMMUNITY,
  ],
};

export const routes = [
  {
    path: frontendURL('accounts/:accountId/energy-club'),
    component: EnergyClubIndex,
    meta: commonMeta,
    children: [
      {
        path: '',
        name: 'energy_club_index',
        component: EnergyClubIndex,
        meta: commonMeta,
      },
    ],
  },
];
