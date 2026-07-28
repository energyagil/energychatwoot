# == Schema Information
#
# Table name: pipeline_activities
#
#  id                      :bigint           not null, primary key
#  activity_type           :integer          not null
#  note                    :text
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  account_id              :bigint           not null
#  pipeline_opportunity_id :bigint           not null
#  user_id                 :bigint           not null
#
# Indexes
#
#  index_pipeline_activities_on_account_id               (account_id)
#  index_pipeline_activities_on_activity_type            (activity_type)
#  index_pipeline_activities_on_pipeline_opportunity_id  (pipeline_opportunity_id)
#  index_pipeline_activities_on_user_id                  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (pipeline_opportunity_id => pipeline_opportunities.id)
#  fk_rails_...  (user_id => users.id)
#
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
