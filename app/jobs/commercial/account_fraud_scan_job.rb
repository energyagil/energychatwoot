class Commercial::AccountFraudScanJob < ApplicationJob
  queue_as :scheduled_jobs

  def perform(account_id:)
    account = Account.find_by(id: account_id)
    return if account.nil?

    account.contacts.find_each(batch_size: 200) do |contact|
      Commercial::FraudDetectionService.new(contact).call.each do |alert|
        upsert_alert(account, contact, alert)
      end
    end
  end

  private

  def upsert_alert(account, contact, alert)
    record = EnergyFraudAlert.find_or_initialize_by(contact_id: contact.id, tipo: alert[:tipo])
    # No reabrir una alerta que ya fue revisada o descartada manualmente
    return if record.persisted? && !record.estatus_nueva?

    is_new = record.new_record?
    record.assign_attributes(
      account_id: account.id,
      severidad: alert[:severidad],
      score: alert[:score],
      detalle: alert[:detalle],
      estatus: :nueva,
      detectado_en: Time.current
    )
    record.save!

    # Aviso en la campanita solo cuando la alerta es de nueva creacion
    Commercial::AlertNotifier.fraud_alert(record) if is_new
  end
end
