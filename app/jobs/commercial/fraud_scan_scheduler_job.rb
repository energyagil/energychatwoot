class Commercial::FraudScanSchedulerJob < ApplicationJob
  queue_as :scheduled_jobs

  def perform
    Account.find_each(batch_size: 100) do |account|
      Commercial::AccountFraudScanJob.perform_later(account_id: account.id)
    end
  end
end
