class Api::V1::Accounts::PipelineActivitiesController < Api::V1::Accounts::EnterpriseAccountsController
  before_action :check_authorization
  before_action :fetch_opportunity

  def index
    activities = @opportunity.pipeline_activities
                             .includes(:user)
                             .order(created_at: :desc)
    render json: { payload: activities.map { |a| activity_json(a) } }
  end

  def create
    @activity = @opportunity.pipeline_activities.build(activity_params)
    @activity.user = Current.user
    @activity.account = Current.account
    @activity.save!
    render json: activity_json(@activity), status: :created
  end

  def destroy
    activity = @opportunity.pipeline_activities.find(params[:id])
    activity.destroy!
    head :ok
  end

  def summary
    counts = @opportunity.pipeline_activities.group(:activity_type).count
    render json: counts
  end

  private

  def check_authorization
    authorize(Pipeline)
  end

  def fetch_opportunity
    pipeline = Current.account.pipelines.find(params[:pipeline_id])
    @opportunity = pipeline.pipeline_opportunities.find(params[:opportunity_id])
  end

  def activity_params
    params.require(:activity).permit(:activity_type, :note)
  end

  def activity_json(activity)
    {
      id: activity.id,
      activity_type: activity.activity_type,
      note: activity.note,
      user: { id: activity.user.id, name: activity.user.name },
      created_at: activity.created_at
    }
  end
end
