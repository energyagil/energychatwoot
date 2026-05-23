class Api::V1::Accounts::PipelineOpportunitiesController < Api::V1::Accounts::EnterpriseAccountsController
  before_action :check_authorization
  before_action :fetch_pipeline
  before_action :fetch_opportunity, only: [:show, :update, :destroy, :move]

  def index
    @opportunities = @pipeline.pipeline_opportunities
                              .includes(:contact, :company, :assignee, :pipeline_stage, :pipeline_activities)
                              .order(:position)
  end

  def show; end

  def create
    @opportunity = @pipeline.pipeline_opportunities.build(opportunity_params)
    @opportunity.account = Current.account
    max_pos = @pipeline.pipeline_opportunities
                       .where(pipeline_stage_id: @opportunity.pipeline_stage_id)
                       .maximum(:position) || -1
    @opportunity.position = max_pos + 1
    @opportunity.save!
    render :show, status: :created
  end

  def update
    @opportunity.update!(opportunity_params)
    render :show
  end

  def destroy
    @opportunity.destroy!
    head :ok
  end

  def move
    new_stage_id = params[:pipeline_stage_id]
    new_position = params[:position].to_i

    ActiveRecord::Base.transaction do
      @opportunity.update!(
        pipeline_stage_id: new_stage_id,
        position: new_position
      )
      @pipeline.pipeline_opportunities
               .where(pipeline_stage_id: new_stage_id)
               .where.not(id: @opportunity.id)
               .where('position >= ?', new_position)
               .update_all('position = position + 1')
    end

    render :show
  end

  private

  def check_authorization
    authorize(PipelineOpportunity)
  end

  def fetch_pipeline
    @pipeline = Current.account.pipelines.find(params[:pipeline_id])
  end

  def fetch_opportunity
    @opportunity = @pipeline.pipeline_opportunities.find(params[:id])
  end

  def opportunity_params
    params.require(:opportunity).permit(
      :name, :value, :pipeline_stage_id, :contact_id, :company_id, :assignee_id,
      :status, :priority, :next_action, :next_action_date,
      custom_attributes: [:tipo_de_negocio, :ubicacion, :litros_mensuales, :unidades, :empresa_actual, :estaciones_interes]
    )
  end
end
