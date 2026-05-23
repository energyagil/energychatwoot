import { defineStore } from 'pinia';
import PipelineAPI from 'dashboard/api/pipelines';
import camelcaseKeys from 'camelcase-keys';

export const usePipelinesStore = defineStore('pipelines', {
  state: () => ({
    records: [],
    currentPipeline: null,
    stages: [],
    opportunities: {},
    uiFlags: {
      fetchingList: false,
      fetchingBoard: false,
      creatingItem: false,
      updatingItem: false,
    },
  }),

  getters: {
    getPipelinesList: state => camelcaseKeys(state.records, { deep: true }),

    getCurrentPipeline: state =>
      state.currentPipeline
        ? camelcaseKeys(state.currentPipeline, { deep: true })
        : null,

    getStages: state => camelcaseKeys(state.stages, { deep: true }),

    getOpportunitiesByStage: state => stageId => {
      const opps = state.opportunities[stageId] || [];
      return camelcaseKeys(opps, { deep: true });
    },

    getAllOpportunities: state => {
      const all = Object.values(state.opportunities).flat();
      return camelcaseKeys(all, { deep: true });
    },

    getUIFlags: state => state.uiFlags,
  },

  actions: {
    setUIFlag(data) {
      this.uiFlags = { ...this.uiFlags, ...data };
    },

    async fetchPipelines() {
      this.setUIFlag({ fetchingList: true });
      try {
        const {
          data: { payload },
        } = await PipelineAPI.get();
        this.records = payload;
      } catch (error) {
        // silent
      } finally {
        this.setUIFlag({ fetchingList: false });
      }
    },

    async fetchBoard(pipelineId) {
      this.setUIFlag({ fetchingBoard: true });
      try {
        const [pipelineRes, oppsRes] = await Promise.all([
          PipelineAPI.show(pipelineId),
          PipelineAPI.getOpportunities(pipelineId),
        ]);
        this.currentPipeline = pipelineRes.data;
        this.stages = pipelineRes.data.stages || [];

        // Group opportunities by stage_id
        const grouped = {};
        this.stages.forEach(s => {
          grouped[s.id] = [];
        });
        (oppsRes.data.payload || []).forEach(opp => {
          const sid = opp.pipeline_stage_id;
          if (!grouped[sid]) grouped[sid] = [];
          grouped[sid].push(opp);
        });
        // Sort by position within each stage
        Object.keys(grouped).forEach(sid => {
          grouped[sid].sort((a, b) => a.position - b.position);
        });
        this.opportunities = grouped;
      } catch (error) {
        // silent
      } finally {
        this.setUIFlag({ fetchingBoard: false });
      }
    },

    async createPipeline(data) {
      this.setUIFlag({ creatingItem: true });
      try {
        const { data: pipeline } = await PipelineAPI.create(data);
        this.records.push(pipeline);
        return pipeline;
      } finally {
        this.setUIFlag({ creatingItem: false });
      }
    },

    async updatePipeline(id, data) {
      this.setUIFlag({ updatingItem: true });
      try {
        const { data: pipeline } = await PipelineAPI.update(id, data);
        const idx = this.records.findIndex(r => r.id === pipeline.id);
        if (idx !== -1) this.records[idx] = pipeline;
        if (this.currentPipeline?.id === pipeline.id) {
          this.currentPipeline = pipeline;
          this.stages = pipeline.stages || [];
        }
        return pipeline;
      } finally {
        this.setUIFlag({ updatingItem: false });
      }
    },

    async deletePipeline(id) {
      await PipelineAPI.delete(id);
      this.records = this.records.filter(r => r.id !== id);
    },

    async createOpportunity(pipelineId, data) {
      const { data: opp } = await PipelineAPI.createOpportunity(
        pipelineId,
        data
      );
      const sid = opp.pipeline_stage_id;
      if (!this.opportunities[sid]) this.opportunities[sid] = [];
      this.opportunities[sid].push(opp);
      return opp;
    },

    async updateOpportunity(pipelineId, oppId, data) {
      const { data: opp } = await PipelineAPI.updateOpportunity(
        pipelineId,
        oppId,
        data
      );
      const sid = opp.pipeline_stage_id;
      Object.keys(this.opportunities).forEach(key => {
        this.opportunities[key] = this.opportunities[key].filter(
          o => o.id !== opp.id
        );
      });
      if (!this.opportunities[sid]) this.opportunities[sid] = [];
      this.opportunities[sid].push(opp);
      this.opportunities[sid].sort((a, b) => a.position - b.position);
      return opp;
    },

    async deleteOpportunity(pipelineId, oppId) {
      await PipelineAPI.deleteOpportunity(pipelineId, oppId);
      Object.keys(this.opportunities).forEach(key => {
        this.opportunities[key] = this.opportunities[key].filter(
          o => o.id !== oppId
        );
      });
    },

    async moveOpportunity(pipelineId, oppId, { pipeline_stage_id, position }) {
      // Optimistic: move in local state first
      let movedOpp = null;
      Object.keys(this.opportunities).forEach(key => {
        const idx = this.opportunities[key].findIndex(o => o.id === oppId);
        if (idx !== -1) {
          movedOpp = { ...this.opportunities[key][idx] };
          this.opportunities[key].splice(idx, 1);
        }
      });
      if (movedOpp) {
        movedOpp.pipeline_stage_id = pipeline_stage_id;
        movedOpp.position = position;
        if (!this.opportunities[pipeline_stage_id]) {
          this.opportunities[pipeline_stage_id] = [];
        }
        this.opportunities[pipeline_stage_id].splice(position, 0, movedOpp);
      }

      try {
        await PipelineAPI.moveOpportunity(pipelineId, oppId, {
          pipeline_stage_id,
          position,
        });
      } catch (error) {
        // Revert on failure by re-fetching
        await this.fetchBoard(pipelineId);
      }
    },
  },
});
