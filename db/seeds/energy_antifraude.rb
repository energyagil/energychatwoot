# Seed de antifraude (MOCK) - Energy.
# Correr con: bundle exec rails runner db/seeds/energy_antifraude.rb
#
# Marca algunos contactos como despachadores, inyecta patrones de consumo
# anomalos (farmeo de puntos) y corre la deteccion para generar alertas.

account = Account.find(2) # Energy B2C
ESTACIONES = ['Energy Centro', 'Energy Otay', 'Energy Playas', 'Energy La Mesa', 'Energy Río Tijuana'].freeze

def build_recarga(dias, estacion)
  litros = rand(45..95).to_f
  precio = 23.0
  {
    'fecha' => (Date.current - dias).strftime('%Y-%m-%d'), 'estacion' => estacion,
    'tipo_combustible' => %w[Magna Premium Diesel].sample, 'litros' => litros,
    'precio_por_litro' => precio, 'total' => (litros * precio).round(2), 'metodo_pago' => 'Contado'
  }
end

# Patron de farmeo: muchas cargas recientes, varias estaciones el mismo dia,
# y un pico fuerte vs el mes anterior.
def patron_anomalo(estaciones)
  recargas = []
  16.times { recargas << build_recarga(rand(0..6), estaciones.sample) } # frecuencia alta (7d)
  [1, 3].each { |dia| estaciones.each { |est| recargas << build_recarga(dia, est) } } # multi-estacion
  3.times { recargas << build_recarga(rand(31..45), estaciones.first) } # base mes anterior (pico)
  recargas
end

contactos = account.contacts.order(:id).to_a

# 3 despachadores con patron anomalo
despachadores = contactos.first(3)
despachadores.each_with_index do |contact, i|
  attrs = contact.additional_attributes || {}
  attrs['es_despachador'] = true
  attrs['estacion_asignada'] = ESTACIONES[i % ESTACIONES.size]
  attrs['recargas'] = patron_anomalo(ESTACIONES)
  attrs['litros_acumulados'] = attrs['recargas'].sum { |r| r['litros'] }.round(2)
  contact.update!(additional_attributes: attrs)
  puts "despachador marcado: #{contact.name} (#{attrs['estacion_asignada']})"
end

# 1 cliente normal con volumen atipicamente alto (anomalia no-despachador)
normal = contactos[5]
if normal
  attrs = normal.additional_attributes || {}
  attrs['es_despachador'] = false
  recargas = []
  45.times { recargas << build_recarga(rand(0..28), ESTACIONES.sample) }
  attrs['recargas'] = recargas
  attrs['litros_acumulados'] = recargas.sum { |r| r['litros'] }.round(2)
  normal.update!(additional_attributes: attrs)
  puts "cliente normal con volumen alto: #{normal.name}"
end

# Correr la deteccion
EnergyFraudAlert.where(account_id: account.id).delete_all
Commercial::AccountFraudScanJob.perform_now(account_id: account.id)

puts "\n=========================================="
puts "Alertas generadas: #{EnergyFraudAlert.where(account_id: account.id).count}"
puts "Por tipo: #{EnergyFraudAlert.where(account_id: account.id).group(:tipo).count}"
puts "Por severidad: #{EnergyFraudAlert.where(account_id: account.id).group(:severidad).count}"
