class Api::V1::Accounts::CompaniesController < Api::V1::Accounts::EnterpriseAccountsController
  include Sift
  sort_on :name, type: :string
  sort_on :domain, type: :string
  sort_on :created_at, type: :datetime
  sort_on :contacts_count, internal_name: :order_on_contacts_count, type: :scope, scope_params: [:direction]

  RESULTS_PER_PAGE = 25

  before_action :check_authorization
  before_action :set_current_page, only: [:index, :search]
  before_action :fetch_company, only: [:show, :update, :destroy, :contacts, :stats, :financials, :movements]

  def index
    @companies = fetch_companies(resolved_companies)
    @companies_count = @companies.total_count
  end

  def search
    if params[:q].blank?
      return render json: { error: I18n.t('errors.companies.search.query_missing') },
                    status: :unprocessable_entity
    end

    companies = resolved_companies.search_by_name_or_domain(params[:q])
    @companies = fetch_companies(companies)
    @companies_count = @companies.total_count
  end

  def show; end

  def create
    @company = Current.account.companies.build(company_params)
    @company.save!
  end

  def update
    @company.update!(company_params)
  end

  def destroy
    @company.destroy!
    head :ok
  end

  def contacts
    @contacts = @company.contacts
                        .includes(avatar_attachment: [:blob])
                        .order(:name)
                        .page(params[:page] || 1)
                        .per(RESULTS_PER_PAGE)
    @contacts_count = @contacts.total_count
  end

  def stats
    contacts = @company.contacts

    total_liters = begin
      contacts.where("additional_attributes->>'litros_acumulados' IS NOT NULL")
              .sum("(additional_attributes->>'litros_acumulados')::float")
    rescue StandardError
      0.0
    end

    total_vehicles = contacts.where(
      "additional_attributes->>'vehiculo_modelo' IS NOT NULL AND additional_attributes->>'vehiculo_modelo' != ''"
    ).count

    station_counts = contacts
                     .where("additional_attributes->>'estacion_favorita' IS NOT NULL")
                     .group("additional_attributes->>'estacion_favorita'")
                     .count
    most_used_station = station_counts.max_by { |_, c| c }&.first

    render json: {
      total_liters: total_liters.round(1),
      total_vehicles: total_vehicles,
      most_used_station: most_used_station,
      contacts_count: contacts.count
    }
  end

  def financials
    render json: Commercial::CompanyOverviewService.new(@company).call
  end

  def movements
    movements = @company.movements.recent_first
    movements = movements.where(tipo: params[:tipo]) if params[:tipo].present?
    movements = movements.page(params[:page] || 1).per(RESULTS_PER_PAGE)

    render json: {
      movements: movements.map { |movement| movement_payload(movement) },
      meta: {
        current_page: movements.current_page,
        total_count: movements.total_count,
        total_pages: movements.total_pages
      }
    }
  end

  private

  def movement_payload(movement)
    {
      id: movement.id,
      fecha: movement.fecha,
      tipo: movement.tipo,
      concepto: movement.concepto,
      monto: movement.monto,
      saldo_resultante: movement.saldo_resultante,
      referencia: movement.referencia,
      estatus: movement.estatus
    }
  end

  def resolved_companies
    @resolved_companies ||= begin
      scope = Current.account.companies.includes(:financial)
      if params[:semaforo].present? && EnergyClientFinancial.semaforos.key?(params[:semaforo])
        scope = scope.where(financial: { semaforo: EnergyClientFinancial.semaforos[params[:semaforo]] })
                     .references(:financial)
      end
      scope
    end
  end

  def set_current_page
    @current_page = params[:page] || 1
  end

  def fetch_companies(companies)
    filtrate(companies)
      .page(@current_page)
      .per(RESULTS_PER_PAGE)
  end

  def check_authorization
    raise Pundit::NotAuthorizedError unless ChatwootApp.enterprise?

    authorize(Company)
  end

  def fetch_company
    @company = Current.account.companies.find(params[:id])
  end

  def company_params
    params.require(:company).permit(:name, :domain, :description, :avatar)
  end
end
