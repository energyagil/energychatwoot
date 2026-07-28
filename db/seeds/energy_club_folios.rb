# Demo Energy Club: folios de tarjeta + escenarios para el buscador (completar / fusionar).
#
# MOCK para validar el flujo. Correr: bundle exec rails runner db/seeds/energy_club_folios.rb

ACCOUNT_ID = 2
account = Account.find(ACCOUNT_ID)

# 1) Asignar folio a los contactos existentes que no tengan (EC-1NNNNN por id, sin colisionar con demo)
asignados = 0
account.contacts.find_each do |c|
  aa = c.additional_attributes || {}
  next if aa['folio'].present?

  c.update!(additional_attributes: aa.merge('folio' => format('EC-1%05d', c.id)))
  asignados += 1
end
puts "folios asignados a contactos existentes: #{asignados}"

def upsert_by_folio(account, folio, name:, phone: nil, email: nil, extra: {}, energy_club: true)
  c = account.contacts.where("additional_attributes->>'folio' = ?", folio).first
  aa = { 'folio' => folio }.merge(extra)
  ca = { 'es_energy_club' => energy_club }
  if c
    c.update!(name: name, additional_attributes: (c.additional_attributes || {}).merge(aa),
              custom_attributes: (c.custom_attributes || {}).merge(ca))
    c.update!(phone_number: phone) if phone.present?
    c.update!(email: email) if email.present?
  else
    c = account.contacts.create!(name: name, phone_number: phone, email: email,
                                 additional_attributes: aa, custom_attributes: ca)
  end
  c
end

def upsert_new_by_email(account, email, name:, phone:)
  c = account.contacts.find_by(email: email)
  if c
    c.update!(name: name, phone_number: phone)
  else
    c = account.contacts.create!(name: name, email: email, phone_number: phone,
                                 custom_attributes: { 'es_energy_club' => false })
  end
  c
end

puts "\n== Legacy incompletos (folio + puntos, faltan datos) =="
legacy = [
  { folio: 'EC-000501', name: 'Tarjeta EC-000501', puntos: 3200, litros: 210, nivel: 'Bronce' },
  { folio: 'EC-000502', name: 'Rosa',              puntos: 5400, litros: 360, nivel: 'Plata'  },
  { folio: 'EC-000503', name: 'Tarjeta EC-000503', puntos: 1500, litros: 90,  nivel: 'Bronce' }
]
legacy.each do |l|
  c = upsert_by_folio(account, l[:folio], name: l[:name],
                      extra: { 'puntos_disponibles' => l[:puntos], 'litros_acumulados' => l[:litros],
                               'loyalty_group' => l[:nivel] })
  puts "  #{l[:folio]} -> #{c.name} (tel: #{c.phone_number.inspect}, email: #{c.email.inspect}, pts: #{l[:puntos]})"
end

puts "\n== Pares duplicados (viejo con folio+puntos  +  nuevo completo sin folio) =="
pairs = [
  { folio: 'EC-000901', old_name: 'Jorge', puntos: 8700, litros: 540, nivel: 'Oro',
    new_name: 'Jorge Ramirez Diaz', phone: '+526642000901', email: 'jorge.ramirez.demo@energy.mx' },
  { folio: 'EC-000902', old_name: 'Tarjeta EC-000902', puntos: 4300, litros: 300, nivel: 'Plata',
    new_name: 'Diana Ortega Ruiz', phone: '+526642000902', email: 'diana.ortega.demo@energy.mx' }
]
pairs.each do |p|
  viejo = upsert_by_folio(account, p[:folio], name: p[:old_name],
                          extra: { 'puntos_disponibles' => p[:puntos], 'litros_acumulados' => p[:litros],
                                   'loyalty_group' => p[:nivel] })
  nuevo = upsert_new_by_email(account, p[:email], name: p[:new_name], phone: p[:phone])
  puts "  #{p[:folio]}: VIEJO ##{viejo.id} '#{viejo.name}' (pts #{p[:puntos]}, sin tel)  +  NUEVO ##{nuevo.id} '#{nuevo.name}' (#{p[:phone]}, sin folio)"
end

puts "\ntotal contactos acc2: #{account.contacts.count}"
puts 'OK'
