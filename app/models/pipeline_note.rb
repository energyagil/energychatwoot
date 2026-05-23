# == Schema Information
#
# Table name: pipeline_notes
#
#  id                      :bigint           not null, primary key
#  content                 :text             not null
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  pipeline_opportunity_id :bigint           not null
#  user_id                 :bigint           not null
#
# Indexes
#
#  index_pipeline_notes_on_pipeline_opportunity_id  (pipeline_opportunity_id)
#  index_pipeline_notes_on_user_id                  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (pipeline_opportunity_id => pipeline_opportunities.id)
#  fk_rails_...  (user_id => users.id)
#
class PipelineNote < ApplicationRecord
  belongs_to :pipeline_opportunity
  belongs_to :user

  validates :content, presence: true
end
