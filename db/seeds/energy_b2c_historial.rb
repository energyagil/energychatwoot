# Seed de historial de recargas y productos canjeados para contactos B2C
# Correr con: bundle exec rails runner db/seeds/energy_b2c_historial.rb

account = Account.find(2)

estaciones = [
  'Energy Gasolinera Otay',
  'Energy Gasolinera Playas',
  'Energy Gasolinera Mesa de Otay',
  'Energy Gasolinera Zona Rio',
  'Energy Gasolinera Insurgentes',
  'Energy Gasolinera Sánchez Taboada',
  'Energy Gasolinera La Mesa',
  'Energy Gasolinera Alamar'
]

tipos_combustible = [
  { tipo: 'Magna',   precio_base: 23.45 },
  { tipo: 'Magna',   precio_base: 23.45 },
  { tipo: 'Magna',   precio_base: 23.45 },
  { tipo: 'Magna',   precio_base: 23.72 },
  { tipo: 'Premium', precio_base: 25.80 },
  { tipo: 'Premium', precio_base: 26.10 },
  { tipo: 'Diesel',  precio_base: 22.10 }
]

metodos_pago = ['Efectivo', 'Efectivo', 'Tarjeta de débito', 'Tarjeta de crédito', 'Transferencia']

productos_catalogo = [
  { nombre: 'Aceite Bardhal 1L',         puntos: 500 },
  { nombre: 'Anticongelante 30',          puntos: 350 },
  { nombre: 'Gasolina Gratis 5L',         puntos: 600 },
  { nombre: 'Limpiador de Inyectores',    puntos: 450 },
  { nombre: 'Aditivo para Gasolina',      puntos: 300 },
  { nombre: 'Toalla absorbente',          puntos: 200 },
  { nombre: 'Desengrasante multiusos',    puntos: 250 },
  { nombre: 'Aromatizante para auto',     puntos: 150 }
]

updated = 0

account.contacts.each do |contact|
  num_recargas = rand(6..14)
  recargas = []

  num_recargas.times do
    dias_atras  = rand(1..365)
    fecha       = (Date.today - dias_atras).strftime('%Y-%m-%d')
    combustible = tipos_combustible.sample
    litros      = (rand(150..750) / 10.0).round(2)
    variacion   = rand(-20..20) / 100.0
    precio      = (combustible[:precio_base] + variacion).round(2)
    total       = (litros * precio).round(2)

    recargas << {
      fecha: fecha,
      estacion: estaciones.sample,
      tipo_combustible: combustible[:tipo],
      litros: litros,
      precio_por_litro: precio,
      total: total,
      metodo_pago: metodos_pago.sample
    }
  end

  recargas.sort_by! { |r| r[:fecha] }.reverse!

  num_canjes = rand(1..4)
  productos_canjeados = []

  num_canjes.times do
    dias_atras = rand(15..320)
    fecha      = (Date.today - dias_atras).strftime('%Y-%m-%d')
    producto   = productos_catalogo.sample

    productos_canjeados << {
      fecha: fecha,
      producto: producto[:nombre],
      puntos_usados: producto[:puntos],
      estacion: estaciones.sample
    }
  end

  productos_canjeados.sort_by! { |p| p[:fecha] }.reverse!

  attrs = (contact.additional_attributes || {}).merge(
    recargas: recargas,
    productos_canjeados: productos_canjeados
  )

  contact.update!(additional_attributes: attrs)
  updated += 1
  puts "✓ #{contact.name.ljust(30)} | #{num_recargas.to_s.rjust(2)} recargas | #{num_canjes} canjes"
end

puts "\n=========================================="
puts "Contactos actualizados: #{updated}"
puts "Total en cuenta B2C:    #{account.contacts.count}"
