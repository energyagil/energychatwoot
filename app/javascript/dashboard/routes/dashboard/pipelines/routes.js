import { frontendURL } from '../../../helper/URLHelper';
import { INSTALLATION_TYPES } from 'dashboard/constants/installationTypes';

const PipelinesIndex = () => import('./pages/PipelinesIndex.vue');
const PipelineBoardView = () => import('./pages/PipelineBoardView.vue');
const PipelineDashboard = () => import('./pages/PipelineDashboard.vue');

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
    path: frontendURL('accounts/:accountId/pipelines'),
    component: PipelinesIndex,
    meta: commonMeta,
    children: [
      {
        path: '',
        name: 'pipelines_dashboard_index',
        component: PipelinesIndex,
        meta: commonMeta,
      },
    ],
  },
  // Unified enterprise dashboard — single view for all pipelines
  {
    path: frontendURL('accounts/:accountId/pipelines/dashboard'),
    name: 'pipelines_dashboard_enterprise',
    component: PipelineDashboard,
    meta: commonMeta,
  },
  {
    path: frontendURL('accounts/:accountId/pipelines/:pipelineId'),
    name: 'pipelines_board_view',
    component: PipelineBoardView,
    meta: commonMeta,
  },
];
