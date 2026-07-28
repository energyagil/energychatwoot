# == Schema Information
#
# Table name: energy_fraud_alerts
#
#  id           :bigint           not null, primary key
#  detalle      :jsonb            not null
#  detectado_en :datetime
#  estatus      :integer          default("nueva"), not null
#  score        :integer          default(0), not null
#  severidad    :integer          default("baja"), not null
#  tipo         :integer          default("volumen_alto"), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  account_id   :bigint           not null
#  contact_id   :bigint           not null
#
# Indexes
#
#  index_energy_fraud_alerts_on_account_id              (account_id)
#  index_energy_fraud_alerts_on_account_id_and_estatus  (account_id,estatus)
#  index_energy_fraud_alerts_on_contact_id              (contact_id)
#  index_energy_fraud_alerts_on_contact_id_and_tipo     (contact_id,tipo) UNIQUE
#  index_energy_fraud_alerts_on_severidad               (severidad)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (contact_id => contacts.id)
#
class EnergyFraudAlert < ApplicationRecord
  belongs_to :account
  belongs_to :contact

  enum tipo: { volumen_alto: 0, frecuencia_alta: 1, multi_estacion: 2, pico_puntos: 3 }, _prefix: true
  enum severidad: { baja: 0, media: 1, alta: 2 }, _prefix: true
  enum estatus: { nueva: 0, revisada: 1, descartada: 2 }, _prefix: true

  scope :abiertas, -> { where(estatus: :nueva) }
  scope :recent_first, -> { order(detectado_en: :desc) }

  # Used as the notification primary_actor payload (see Notification#push_event_data).
  # `meta` must be present because the notifications UI reads primary_actor.meta.
  def push_event_data
    {
      id: id,
      name: contact&.name,
      tipo: tipo,
      severidad: severidad,
      contact_id: contact_id,
      account_id: account_id,
      type: 'fraud_alert',
      meta: {}
    }
  end
end
