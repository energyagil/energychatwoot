# Seed de empresas, flotillas y vehículos para B2B - Energy Grupo Gasolinero
# Correr con: bundle exec rails runner db/seeds/energy_b2b_companies.rb

account = Account.find(1) # Energy B2B

# ==========================================
# 1. Crear empresas y flotillas
# ==========================================

empresas_data = [
  { name: 'Transportes VGO',           domain: 'transportesvgo.com',         desc: 'Transporte de carga regional Tijuana-Ensenada' },
  { name: 'Logística Baja',            domain: 'logisticabaja.mx',           desc: 'Distribución y logística en Baja California' },
  { name: 'Constructora Norte',        domain: 'constructoranorte.com',      desc: 'Construcción residencial e industrial' },
  { name: 'Flotillas TJ',              domain: 'flotillastj.com',            desc: 'Flotilla de taxis ejecutivos y transporte privado' },
  { name: 'Grupo Duarte',              domain: 'grupoduarte.mx',             desc: 'Grupo empresarial diversificado' },
  { name: 'Distribuidora Baja',        domain: 'distribuidorabaja.com',      desc: 'Distribución de alimentos y bebidas' },
  { name: 'Paquetería Rápida',         domain: 'paqueteriarapida.mx',        desc: 'Servicio de paquetería y mensajería express' },
  { name: 'Alimex Frontera',           domain: 'alimexfrontera.com',         desc: 'Procesadora de alimentos para exportación' },
  { name: 'Maquiladoras TJ',           domain: 'maquiladorastj.com',         desc: 'Maquiladora de componentes electrónicos' },
  { name: 'Servicios Integrales NW',   domain: 'serviciosintegralesnw.mx',   desc: 'Mantenimiento industrial y de flotillas' },
  { name: 'Flotilla Uber Tijuana',     domain: nil,                          desc: 'Flotilla de conductores Uber - Líder: Raúl Acosta' },
  { name: 'Flotilla DiDi Otay',        domain: nil,
    desc: 'Flotilla de conductores DiDi zona Otay - Líder: Adriana Salcido' }
]

companies = {}
empresas_data.each do |data|
  company = account.companies.find_by(name: data[:name])
  company ||= account.companies.create!(
    name: data[:name],
    domain: data[:domain],
    description: data[:desc]
  )
  companies[data[:name]] = company
  puts "🏢 #{company.name} (ID: #{company.id})"
end

# ==========================================
# 2. Vincular contactos a empresas + datos de vehículo
# ==========================================

vehiculos = [
  { modelo: 'Nissan NP300',      anio: '2023', serie: 'NP3-TJ-00' },
  { modelo: 'Toyota Hilux',      anio: '2022', serie: 'HIL-TJ-00' },
  { modelo: 'Chevrolet Aveo',    anio: '2021', serie: 'AVE-TJ-00' },
  { modelo: 'Ford F-150',        anio: '2024', serie: 'F15-TJ-00' },
  { modelo: 'Nissan Versa',      anio: '2023', serie: 'VER-TJ-00' },
  { modelo: 'Volkswagen Vento',  anio: '2022', serie: 'VEN-TJ-00' },
  { modelo: 'Kia Rio',           anio: '2023', serie: 'RIO-TJ-00' },
  { modelo: 'Hyundai Accent',    anio: '2021', serie: 'ACC-TJ-00' },
  { modelo: 'Toyota Corolla',    anio: '2022', serie: 'COR-TJ-00' },
  { modelo: 'Chevrolet Beat',    anio: '2020', serie: 'BEA-TJ-00' },
  { modelo: 'Mazda 3',           anio: '2023', serie: 'MZ3-TJ-00' },
  { modelo: 'RAM 700',           anio: '2024', serie: 'RAM-TJ-00' },
  { modelo: 'Kenworth T680',     anio: '2021', serie: 'KEN-TJ-00' },
  { modelo: 'International LT',  anio: '2022', serie: 'INT-TJ-00' },
  { modelo: 'Freightliner Cascadia', anio: '2023', serie: 'FRE-TJ-00' }
]

# Mapeo de contactos a empresas (por email domain)
contact_company_map = {
  'transportesvgo.com' => 'Transportes VGO',
  'logisticabaja.mx' => 'Logística Baja',
  'constructoranorte.com' => 'Constructora Norte',
  'flotillastj.com' => 'Flotillas TJ',
  'grupoduarte.mx' => 'Grupo Duarte',
  'distribuidorabaja.com' => 'Distribuidora Baja',
  'paqueteriarapida.mx' => 'Paquetería Rápida',
  'alimexfrontera.com' => 'Alimex Frontera',
  'maquiladorastj.com' => 'Maquiladoras TJ',
  'serviciosintegralesnw.mx' => 'Servicios Integrales NW'
}

# Contactos de flotilla Uber → Raúl Acosta es el líder
uber_leader_email = 'racosta@ferreteriaindustrial.com'
# Contactos de flotilla DiDi → Adriana Salcido es la líder
didi_leader_email = 'asalcido@mudanzasbaja.mx'

updated = 0

account.contacts.each_with_index do |contact, i|
  attrs = contact.additional_attributes || {}

  # Asignar vehículo
  v = vehiculos[i % vehiculos.length]
  serie_num = format('%03d', i + 1)
  attrs['vehiculo_modelo'] = v[:modelo]
  attrs['vehiculo_anio']   = v[:anio]
  attrs['vehiculo_serie']  = v[:serie].sub('00', serie_num)

  # Vincular a empresa por dominio de email
  email_domain = contact.email.to_s.split('@').last
  company_name = contact_company_map[email_domain]

  # Contactos sin empresa mapeada → asignar a flotilla
  if company_name.nil?
    company_name = if contact.email == uber_leader_email
                     'Flotilla Uber Tijuana'
                   elsif contact.email == didi_leader_email
                     'Flotilla DiDi Otay'
                   else
                     # Los sin mapeo directo van a alguna flotilla aleatoriamente
                     ['Flotilla Uber Tijuana', 'Flotilla DiDi Otay'].sample
                   end
  end

  company = companies[company_name]
  if company
    contact.company_id = company.id
    attrs['company_name'] = company.name
  end

  contact.update!(additional_attributes: attrs)
  updated += 1
  puts "✓ #{contact.name.ljust(38)} → #{company_name.to_s.ljust(28)} | #{v[:modelo]}"
end

# Actualizar contadores de contactos
Company.where(account_id: account.id).find_each do |c|
  Company.reset_counters(c.id, :contacts)
end

puts "\n=========================================="
puts "Empresas creadas:          #{empresas_data.length}"
puts "Contactos actualizados:    #{updated}"
puts "Total contactos en B2B:    #{account.contacts.count}"
puts "\nEmpresas y sus contactos:"
account.companies.ordered_by_name.each do |c|
  puts "  🏢 #{c.name.ljust(30)} → #{c.contacts_count || 0} contactos"
end
