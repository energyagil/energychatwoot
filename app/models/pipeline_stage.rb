# == Schema Information
#
# Table name: pipeline_stages
#
#  id          :bigint           not null, primary key
#  name        :string           not null
#  position    :integer          default(0), not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  pipeline_id :bigint           not null
#
# Indexes
#
#  index_pipeline_stages_on_pipeline_id               (pipeline_id)
#  index_pipeline_stages_on_pipeline_id_and_position  (pipeline_id,position)
#
# Foreign Keys
#
#  fk_rails_...  (pipeline_id => pipelines.id)
#
class PipelineStage < ApplicationRecord
  belongs_to :pipeline
  has_many :pipeline_opportunities, dependent: :restrict_with_error

  validates :name, presence: true
  validates :position, presence: true
end
