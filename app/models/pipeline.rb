# == Schema Information
#
# Table name: pipelines
#
#  id          :bigint           not null, primary key
#  description :text
#  name        :string           not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint           not null
#
# Indexes
#
#  index_pipelines_on_account_id           (account_id)
#  index_pipelines_on_account_id_and_name  (account_id,name) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Pipeline < ApplicationRecord
  belongs_to :account
  has_many :pipeline_stages, -> { order(:position) }, dependent: :destroy
  has_many :pipeline_opportunities, dependent: :destroy

  validates :name, presence: true, uniqueness: { scope: :account_id }

  accepts_nested_attributes_for :pipeline_stages, allow_destroy: true
end
