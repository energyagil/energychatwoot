# Energy Club: buscador por folio (ID de tarjeta) con acciones completar / fusionar.
#
# Caso de uso: clientes del programa de lealtad viejo tenian un folio impreso en tarjeta,
# el mismo que hoy usa Energy Club. Muchos no recuerdan haberse registrado con telefono/nombre.
# El vendedor busca el folio y (a) completa los datos faltantes, o (b) si hay registro doble,
# fusiona el registro viejo con el nuevo conservando puntos e historial.
class Api::V1::Accounts::EnergyClubContactsController < Api::V1::Accounts::BaseController
  # GET .../energy_club_contacts/lookup?folio=EC-000123
  def lookup
    folio = params[:folio].to_s.strip
    return render json: { payload: [] } if folio.blank?

    contacts = Current.account.contacts.where("additional_attributes->>'folio' = ?", folio)
    # Fallback: algunos folios pudieron guardarse como identifier del contacto
    contacts = Current.account.contacts.where(identifier: folio) if contacts.empty?

    render json: { payload: contacts.map { |c| contact_payload(c) } }
  end

  # POST .../energy_club_contacts/complete  { contact_id, name, phone_number, email }
  def complete
    contact = Current.account.contacts.find(params[:contact_id])
    attrs = {}
    attrs[:name] = params[:name] if params[:name].present?
    attrs[:email] = params[:email] if params[:email].present?
    attrs[:phone_number] = params[:phone_number] if params[:phone_number].present?
    contact.update!(attrs) if attrs.any?
    render json: contact_payload(contact)
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.record.errors.full_messages.to_sentence }, status: :unprocessable_entity
  end

  # POST .../energy_club_contacts/merge  { base_contact_id, mergee_contact_id }
  # base = se conserva; mergee = se elimina. Reusa el merge nativo de Chatwoot,
  # que combina additional_attributes/custom_attributes (deep_merge, gana base) y
  # traslada conversaciones, mensajes, notas e inboxes al contacto base.
  def merge
    base_contact = Current.account.contacts.find(params[:base_contact_id])
    mergee_contact = Current.account.contacts.find(params[:mergee_contact_id])

    if base_contact.id == mergee_contact.id
      return render json: { error: 'No se puede fusionar un contacto consigo mismo' }, status: :unprocessable_entity
    end

    ContactMergeAction.new(
      account: Current.account,
      base_contact: base_contact,
      mergee_contact: mergee_contact
    ).perform

    render json: contact_payload(base_contact.reload)
  rescue StandardError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  private

  def contact_payload(contact)
    attrs = contact.additional_attributes || {}
    custom = contact.custom_attributes || {}
    {
      id: contact.id,
      name: contact.name,
      email: contact.email,
      phone_number: contact.phone_number,
      identifier: contact.identifier,
      folio: attrs['folio'],
      puntos_disponibles: attrs['puntos_disponibles'],
      litros_acumulados: attrs['litros_acumulados'],
      loyalty_group: attrs['loyalty_group'],
      es_energy_club: [true, 'true'].include?(custom['es_energy_club']),
      missing: {
        name: contact.name.blank? || contact.name.to_s.start_with?('Tarjeta '),
        phone_number: contact.phone_number.blank?,
        email: contact.email.blank?
      }
    }
  end
end
