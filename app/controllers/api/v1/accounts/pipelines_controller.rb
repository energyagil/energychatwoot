class Api::V1::Accounts::PipelinesController < Api::V1::Accounts::BaseController
  before_action :fetch_pipeline, only: [:show, :update, :destroy, :stats]

  def index
    @pipelines = Current.account.pipelines
                        .includes(:pipeline_stages)
                        .order(:name)
  end

  def show; end

  def create
    @pipeline = Current.account.pipelines.build(pipeline_params)
    @pipeline.save!
    render :show
  end

  def update
    @pipeline.update!(pipeline_params)
    render :show
  end

  def destroy
    @pipeline.destroy!
    head :ok
  end

  def stats
    opps = filter_by_date(@pipeline.pipeline_opportunities)

    render json: build_stats(opps)
  end

  def agent_summary
    pipeline_ids = Current.account.pipelines.pluck(:id)
    opps = PipelineOpportunity.where(pipeline_id: pipeline_ids).where.not(assignee_id: nil)

    opp_counts = opps.group(:assignee_id).count
    opp_values = opps.group(:assignee_id).sum(:value).transform_values(&:to_f)
    won_counts = opps.where(status: :cliente).group(:assignee_id).count
    overdue = opps.where('next_action_date < ?', Date.today)
                  .where.not(next_action_date: nil)
                  .group(:assignee_id).count
    activity_counts = PipelineActivity.joins(:pipeline_opportunity)
                                      .where(pipeline_opportunities: { pipeline_id: pipeline_ids })
                                      .where.not(pipeline_opportunities: { assignee_id: nil })
                                      .group('pipeline_opportunities.assignee_id').count

    agent_ids = (opp_counts.keys + opp_values.keys).uniq
    result = agent_ids.map do |aid|
      {
        assignee_id: aid,
        opportunities_count: opp_counts[aid] || 0,
        total_value: opp_values[aid] || 0.0,
        won_count: won_counts[aid] || 0,
        activities_count: activity_counts[aid] || 0,
        overdue_count: overdue[aid] || 0
      }
    end

    render json: result
  end

  def channel_report
    account = Current.account
    convs = account.conversations.includes(:inbox, :assignee, :contact)
    convs = convs.where('conversations.created_at >= ?', parsed_start_date.beginning_of_day) if parsed_start_date
    convs = convs.where('conversations.created_at <= ?', parsed_end_date.end_of_day) if parsed_end_date

    render json: build_channel_report(account, convs)
  end

  def stats_all
    pipelines = Current.account.pipelines.includes(:pipeline_stages)
    opps = filter_by_date(PipelineOpportunity.where(pipeline: pipelines))

    pipeline_summaries = pipelines.map do |p|
      p_opps = opps.where(pipeline_id: p.id)
      {
        id: p.id,
        name: p.name,
        total_count: p_opps.count,
        total_value: p_opps.sum(:value).to_f
      }
    end

    result = build_stats(opps)
    result[:pipelines] = pipeline_summaries
    result[:date_range] = { start_date: parsed_start_date&.iso8601, end_date: parsed_end_date&.iso8601 }
    render json: result
  end

  private

  def parsed_start_date
    @parsed_start_date ||= Date.parse(params[:start_date]) if params[:start_date].present?
  rescue Date::Error
    nil
  end

  def parsed_end_date
    @parsed_end_date ||= Date.parse(params[:end_date]) if params[:end_date].present?
  rescue Date::Error
    nil
  end

  def filter_by_date(scope)
    scope = scope.where('pipeline_opportunities.created_at >= ?', parsed_start_date.beginning_of_day) if parsed_start_date
    scope = scope.where('pipeline_opportunities.created_at <= ?', parsed_end_date.end_of_day) if parsed_end_date
    scope
  end

  def build_stats(opps)
    {
      total_count: opps.count,
      total_value: opps.sum(:value).to_f,
      status_distribution: opps.group(:status).count,
      status_values: opps.group(:status).sum(:value).transform_values(&:to_f),
      priority_distribution: opps.group(:priority).count,
      stage_distribution: opps.joins(:pipeline_stage)
                              .group('pipeline_stages.name')
                              .count,
      stage_values: opps.joins(:pipeline_stage)
                        .group('pipeline_stages.name')
                        .sum(:value)
                        .transform_values(&:to_f),
      activity_totals: PipelineActivity.where(pipeline_opportunity: opps)
                                       .group(:activity_type)
                                       .count,
      overdue_count: opps.where('next_action_date < ?', Date.today)
                         .where.not(next_action_date: nil)
                         .count
    }
  end

  def build_channel_report(account, convs)
    # 1) Per-channel summary
    inbox_ids = convs.distinct.pluck(:inbox_id)
    inboxes = account.inboxes.where(id: inbox_ids).index_by(&:id)

    channels = inboxes.values.group_by(&:channel_type).map do |channel_type, inbxs|
      inbox_id_set = inbxs.map(&:id)
      ch_convs = convs.where(inbox_id: inbox_id_set)
      ch_msgs = Message.unscoped.where(conversation_id: ch_convs.select(:id))

      {
        channel_type: channel_type,
        name: inbxs.map(&:name).join(', '),
        conversations_count: ch_convs.count,
        incoming_messages: ch_msgs.where(message_type: :incoming).count,
        outgoing_messages: ch_msgs.where(message_type: :outgoing).count,
        resolutions_count: ch_convs.where(status: :resolved).count
      }
    end

    # 2) Channel × Pipeline stage matrix
    # Links: conversation→contact→pipeline_opportunities→pipeline_stage
    matrix = {}
    if account.pipelines.any?
      rows = ActiveRecord::Base.connection.execute(<<~SQL.squish)
        SELECT i.channel_type, ps.name AS stage_name, COUNT(DISTINCT c.id) AS cnt
        FROM conversations conv
        JOIN inboxes i ON conv.inbox_id = i.id
        JOIN contacts c ON conv.contact_id = c.id
        JOIN pipeline_opportunities po ON po.contact_id = c.id
        JOIN pipeline_stages ps ON po.pipeline_stage_id = ps.id
        WHERE conv.account_id = #{account.id}
        GROUP BY i.channel_type, ps.name
      SQL
      rows.each do |row|
        matrix[row['channel_type']] ||= {}
        matrix[row['channel_type']][row['stage_name']] = row['cnt'].to_i
      end
    end

    # 3) Agent × Channel breakdown
    agent_channel = convs.where.not(assignee_id: nil)
                         .joins(:inbox)
                         .group('conversations.assignee_id', 'inboxes.channel_type')
                         .count
    agent_msgs = Message.unscoped.joins(conversation: :inbox)
                        .where(conversations: { id: convs.where.not(assignee_id: nil).select(:id) })
                        .where(message_type: [:incoming, :outgoing])
                        .group('conversations.assignee_id', 'inboxes.channel_type')
                        .count
    agent_resolved = convs.where.not(assignee_id: nil)
                          .where(status: :resolved)
                          .joins(:inbox)
                          .group('conversations.assignee_id', 'inboxes.channel_type')
                          .count

    agent_ids = agent_channel.keys.map(&:first).uniq
    agents_map = User.where(id: agent_ids).index_by(&:id)

    agent_breakdown = agent_channel.map do |(aid, ch_type), count|
      {
        agent_id: aid,
        agent_name: agents_map[aid]&.name || "Agent ##{aid}",
        channel_type: ch_type,
        conversations_count: count,
        messages_count: agent_msgs[[aid, ch_type]] || 0,
        resolutions_count: agent_resolved[[aid, ch_type]] || 0
      }
    end.sort_by { |r| [-r[:conversations_count]] }

    # 4) Channel timeseries (weekly buckets)
    ts_data = convs.joins(:inbox)
                   .group('inboxes.channel_type')
                   .group("DATE_TRUNC('week', conversations.created_at)")
                   .count
    timeseries = {}
    ts_data.each do |(ch_type, week), count|
      timeseries[ch_type] ||= []
      timeseries[ch_type] << { timestamp: week.to_i, count: count }
    end
    timeseries.each_value { |v| v.sort_by! { |e| e[:timestamp] } }

    {
      channels: channels,
      channel_stage_matrix: matrix,
      agent_channel_breakdown: agent_breakdown,
      channel_timeseries: timeseries
    }
  end

  def fetch_pipeline
    @pipeline = Current.account.pipelines.find(params[:id])
  end

  def pipeline_params
    params.require(:pipeline).permit(
      :name, :description,
      pipeline_stages_attributes: [:id, :name, :position, :_destroy]
    )
  end
end
