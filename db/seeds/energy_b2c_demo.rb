# Seed de contactos demo B2C - Energy Grupo Gasolinero - Tijuana
# Correr con: bundle exec rails runner db/seeds/energy_b2c_demo.rb

account = Account.find(2) # Energy B2C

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

contactos = [
  { name: 'Carlos Mendoza Ruiz',       phone: '+526641234001', email: 'carlos.mendoza@gmail.com' },
  { name: 'María Fernández López',      phone: '+526641234002', email: 'maria.fernandez@hotmail.com' },
  { name: 'José Ramírez Torres',        phone: '+526641234003', email: 'jose.ramirez@gmail.com' },
  { name: 'Ana Gómez Castillo',         phone: '+526641234004', email: 'ana.gomez@yahoo.com' },
  { name: 'Luis Hernández Vega',        phone: '+526641234005', email: 'luis.hernandez@gmail.com' },
  { name: 'Patricia Morales Soto',      phone: '+526641234006', email: 'patricia.morales@gmail.com' },
  { name: 'Roberto Jiménez Cruz',       phone: '+526641234007', email: 'roberto.jimenez@outlook.com' },
  { name: 'Sandra Flores Reyes',        phone: '+526641234008', email: 'sandra.flores@gmail.com' },
  { name: 'Miguel Ángel Díaz Peña',     phone: '+526641234009', email: 'miguel.diaz@gmail.com' },
  { name: 'Laura Martínez Ríos',        phone: '+526641234010', email: 'laura.martinez@hotmail.com' },
  { name: 'Eduardo Sánchez Leal',       phone: '+526641234011', email: 'eduardo.sanchez@gmail.com' },
  { name: 'Verónica Castro Núñez',      phone: '+526641234012', email: 'veronica.castro@gmail.com' },
  { name: 'Fernando Ortega Ibarra',     phone: '+526641234013', email: 'fernando.ortega@yahoo.com' },
  { name: 'Claudia Vargas Montes',      phone: '+526641234014', email: 'claudia.vargas@gmail.com' },
  { name: 'Alejandro Rojas Medina',     phone: '+526641234015', email: 'alejandro.rojas@gmail.com' },
  { name: 'Gabriela Aguilar Ponce',     phone: '+526641234016', email: 'gabriela.aguilar@hotmail.com' },
  { name: 'Ricardo Gutiérrez Salas',    phone: '+526641234017', email: 'ricardo.gutierrez@gmail.com' },
  { name: 'Mónica Delgado Espinoza',    phone: '+526641234018', email: 'monica.delgado@gmail.com' },
  { name: 'Arturo Ramírez Pedraza',     phone: '+526641234019', email: 'arturo.ramirez@outlook.com' },
  { name: 'Silvia Mendez Uribe',        phone: '+526641234020', email: 'silvia.mendez@gmail.com' },
  { name: 'Jorge Alberto Lara Bernal',  phone: '+526641234021', email: 'jorge.lara@gmail.com' },
  { name: 'Diana Ávila Contreras',      phone: '+526641234022', email: 'diana.avila@yahoo.com' },
  { name: 'Héctor Pacheco Trujillo',    phone: '+526641234023', email: 'hector.pacheco@gmail.com' },
  { name: 'Norma Estrada Villanueva',   phone: '+526641234024', email: 'norma.estrada@hotmail.com' },
  { name: 'Óscar Fuentes Sandoval',     phone: '+526641234025', email: 'oscar.fuentes@gmail.com' }
]

created = 0
skipped = 0

contactos.each_with_index do |datos, _i|
  ubicacion = colonias_tijuana.sample
  estacion  = estaciones.sample
  grupo     = grupos_lealtad.sample
  segmento  = segmentos.sample
  litros    = rand(200..8000)
  optin     = [true, false].sample

  existing = account.contacts.find_by(phone_number: datos[:phone])
  if existing
    skipped += 1
    next
  end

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
      optin_whatsapp: optin
    }
  )

  created += 1
  puts "✓ #{contact.name} | #{grupo} | #{estacion}"
end

puts "\n=========================================="
puts "Contactos creados: #{created}"
puts "Contactos omitidos (ya existían): #{skipped}"
puts "Total en cuenta B2C: #{account.contacts.count}"
