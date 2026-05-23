# Seed de contactos demo B2B - Energy Grupo Gasolinero - Tijuana
# Correr con: bundle exec rails runner db/seeds/energy_b2b_demo.rb

account = Account.find(1) # Energy B2B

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

grupos_lealtad = %w[Oro Plata Bronce]

segmentos = %w[Frecuente Ocasional Nuevo]

colonias_tijuana = [
  { colonia: 'Zona Río', cp: '22010' },
  { colonia: 'Playas de Tijuana', cp: '22200' },
  { colonia: 'Otay', cp: '22430' },
  { colonia: 'La Mesa', cp: '22106' },
  { colonia: 'Sanchez Taboada', cp: '22145' },
  { colonia: 'Hipódromo', cp: '22020' },
  { colonia: 'Insurgentes', cp: '22060' },
  { colonia: 'Chapultepec', cp: '22040' },
  { colonia: 'El Florido', cp: '22235' },
  { colonia: 'Alamar', cp: '22116' }
]

tipos_combustible = [
  { tipo: 'Magna',   precio_base: 23.45 },
  { tipo: 'Magna',   precio_base: 23.45 },
  { tipo: 'Magna',   precio_base: 23.72 },
  { tipo: 'Premium', precio_base: 25.80 },
  { tipo: 'Premium', precio_base: 26.10 },
  { tipo: 'Diesel',  precio_base: 22.10 },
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

contactos = [
  { name: 'Ricardo Valenzuela Ochoa',       phone: '+526641235001', email: 'r.valenzuela@transportesvgo.com' },
  { name: 'Martha Dueñas Cárdenas',         phone: '+526641235002', email: 'martha.duenas@logisticabaja.mx' },
  { name: 'Sergio Armando Beltrán Ríos',    phone: '+526641235003', email: 'sbeltran@constructoranorte.com' },
  { name: 'Lucía Pérez Santana',            phone: '+526641235004', email: 'lucia.perez@flotillastj.com' },
  { name: 'Enrique Duarte Maldonado',       phone: '+526641235005', email: 'eduarte@grupoduarte.mx' },
  { name: 'Rosa María Figueroa Valdez',     phone: '+526641235006', email: 'rfigueroa@distribuidorabaja.com' },
  { name: 'Andrés Coronado Luján',          phone: '+526641235007', email: 'a.coronado@paqueteriarapida.mx' },
  { name: 'Cecilia Moreno Quintero',        phone: '+526641235008', email: 'cmoreno@alimexfrontera.com' },
  { name: 'Javier Ibarra Solís',            phone: '+526641235009', email: 'jibarra@maquiladorastj.com' },
  { name: 'Teresa Ochoa Noriega',           phone: '+526641235010', email: 'tochoa@serviciosintegralesnw.mx' },
  { name: 'Raúl Acosta Bermúdez',           phone: '+526641235011', email: 'racosta@ferreteriaindustrial.com' },
  { name: 'Adriana Salcido Parra',          phone: '+526641235012', email: 'asalcido@mudanzasbaja.mx' },
  { name: 'Francisco Javier Luna Espinoza', phone: '+526641235013', email: 'fjluna@agroserviciosnorte.com' },
  { name: 'Graciela Tamayo Ruelas',         phone: '+526641235014', email: 'gtamayo@clinicasaludtj.com' },
  { name: 'Martín Alonso Navarro Gil',      phone: '+526641235015', email: 'mnavarro@techparktijuana.mx' },
  { name: 'Irma Castellanos Duarte',        phone: '+526641235016', email: 'icastellanos@caborefrigerados.com' },
  { name: 'Pedro Zúñiga Contreras',         phone: '+526641235017', email: 'pzuniga@materialesconstruye.mx' },
  { name: 'Yolanda Guerrero Montaño',       phone: '+526641235018', email: 'yguerrero@hotelrealbaja.com' },
  { name: 'Óscar Tapia Villaseñor',         phone: '+526641235019', email: 'otapia@embotelladorafrontera.mx' },
  { name: 'Alma Delia Rentería Soto',       phone: '+526641235020', email: 'arenteria@grupoescolar.com' },
  { name: 'Ramón Elizalde Fuentes',         phone: '+526641235021', email: 'relizalde@autopartestj.mx' },
  { name: 'Carmen Estela Vizcarra López',   phone: '+526641235022', email: 'cvizcarra@farmaciasvida.com' },
  { name: 'Hugo Armenta Robles',            phone: '+526641235023', email: 'harmenta@excavacionesbaja.mx' },
  { name: 'Leticia Montes de Oca Peña',     phone: '+526641235024', email: 'lmontes@inmobiliariapacific.com' },
  { name: 'Guillermo Rosas Talamantes',     phone: '+526641235025', email: 'grosas@tallermecanicogt.mx' }
]

created = 0
skipped = 0

contactos.each_with_index do |datos, _i|
  ubicacion = colonias_tijuana.sample
  estacion  = estaciones.sample
  grupo     = grupos_lealtad.sample
  segmento  = segmentos.sample
  litros    = rand(500..15_000)
  optin     = [true, false].sample

  existing = account.contacts.find_by(phone_number: datos[:phone])
  if existing
    skipped += 1
    next
  end

  # Generar recargas
  num_recargas = rand(8..16)
  recargas = []
  num_recargas.times do
    dias_atras  = rand(1..365)
    fecha       = (Date.today - dias_atras).strftime('%Y-%m-%d')
    combustible = tipos_combustible.sample
    l           = (rand(200..900) / 10.0).round(2)
    variacion   = rand(-20..20) / 100.0
    precio      = (combustible[:precio_base] + variacion).round(2)
    total       = (l * precio).round(2)
    recargas << {
      fecha: fecha, estacion: estaciones.sample, tipo_combustible: combustible[:tipo],
      litros: l, precio_por_litro: precio, total: total, metodo_pago: metodos_pago.sample
    }
  end
  recargas.sort_by! { |r| r[:fecha] }.reverse!

  # Generar canjes
  num_canjes = rand(1..5)
  productos_canjeados = []
  num_canjes.times do
    dias_atras = rand(15..320)
    fecha      = (Date.today - dias_atras).strftime('%Y-%m-%d')
    producto   = productos_catalogo.sample
    productos_canjeados << {
      fecha: fecha, producto: producto[:nombre],
      puntos_usados: producto[:puntos], estacion: estaciones.sample
    }
  end
  productos_canjeados.sort_by! { |p| p[:fecha] }.reverse!

  # Calcular puntos
  puntos_gastados    = productos_canjeados.sum { |p| p[:puntos_usados] }
  puntos_disponibles = [(litros * 1.5).to_i - puntos_gastados, 0].max
  ultima_recarga     = recargas.first&.dig(:fecha)

  contact = account.contacts.create!(
    name: datos[:name],
    phone_number: datos[:phone],
    email: datos[:email],
    location: "#{ubicacion[:colonia]}, Tijuana, B.C.",
    additional_attributes: {
      city: 'Tijuana',
      country: 'México',
      country_code: 'MX',
      postal_code: ubicacion[:cp],
      loyalty_group: grupo,
      segmento: segmento,
      estacion_favorita: estacion,
      litros_acumulados: litros,
      optin_whatsapp: optin,
      recargas: recargas,
      productos_canjeados: productos_canjeados,
      puntos_disponibles: puntos_disponibles,
      ultima_recarga: ultima_recarga
    }
  )

  created += 1
  puts "✓ #{contact.name.ljust(38)} | #{grupo.ljust(6)} | #{puntos_disponibles.to_s.rjust(6)} pts | #{num_recargas} recargas | #{num_canjes} canjes"
end

puts "\n=========================================="
puts "Contactos creados: #{created}"
puts "Contactos omitidos (ya existían): #{skipped}"
puts "Total en cuenta B2B: #{account.contacts.count}"
