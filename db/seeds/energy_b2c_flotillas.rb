# Seed de Flotillas B2C (MOCK) - Energy.
# Correr con: bundle exec rails runner db/seeds/energy_b2c_flotillas.rb
#
# Crea flotillas B2C (Uber, taxis, escolares, etc.) en la cuenta Energy B2C,
# asigna contactos como miembros/unidades, les genera historial de recargas,
# y crea el snapshot financiero + movimientos. El lider acumula puntos de todo
# lo que recargan sus miembros (Energy Club).

account = Account.find(2) # Energy B2C

FLOTILLAS = [
  { name: 'Flotilla Uber Centro',        tipo: :uber,    lider: 'Raúl Acosta',     tel: '+526641110001', modalidad: :prepago, profile: :excelente, venc: nil },
  { name: 'Taxis Amarillos TJ',          tipo: :taxi,    lider: 'María Fuentes',   tel: '+526641110002', modalidad: :credito, profile: :bueno,     venc: 4 },
  { name: 'Transporte Escolar Anáhuac',  tipo: :escolar, lider: 'Jorge Medina',    tel: '+526641110003', modalidad: :credito, profile: :regular,   venc: -3 },
  { name: 'Flotilla DiDi Otay',          tipo: :uber,    lider: 'Adriana Salcido',  tel: '+526641110004', modalidad: :prepago, profile: :malo,      venc: nil },
  { name: 'Autobuses Ruta Escolar Sur',  tipo: :escolar, lider: 'Beatriz Ríos',    tel: '+526641110005', modalidad: :credito, profile: :excelente, venc: 15 },
  { name: 'Carga Ligera Express',        tipo: :carga,   lider: 'Óscar Beltrán',   tel: '+526641110006', modalidad: :credito, profile: :bueno,     venc: -20 }
].freeze

ESTACIONES = ['Energy Centro', 'Energy Otay', 'Energy Playas', 'Energy La Mesa', 'Energy Río Tijuana'].freeze
PRODUCTOS = %w[Magna Premium Diesel].freeze
PRODUCTOS_CANJE = ['Aceite Bardahl 1L', 'Café Energy', 'Agua 1L', 'Aromatizante', 'Limpiaparabrisas'].freeze
PROFILE_PARAMS = {
  excelente: { cur: (8..12), prev: (5..8),  litros_cur: 55, litros_prev: 46, ultima: (0..3),   canjes: (2..4) },
  bueno:     { cur: (5..7),  prev: (5..7),  litros_cur: 44, litros_prev: 42, ultima: (3..9),   canjes: (1..2) },
  regular:   { cur: (2..4),  prev: (4..6),  litros_cur: 35, litros_prev: 42, ultima: (12..22), canjes: (0..1) },
  malo:      { cur: (0..1),  prev: (3..5),  litros_cur: 30, litros_prev: 55, ultima: (35..60), canjes: (0..0) }
}.freeze

def build_recarga(dias_atras, litros_mean, metodo)
  litros = (litros_mean + rand(-8..8)).clamp(8, 110).to_f.round(2)
  precio = (22.5 + (rand * 2)).round(2)
  {
    'fecha' => (Date.current - dias_atras).strftime('%Y-%m-%d'),
    'estacion' => ESTACIONES.sample, 'tipo_combustible' => PRODUCTOS.sample,
    'litros' => litros, 'precio_por_litro' => precio,
    'total' => (litros * precio).round(2), 'metodo_pago' => metodo
  }
end

def generar_recargas(profile, metodo)
  p = PROFILE_PARAMS[profile]
  ult = rand(p[:ultima])
  cur = rand(p[:cur])
  recargas = []
  recargas << build_recarga(ult, p[:litros_cur], metodo) if cur.positive? || profile == :malo
  [cur - 1, 0].max.times { recargas << build_recarga(rand(ult..30), p[:litros_cur], metodo) }
  rand(p[:prev]).times { recargas << build_recarga(rand(31..60), p[:litros_prev], metodo) }
  rand(0..2).times { recargas << build_recarga(rand(61..80), p[:litros_prev], metodo) }
  recargas
end

def generar_canjes(profile)
  Array.new(rand(PROFILE_PARAMS[profile][:canjes])) do
    { 'fecha' => (Date.current - rand(1..85)).strftime('%Y-%m-%d'),
      'producto' => PRODUCTOS_CANJE.sample, 'puntos_usados' => rand(1..5) * 100,
      'estacion' => ESTACIONES.sample }
  end
