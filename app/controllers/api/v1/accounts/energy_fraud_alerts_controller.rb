class Api::V1::Accounts::EnergyFraudAlertsController < Api::V1::Accounts::BaseController
  RESULTS_PER_PAGE = 50

  before_action :fetch_alert, only: [:update]

  def index
    alerts = Current.account.energy_fraud_alerts.includes(:contact).recent_first
    alerts = alerts.where(estatus: params[:estatus]) if params[:estatus].present?
    alerts = alerts.where(severidad: params[:severidad]) if params[:severidad].present?
    alerts = alerts.page(params[:page] || 1).per(RESULTS_PER_PAGE)

    render json: {
      payload: alerts.map { |a| alert_payload(a) },
      meta: {
        current_page: alerts.current_page,
        total_count: alerts.total_count,
        total_pages: alerts.total_pages,
        abiertas: Current.account.energy_fraud_alerts.abiertas.count
      }
    }
  end

  def update
    @alert.update!(estatus: params[:estatus]) if EnergyFraudAlert.estatuses.key?(params[:estatus])
    render json: alert_payload(@alert)
  end

  private

  def fetch_alert
    @alert = Current.account.energy_fraud_alerts.find(params[:id])
  end

  def alert_payload(alert)
    attrs = alert.contact.additional_attributes || {}
    {
      id: alert.id,
      tipo: alert.tipo,
      severidad: alert.severidad,
      score: alert.score,
      estatus: alert.estatus,
      detalle: alert.detalle,
      detectado_en: alert.detectado_en,
      contact: {
        id: alert.contact.id,
        name: alert.contact.name,
        phone_number: alert.contact.phone_number,
        es_despachador: ['true', true].include?(attrs['es_despachador']),
        estacion_asignada: attrs['estacion_asignada']
      }
    }
  end
end
