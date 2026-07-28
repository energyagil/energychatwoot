# == Schema Information
#
# Table name: energy_fleets
#
#  id             :bigint           not null, primary key
#  estatus        :integer          default("activa"), not null
#  lider_email    :string
#  lider_nombre   :string
#  lider_telefono :string
#  name           :string           not null
#  tipo           :integer          default("uber"), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  account_id     :bigint           not null
#
# Indexes
#
#  index_energy_fleets_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class EnergyFleet < ApplicationRecord
  belongs_to :account
  has_many :contacts, foreign_key: :fleet_id, dependent: :nullify, inverse_of: :fleet
  has_one :financial, class_name: 'EnergyClientFinancial', foreign_key: :fleet_id, dependent: :destroy, inverse_of: :fleet
  has_many :movements, class_name: 'EnergyClientMovement', foreign_key: :fleet_id, dependent: :destroy, inverse_of: :fleet

  enum tipo: { uber: 0, taxi: 1, escolar: 2, carga: 3, otro: 4 }, _prefix: true
  enum estatus: { activa: 0, inactiva: 1 }, _prefix: true

  validates :name, presence: true, length: { maximum: 255 }

  scope :ordered_by_name, -> { order(:name) }
end
