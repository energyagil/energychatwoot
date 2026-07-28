class Api::V1::Accounts::EnergyFleetsController < Api::V1::Accounts::BaseController
  RESULTS_PER_PAGE = 25

  before_action :fetch_fleet, only: [:show, :financials, :movements, :members]

  def index
    fleets = resolved_fleets.ordered_by_name
                            .page(params[:page] || 1)
                            .per(RESULTS_PER_PAGE)
    render json: {
      payload: fleets.map { |fleet| list_payload(fleet) },
      meta: page_meta(fleets)
    }
  end

  def show
    render json: base_payload(@fleet)
  end

  def financials
    overview = Commercial::CompanyOverviewService.new(@fleet).call
    loyalty = Commercial::FleetLoyaltyService.new(@fleet).call
    render json: overview.merge(loyalty: loyalty)
  end

  def movements
    movements = @fleet.movements.recent_first
                      .page(params[:page] || 1)
                      .per(RESULTS_PER_PAGE)
    render json: {
      movements: movements.map { |m| movement_payload(m) },
      meta: page_meta(movements)
    }
  end

  def members
    members = @fleet.contacts.order(:name)
                    .page(params[:page] || 1)
                    .per(RESULTS_PER_PAGE)
    render json: {
      members: members.map { |c| member_payload(c) },
      meta: page_meta(members)
    }
  end

  def dashboard
    render json: Commercial::FleetsDashboardService.new(Current.account).call
  end

  private

  def resolved_fleets
    Current.account.energy_fleets.includes(:financial)
  end

  def fetch_fleet
    @fleet = Current.account.energy_fleets.find(params[:id])
  end

  def page_meta(collection)
    {
      current_page: collection.current_page,
      total_count: collection.total_count,
      total_pages: collection.total_pages
    }
  end

  def base_payload(fleet)
    {
      id: fleet.id,
      name: fleet.name,
      tipo: fleet.tipo,
      lider_nombre: fleet.lider_nombre,
      lider_telefono: fleet.lider_telefono,
      lider_email: fleet.lider_email,
      estatus: fleet.estatus,
      unidades: fleet.contacts.count
    }
  end

  def list_payload(fleet)
    base_payload(fleet).merge(
      financial: fleet.financial && {
        modalidad: fleet.financial.modalidad,
        semaforo: fleet.financial.semaforo,
        health_score: fleet.financial.health_score,
        saldo_disponible: fleet.financial.saldo_disponible
      }
    )
  end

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

  def member_payload(contact)
    attrs = contact.additional_attributes || {}
    {
      id: contact.id,
      name: contact.name,
      phone_number: contact.phone_number,
      vehiculo: attrs['vehiculo_modelo'] || attrs['vehiculo'],
      placa: attrs['vehiculo_placa'],
      litros_acumulados: attrs['litros_acumulados'],
      ultima_recarga: attrs['ultima_recarga']
    }
  end
end
