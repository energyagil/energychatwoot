class PipelinePolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def create?
    true
  end

  def update?
    true
  end

  def destroy?
    @account_user.administrator?
  end

  def reorder?
    true
  end

  def stats?
    true
  end

  def stats_all?
    true
  end

  def agent_summary?
    true
  end

  def channel_report?
    true
  end
end
