# Crea notificaciones in-app (la campanita de Chatwoot) para los frentes comerciales:
# - Cobranza: empresa B2B con semaforo naranja/rojo -> enlaza al detalle de la empresa.
# - Antifraude: alerta nueva de consumo inusual -> enlaza a la vista de Alertas.
#
# Reusa NotificationBuilder / el modelo Notification, por lo que el realtime (ActionCable),
# el conteo de no-leidas y la deduplicacion ya funcionan sin cambios adicionales.
class Commercial::AlertNotifier
  SEMAFOROS_ALERTA = %w[naranja rojo].freeze

  # Notifica cobranza solo cuando la empresa esta naranja/rojo y el usuario
  # no tiene ya una notificacion de cobranza SIN LEER para esa misma empresa
  # (evita repetir la alerta cada noche mientras no la atienden).
  def self.collection_alert(company, financial)
    return unless company.is_a?(Company)
    return unless SEMAFOROS_ALERTA.include?(financial.semaforo.to_s)

    account = company.account
    account.users.find_each do |user|
      next if existing_open_collection_alert?(user, account, company)

      notification = NotificationBuilder.new(
        notification_type: 'collection_alert',
        user: user,
        account: account,
        primary_actor: company
      ).perform
      notification&.update(meta: { semaforo: financial.semaforo, dias_vencido: financial.dias_vencido })
    end
  end

  # Notifica antifraude una sola vez, cuando la alerta se crea por primera vez.
  # Cada EnergyFraudAlert tiene id propio, asi que no hay duplicados.
  def self.fraud_alert(alert)
    account = alert.account
    account.users.find_each do |user|
      NotificationBuilder.new(
        notification_type: 'fraud_alert',
        user: user,
        account: account,
        primary_actor: alert
      ).perform
    end
  end

  def self.existing_open_collection_alert?(user, account, company)
    user.notifications
        .where(
          account_id: account.id,
          notification_type: :collection_alert,
          primary_actor_type: 'Company',
          primary_actor_id: company.id,
          read_at: nil
        )
        .exists?
  end
end
