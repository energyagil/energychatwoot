class PipelineActivity < ApplicationRecord
  belongs_to :account
  belongs_to :pipeline_opportunity
  belongs_to :user

  enum activity_type: {
    call: 0,
    visit: 1,
    info_sent: 2,
    meeting: 3
  }

  validates :activity_type, presence: true
end
