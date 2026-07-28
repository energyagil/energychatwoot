# Seed de datos financieros/comerciales (MOCK) para clientes B2B - Energy.
# Correr con: bundle exec rails runner db/seeds/energy_b2b_financials.rb
#
# Puebla energy_client_financials, energy_client_movements y ademas genera
# historial de recargas por contacto (additional_attributes) para que la Salud
# Comercial varie de forma realista. Datos repartidos entre los 4 estados de
# semaforo y 4 perfiles de consumo (excelente/bueno/regular/malo).
# Se reemplazara por la sincronizacion con CISTEM.

account = Account.find(1) # Energy B2B
companies = account.companies.ordered_by_name.to_a

# Escenario de vencimiento por indice -> cobertura de los 4 semaforos.
def escenario_para(index)
  [
    { venc: 20,  adeudo_ratio: 0.15 },
    { venc: 3,   adeudo_ratio: 0.45 },
    { venc: -4,  adeudo_ratio: 0.60 },
    { venc: -20, adeudo_ratio: 0.85 }
  ][index % 4]
end

MODALIDADES = %i[credito credito credito debito prepago].freeze
LINEAS = [80_000, 120_000, 150_000, 200_000, 300_000].freeze
MONEDEROS = [20_000, 30_000, 50_000, 15_000].freeze

ESTACIONES = ['Energy Centro', 'Energy Otay', 'Energy Playas', 'Energy La Mesa', 'Energy Río Tijuana'].freeze
PRODUCTOS = %w[Magna Premium Diesel].freeze
PRODUCTOS_CANJE = ['Aceite Bardahl 1L', 'Café Energy', 'Agua 1L', 'Aromatizante', 'Limpiaparabrisas'].freeze

PROFILES = %i[excelente bueno regular malo].freeze
PROFILE_PARAMS = {
  excelente: { cur: (8..12), prev: (5..8),  litros_cur: 60, litros_prev: 50, ultima: (0..3),   canjes: (2..4) },
  bueno:     { cur: (5..7),  prev: (5..7),  litros_cur: 48, litros_prev: 46, ultima: (3..9),   canjes: (1..2) },
  regular:   { cur: (2..4),  prev: (4..6),  litros_cur: 38, litros_prev: 46, ultima: (12..22), canjes: (0..1) },
  malo:      { cur: (0..1),  prev: (3..5),  litros_cur: 32, litros_prev: 60, ultima: (35..60), canjes: (0..0) }
}.freeze

def build_recarga(dias_atras, litros_mean, metodo)
  litros = (litros_mean + rand(-8..8)).clamp(10, 120).to_f.round(2)
  precio = (22.5 + (rand * 2)).round(2)
  {
    'fecha' => (Date.current - dias_atras).strftime('%Y-%m-%d'),
    'estacion' => ESTACIONES.sample,
    'tipo_combustible' => PRODUCTOS.sample,
    'litros' => litros,
    'precio_por_litro' => precio,
    'total' => (litros * precio).round(2),
    'metodo_pago' => metodo
  }
end

def generar_recargas(profile, metodo)
  p = PROFILE_PARAMS[profile]
  ult = rand(p[:ultima])
  cur = rand(p[:cur])
  recargas = []
  # carga mas reciente (define recencia)
  recargas << build_recarga(ult, p[:litros_cur], metodo) if cur.positive? || profile == :malo
  [cur - 1, 0].max.times { recargas << build_recarga(rand(ult..30), p[:litros_cur], metodo) }
  # mes anterior (define tendencia de consumo)
  rand(p[:prev]).times { recargas << build_recarga(rand(31..60), p[:litros_prev], metodo) }
  # historico
  rand(0..2).times { recargas << build_recarga(rand(61..80), p[:litros_prev], metodo) }
  recargas
end

def generar_canjes(profile)
  Array.new(rand(PROFILE_PARAMS[profile][:canjes])) do
    {
      'fecha' => (Date.current - rand(1..85)).strftime('%Y-%m-%d'),
      'producto' => PRODUCTOS_CANJE.sample,
      'puntos_usados' => rand(1..5) * 100,
      'estacion' => ESTACIONES.sample
    }
  end
end

creados = 0