end

# Reparte los contactos de la cuenta B2C entre las flotillas (round-robin)
contactos = account.contacts.order(:id).to_a
grupos = Array.new(FLOTILLAS.size) { [] }
contactos.each_with_index { |c, idx| grupos[idx % FLOTILLAS.size] << c }

FLOTILLAS.each_with_index do |data, i|
  fleet = account.energy_fleets.find_or_initialize_by(name: data[:name])
  fleet.assign_attributes(tipo: data[:tipo], lider_nombre: data[:lider], lider_telefono: data[:tel], estatus: :activa)
  fleet.save!
  fleet.financial&.destroy
  fleet.movements.delete_all

  metodo = { credito: 'Crédito', prepago: 'Monedero' }[data[:modalidad]]
  miembros = grupos[i]
  miembros.each do |contact|
    recargas = generar_recargas(data[:profile], metodo)
    attrs = contact.additional_attributes || {}
    attrs['recargas'] = recargas
    attrs['productos_canjeados'] = generar_canjes(data[:profile])
    attrs['litros_acumulados'] = recargas.sum { |r| r['litros'] }.round(2)
    ultima = recargas.map { |r| r['fecha'] }.max
    attrs['ultima_recarga'] = ultima if ultima
    contact.update!(fleet_id: fleet.id, additional_attributes: attrs)
  end

  # Snapshot financiero de la flotilla
  financial = EnergyClientFinancial.new(
    account_id: account.id, fleet_id: fleet.id, modalidad: data[:modalidad],
    fecha_alta: Date.current - (90 + (i * 20)), moneda: 'MXN',
    consumo_mes_litros: rand(1000..6000), consumo_mes_importe: 0
  )
  financial.consumo_mes_importe = (financial.consumo_mes_litros * rand(22.0..24.5)).round(2)
  if data[:modalidad] == :credito
    linea = [40_000, 60_000, 90_000, 120_000][i % 4]
    adeudo = (linea * (data[:venc].to_i.negative? ? 0.7 : 0.2)).round(2)
    financial.linea_credito = linea
    financial.saldo_inicial = linea
    financial.saldo_pendiente = adeudo
    financial.saldo_disponible = (linea - adeudo).round(2)
    financial.proximo_vencimiento = Date.current + data[:venc]
  else
    inicial = [15_000, 25_000, 8_000][i % 3]
    restante = data[:profile] == :malo ? 0 : (inicial * [0.5, 0.3, 0.15].sample).round(2)
    financial.saldo_inicial = inicial
    financial.saldo_disponible = restante
    financial.saldo_pendiente = 0
    financial.linea_credito = 0
  end
  financial.save!

  sem = Commercial::SemaforoService.new(financial).call
  health = Commercial::HealthScoreService.new(fleet, financial: financial).call
  financial.update!(semaforo: sem[:semaforo], dias_vencido: sem[:dias_vencido],
                    health_score: health[:score], health_factors: health[:factors], sincronizado_en: Time.current)

  saldo = financial.saldo_inicial.to_f
  12.times do |m|
    fecha = (84 - (m * 7)).days.ago
    if m.even?
      tipo = :consumo; monto = rand(1000..4000).to_f; saldo -= monto; concepto = 'Consumo de flotilla'
    else
      tipo = :pago; monto = rand(1500..5000).to_f; saldo += monto; concepto = 'Pago/recarga de monedero'
    end
    EnergyClientMovement.create!(account_id: account.id, fleet_id: fleet.id, fecha: fecha, tipo: tipo,
                                 concepto: concepto, monto: monto, saldo_resultante: saldo.round(2),
                                 referencia: "FLT-#{fleet.id}-#{format('%03d', m + 1)}", estatus: m < 2 ? :pendiente : :realizado)
  end

  loyalty = Commercial::FleetLoyaltyService.new(fleet).call
  puts "#{fleet.name.to_s.ljust(32)} | #{data[:tipo].to_s.ljust(8)} | #{miembros.size} unid | semaforo=#{financial.semaforo.to_s.ljust(8)} | salud=#{financial.health_score}% | puntos=#{loyalty[:puntos_disponibles]} (#{loyalty[:nivel]})"
end

puts "\n=========================================="
puts "Flotillas creadas:   #{account.energy_fleets.count}"
puts "Contactos ligados:   #{account.contacts.where.not(fleet_id: nil).count}"
