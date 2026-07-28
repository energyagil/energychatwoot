class CompanyPolicy < ApplicationPolicy
  def index?
    true
  end

  def search?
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

  def contacts?
    true
  end

  def stats?
    true
  end

  def financials?
    true
  end

  def movements?
    true
  end
end
