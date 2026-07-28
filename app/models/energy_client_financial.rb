# == Schema Information
#
# Table name: energy_client_financials
#
#  id                  :bigint           not null, primary key
#  consumo_mes_importe :decimal(15, 2)   default(0.0)
#  consumo_mes_litros  :decimal(15, 3)   default(0.0)
#  dias_vencido        :integer          default(0), not null
#  fecha_alta          :date
#  health_factors      :jsonb            not null
#  health_score        :integer
#  linea_credito       :decimal(15, 2)   default(0.0)
#  modalidad           :integer          default("credito"), not null
#  moneda              :string           default("MXN"), not null
#  proximo_vencimiento :date
#  saldo_disponible    :decimal(15, 2)   default(0.0)
#  saldo_inicial       :decimal(15, 2)   default(0.0)
#  saldo_pendiente     :decimal(15, 2)   default(0.0)
#  semaforo            :integer
#  sincronizado_en     :datetime
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#  company_id          :bigint
#  fleet_id            :bigint
#
# Indexes
#
#  index_energy_client_financials_on_account_id    (account_id)
#  index_energy_client_financials_on_company_id    (company_id) UNIQUE
#  index_energy_client_financials_on_fleet_id      (fleet_id) UNIQUE
#  index_energy_client_financials_on_health_score  (health_score)
#  index_energy_client_financials_on_semaforo      (semaforo)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (company_id => companies.id)
#  fk_rails_...  (fleet_id => energy_fleets.id)
#
class EnergyClientFinancial < ApplicationRecord
  belongs_to :account
  belongs_to :company, optional: true
  belongs_to :fleet, class_name: 'EnergyFleet', optional: true

  enum modalidad: { credito: 0, debito: 1, prepago: 2 }, _prefix: true
  enum semaforo: { verde: 0, amarillo: 1, naranja: 2, rojo: 3 }, _prefix: true

  validates :company_id, uniqueness: true, allow_nil: true
  validates :fleet_id, uniqueness: true, allow_nil: true
end
