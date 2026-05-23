class Api::V1::Accounts::PipelineStagesController < Api::V1::Accounts::EnterpriseAccountsController
  before_action :check_authorization
  before_action :fetch_pipeline
  before_action :fetch_stage, only: [:update, :destroy]

  def index
    @stages = @pipeline.pipeline_stages.order(:position)
  end

  def create
    max_pos = @pipeline.pipeline_stages.maximum(:position) || -1
    @stage = @pipeline.pipeline_stages.build(stage_params)
    @stage.position = max_pos + 1 if @stage.position.zero?
    @stage.save!
    render json: stage_json(@stage), status: :created
  end

  def update
    @stage.update!(stage_params)
    render json: stage_json(@stage)
  end

  def destroy
    @stage.destroy!
    head :ok
  end

  def reorder
    stage_ids = params[:stage_ids]
    return head :bad_request unless stage_ids.is_a?(Array)

    ActiveRecord::Base.transaction do
      stage_ids.each_with_index do |id, index|
        @pipeline.pipeline_stages.find(id).update!(position: index)
      end
    end
    head :ok
  end

  private

  def check_authorization
    authorize(Pipeline)
  end

  def fetch_pipeline
    @pipeline = Current.account.pipelines.find(params[:pipeline_id])
  end

  def fetch_stage
    @stage = @pipeline.pipeline_stages.find(params[:id])
  end

  def stage_params
    params.require(:stage).permit(:name, :position)
  end

  def stage_json(stage)
    { id: stage.id, name: stage.name, position: stage.position }
  end
end
