# == Schema Information
#
# Table name: energy_client_movements
#
#  id               :bigint           not null, primary key
#  concepto         :string
#  estatus          :integer          default("realizado"), not null
#  fecha            :datetime         not null
#  monto            :decimal(15, 2)   default(0.0), not null
#  referencia       :string
#  saldo_resultante :decimal(15, 2)
#  tipo             :integer          default("cargo"), not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  account_id       :bigint           not null
#  company_id       :bigint
#  external_id      :string
#  fleet_id         :bigint
#
# Indexes
#
#  index_energy_client_movements_on_account_id            (account_id)
#  index_energy_client_movements_on_company_id            (company_id)
#  index_energy_client_movements_on_company_id_and_fecha  (company_id,fecha)
#  index_energy_client_movements_on_external_id           (external_id)
#  index_energy_client_movements_on_fleet_id              (fleet_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (company_id => companies.id)
#  fk_rails_...  (fleet_id => energy_fleets.id)
#
class EnergyClientMovement < ApplicationRecord
  belongs_to :account
  belongs_to :company, optional: true
  belongs_to :fleet, class_name: 'EnergyFleet', optional: true

  enum tipo: { cargo: 0, abono: 1, consumo: 2, pago: 3, ajuste: 4 }, _prefix: true
  enum estatus: { realizado: 0, pendiente: 1 }, _prefix: true

  scope :recent_first, -> { order(fecha: :desc) }
end