companies.each_with_index do |company, i|
  company.financial&.destroy
  company.movements.delete_all

  modalidad = MODALIDADES[i % MODALIDADES.length]
  esc = escenario_para(i)
  profile = PROFILES[(i * 3) % PROFILES.length]
  metodo = { credito: 'Crédito', debito: 'Débito', prepago: 'Monedero' }[modalidad]

  # ---- Historial de recargas por contacto (para la salud comercial) ----
  company.contacts.find_each do |contact|
    recargas = generar_recargas(profile, metodo)
    attrs = contact.additional_attributes || {}
    attrs['recargas'] = recargas
    attrs['productos_canjeados'] = generar_canjes(profile)
    attrs['litros_acumulados'] = recargas.sum { |r| r['litros'] }.round(2)
    ultima = recargas.map { |r| r['fecha'] }.max
    attrs['ultima_recarga'] = ultima if ultima
    contact.update!(additional_attributes: attrs)
  end

  # ---- Snapshot financiero ----
  financial = EnergyClientFinancial.new(
    account_id: account.id,
    company_id: company.id,
    modalidad: modalidad,
    fecha_alta: Date.current - (120 + (i * 12)),
    moneda: 'MXN',
    consumo_mes_litros: rand(1500..9000),
    consumo_mes_importe: 0
  )
  financial.consumo_mes_importe = (financial.consumo_mes_litros * rand(22.0..24.5)).round(2)

  if modalidad == :credito
    linea = LINEAS[i % LINEAS.length]
    adeudo = (linea * esc[:adeudo_ratio]).round(2)
    financial.linea_credito = linea
    financial.saldo_inicial = linea
    financial.saldo_pendiente = adeudo
    financial.saldo_disponible = (linea - adeudo).round(2)
    financial.proximo_vencimiento = Date.current + esc[:venc]
  else
    inicial = MONEDEROS[i % MONEDEROS.length]
    restante = i % 4 == 3 ? 0 : (inicial * [0.6, 0.35, 0.12].sample).round(2)
    financial.saldo_inicial = inicial
    financial.saldo_disponible = restante
    financial.saldo_pendiente = 0
    financial.linea_credito = 0
    financial.proximo_vencimiento = nil
  end

  financial.save!

  # Recalcular semaforo + salud (mismo camino que el job nocturno)
  sem = Commercial::SemaforoService.new(financial).call
  health = Commercial::HealthScoreService.new(company, financial: financial).call
  financial.update!(
    semaforo: sem[:semaforo],
    dias_vencido: sem[:dias_vencido],
    health_score: health[:score],
    health_factors: health[:factors],
    sincronizado_en: Time.current
  )

  # ---- Movimientos (estado de cuenta) ----
  saldo = financial.saldo_inicial.to_f
  15.times do |m|
    fecha = (90 - (m * 6)).days.ago
    if m.even?
      tipo = :consumo
      monto = rand(1500..6000).to_f
      saldo -= monto
      concepto = 'Consumo de combustible'
    else
      tipo = :pago
      monto = rand(2000..8000).to_f
      saldo += monto
      concepto = 'Pago recibido'
    end

    EnergyClientMovement.create!(
      account_id: account.id,
      company_id: company.id,
      fecha: fecha,
      tipo: tipo,
      concepto: concepto,
      monto: monto,
      saldo_resultante: saldo.round(2),
      referencia: "REF-#{company.id}-#{format('%03d', m + 1)}",
      estatus: m < 2 ? :pendiente : :realizado
    )
  end

  creados += 1
  puts "#{company.name.to_s.ljust(28)} | #{modalidad.to_s.ljust(8)} | #{profile.to_s.ljust(9)} | semaforo=#{financial.semaforo.to_s.ljust(8)} | salud=#{financial.health_score}%"
end

puts "\n=========================================="
puts "Financials creados:   #{creados}"
puts "Movimientos totales:  #{EnergyClientMovement.where(account_id: account.id).count}"
puts "Salud (min/prom/max): #{EnergyClientFinancial.minimum(:health_score)} / #{EnergyClientFinancial.average(:health_score).to_f.round} / #{EnergyClientFinancial.maximum(:health_score)}"
