# == Schema Information
#
# Table name: pipeline_opportunities
#
#  id                :bigint           not null, primary key
#  custom_attributes :jsonb
#  name              :string           not null
#  next_action       :string
#  next_action_date  :date
#  position          :integer          default(0), not null
#  priority          :integer          default("media"), not null
#  status            :integer          default("en_proceso"), not null
#  value             :decimal(15, 2)   default(0.0)
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  account_id        :bigint           not null
#  assignee_id       :bigint
#  company_id        :bigint
#  contact_id        :bigint
#  pipeline_id       :bigint           not null
#  pipeline_stage_id :bigint           not null
#
# Indexes
#
#  index_pipeline_opportunities_on_account_id                      (account_id)
#  index_pipeline_opportunities_on_assignee_id                     (assignee_id)
#  index_pipeline_opportunities_on_company_id                      (company_id)
#  index_pipeline_opportunities_on_contact_id                      (contact_id)
#  index_pipeline_opportunities_on_next_action_date                (next_action_date)
#  index_pipeline_opportunities_on_pipeline_id                     (pipeline_id)
#  index_pipeline_opportunities_on_pipeline_stage_id               (pipeline_stage_id)
#  index_pipeline_opportunities_on_pipeline_stage_id_and_position  (pipeline_stage_id,position)
#  index_pipeline_opportunities_on_priority                        (priority)
#  index_pipeline_opportunities_on_status                          (status)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (assignee_id => users.id)
#  fk_rails_...  (company_id => companies.id)
#  fk_rails_...  (contact_id => contacts.id)
#  fk_rails_...  (pipeline_id => pipelines.id)
#  fk_rails_...  (pipeline_stage_id => pipeline_stages.id)
#
class PipelineOpportunity < ApplicationRecord
  belongs_to :account
  belongs_to :pipeline
  belongs_to :pipeline_stage
  belongs_to :contact, optional: true
  belongs_to :company, optional: true
  belongs_to :assignee, class_name: 'User', optional: true

  has_many :pipeline_notes, dependent: :destroy
  has_many :pipeline_activities, dependent: :destroy

  enum status: {
    cliente: 0,
    en_proceso: 1,
    interes_leve: 2,
    sin_respuesta: 3,
    no_interesado: 4,
    pausado: 5
  }

  enum priority: {
    alta: 0,
    media: 1,
    baja: 2
  }

  validates :name, presence: true
  validates :value, numericality: { greater_than_or_equal_to: 0 }
end
