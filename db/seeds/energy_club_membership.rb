# Energy Club: campo "Energy Club" (es_energy_club) en Contactos B2C (Cuenta 2).
#
# Se implementa como Custom Attribute nativo de Chatwoot (checkbox, contact_attribute):
#   - Se muestra solo en la ficha del contacto (panel de atributos).
#   - Aparece automaticamente como opcion de filtro "Energy Club" en la lista de Contactos.
#
# MOCK: la membresia aqui es de ejemplo para validar el campo y el filtro.
# En produccion, es_energy_club vendra del sistema de lealtad (alta por QR, bot de
# WhatsApp, o registro del despachador desde la terminal).
#
# Correr: bundle exec rails runner db/seeds/energy_club_membership.rb

ACCOUNT_ID = 2

definition = CustomAttributeDefinition.find_or_create_by!(
  account_id: ACCOUNT_ID,
  attribute_key: 'es_energy_club',
  attribute_model: :contact_attribute
) do |d|
  d.attribute_display_name = 'Energy Club'
  d.attribute_display_type = :checkbox
end
puts "definicion: '#{definition.attribute_display_name}' key=#{definition.attribute_key} tipo=#{definition.attribute_display_type} (id=#{definition.id})"

account = Account.find(ACCOUNT_ID)
miembros = 0
no_miembros = 0

account.contacts.find_each do |c|
  aa = c.additional_attributes || {}
  es_despachador = aa['es_despachador'] == true
  # Regla mock: los despachadores son personal (no miembros); del resto, ~1/3 se
  # marcan como no registrados para tener una mezcla real que filtrar.
  member = !es_despachador && (c.id % 3 != 0)

  c.custom_attributes = (c.custom_attributes || {}).merge('es_energy_club' => member)
  c.save!

  member ? (miembros += 1) : (no_miembros += 1)
end

puts "contactos actualizados: #{account.contacts.count}"
puts "  miembros Energy Club: #{miembros}"
puts "  no miembros: #{no_miembros}"
puts 'OK'
