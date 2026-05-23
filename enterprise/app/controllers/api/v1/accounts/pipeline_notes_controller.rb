class Api::V1::Accounts::PipelineNotesController < Api::V1::Accounts::EnterpriseAccountsController
  before_action :check_authorization
  before_action :fetch_opportunity

  def index
    notes = @opportunity.pipeline_notes
                        .includes(:user)
                        .order(created_at: :desc)
    render json: { payload: notes.map { |n| note_json(n) } }
  end

  def create
    @note = @opportunity.pipeline_notes.build(note_params)
    @note.user = Current.user
    @note.save!
    render json: note_json(@note), status: :created
  end

  def destroy
    note = @opportunity.pipeline_notes.find(params[:id])
    note.destroy!
    head :ok
  end

  private

  def check_authorization
    authorize(Pipeline)
  end

  def fetch_opportunity
    pipeline = Current.account.pipelines.find(params[:pipeline_id])
    @opportunity = pipeline.pipeline_opportunities.find(params[:opportunity_id])
  end

  def note_params
    params.require(:note).permit(:content)
  end

  def note_json(note)
    {
      id: note.id,
      content: note.content,
      user: { id: note.user.id, name: note.user.name },
      created_at: note.created_at
    }
  end
end
