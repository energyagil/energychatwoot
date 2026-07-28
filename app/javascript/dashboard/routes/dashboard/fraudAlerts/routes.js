import { frontendURL } from '../../../helper/URLHelper';
import FraudAlertsIndex from './pages/FraudAlertsIndex.vue';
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
    path: frontendURL('accounts/:accountId/fraud-alerts'),
    component: FraudAlertsIndex,
    meta: commonMeta,
    children: [
      {
        path: '',
        name: 'fraud_alerts_index',
        component: FraudAlertsIndex,
        meta: commonMeta,
      },
    ],
  },
];
