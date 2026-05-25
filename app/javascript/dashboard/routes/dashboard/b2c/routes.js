import { frontendURL } from '../../../helper/URLHelper';
import { INSTALLATION_TYPES } from 'dashboard/constants/installationTypes';

const B2cDashboard = () => import('./pages/B2cDashboard.vue');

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
    path: frontendURL('accounts/:accountId/b2c/dashboard'),
    name: 'b2c_dashboard',
    component: B2cDashboard,
    meta: commonMeta,
  },
];
