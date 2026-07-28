import { frontendURL } from '../../../helper/URLHelper';
import FleetsIndex from './pages/FleetsIndex.vue';
import FleetDetailView from './pages/FleetDetailView.vue';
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
    path: frontendURL('accounts/:accountId/fleets'),
    component: FleetsIndex,
    meta: commonMeta,
    children: [
      {
        path: '',
        name: 'fleets_dashboard_index',
        component: FleetsIndex,
        meta: commonMeta,
      },
    ],
  },
  {
    path: frontendURL('accounts/:accountId/fleets/:fleetId'),
    name: 'fleets_dashboard_detail',
    component: FleetDetailView,
    meta: commonMeta,
  },
];
