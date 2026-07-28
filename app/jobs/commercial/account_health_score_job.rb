class Commercial::AccountHealthScoreJob < ApplicationJob
  queue_as :scheduled_jobs

  def perform(account_id:)
    account = Account.find_by(id: account_id)
    return if account.nil?

    Company.where(account_id: account.id).includes(:financial).find_each(batch_size: 100) do |company|
      recompute(company)
    end
    EnergyFleet.where(account_id: account.id).includes(:financial).find_each(batch_size: 100) do |fleet|
      recompute(fleet)
    end
  end

  private

  def recompute(company)
    financial = company.financial
    return if financial.nil?

    semaforo = Commercial::SemaforoService.new(financial).call
    health = Commercial::HealthScoreService.new(company, financial: financial).call

    financial.update!(
      semaforo: semaforo[:semaforo],
      dias_vencido: semaforo[:dias_vencido],
      health_score: health[:score],
      health_factors: health[:factors]
    )

    # Aviso de cobranza en la campanita (solo empresas B2B en naranja/rojo)
    Commercial::AlertNotifier.collection_alert(company, financial)
  end
end
