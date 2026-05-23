/* global axios */
import ApiClient from './ApiClient';

class PipelineAPI extends ApiClient {
  constructor() {
    super('pipelines', { accountScoped: true });
  }

  // Stats
  getStats(pipelineId, { startDate, endDate } = {}) {
    const params = {};
    if (startDate) params.start_date = startDate;
    if (endDate) params.end_date = endDate;
    return axios.get(`${this.url}/${pipelineId}/stats`, { params });
  }

  getAgentSummary() {
    return axios.get(`${this.url}/agent_summary`);
  }

  getStatsAll({ startDate, endDate } = {}) {
    const params = {};
    if (startDate) params.start_date = startDate;
    if (endDate) params.end_date = endDate;
    return axios.get(`${this.url}/stats_all`, { params });
  }

  getChannelReport({ startDate, endDate } = {}) {
    const params = {};
    if (startDate) params.start_date = startDate;
    if (endDate) params.end_date = endDate;
    return axios.get(`${this.url}/channel_report`, { params });
  }

  // Stages
  getStages(pipelineId) {
    return axios.get(`${this.url}/${pipelineId}/stages`);
  }

  createStage(pipelineId, data) {
    return axios.post(`${this.url}/${pipelineId}/stages`, data);
  }

  updateStage(pipelineId, stageId, data) {
    return axios.patch(`${this.url}/${pipelineId}/stages/${stageId}`, data);
  }

  deleteStage(pipelineId, stageId) {
    return axios.delete(`${this.url}/${pipelineId}/stages/${stageId}`);
  }

  reorderStages(pipelineId, stageIds) {
    return axios.post(`${this.url}/${pipelineId}/stages/reorder`, {
      stage_ids: stageIds,
    });
  }

  // Opportunities
  getOpportunities(pipelineId) {
    return axios.get(`${this.url}/${pipelineId}/opportunities`);
  }

  showOpportunity(pipelineId, opportunityId) {
    return axios.get(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}`
    );
  }

  createOpportunity(pipelineId, data) {
    return axios.post(`${this.url}/${pipelineId}/opportunities`, data);
  }

  updateOpportunity(pipelineId, opportunityId, data) {
    return axios.patch(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}`,
      data
    );
  }

  deleteOpportunity(pipelineId, opportunityId) {
    return axios.delete(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}`
    );
  }

  moveOpportunity(pipelineId, opportunityId, { pipeline_stage_id, position }) {
    return axios.post(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}/move`,
      {
        pipeline_stage_id,
        position,
      }
    );
  }

  // Notes
  getNotes(pipelineId, opportunityId) {
    return axios.get(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}/notes`
    );
  }

  createNote(pipelineId, opportunityId, content) {
    return axios.post(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}/notes`,
      {
        note: { content },
      }
    );
  }

  deleteNote(pipelineId, opportunityId, noteId) {
    return axios.delete(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}/notes/${noteId}`
    );
  }

  // Activities
  getActivities(pipelineId, opportunityId) {
    return axios.get(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}/activities`
    );
  }

  createActivity(pipelineId, opportunityId, data) {
    return axios.post(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}/activities`,
      {
        activity: data,
      }
    );
  }

  deleteActivity(pipelineId, opportunityId, activityId) {
    return axios.delete(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}/activities/${activityId}`
    );
  }

  getActivitySummary(pipelineId, opportunityId) {
    return axios.get(
      `${this.url}/${pipelineId}/opportunities/${opportunityId}/activities/summary`
    );
  }
}

export default new PipelineAPI();
