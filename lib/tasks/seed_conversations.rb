# frozen_string_literal: true

# Run with: rails runner lib/tasks/seed_conversations.rb
# Creates demo Email + WhatsApp inboxes with realistic conversations

$stdout.sync = true

account = Account.first
agents = account.users.where.not(name: nil).limit(5).to_a
main_agent = agents.first

puts "Account: #{account.name} (#{agents.count} agents)"

# ─── Cleanup previous demo conversations ──────────────────────────────
puts 'Cleaning previous demo conversations...'
['Energy Ventas (Email)', 'Energy WhatsApp'].each do |inbox_name|
  inbox = account.inboxes.find_by(name: inbox_name)
  next unless inbox

  conv_ids = inbox.conversations.pluck(:id)
  if conv_ids.any?
    Message.where(conversation_id: conv_ids).delete_all
    Conversation.where(id: conv_ids).delete_all
  end
  # Clean contact_inboxes for this inbox so we can recreate them
  ContactInbox.where(inbox: inbox).delete_all
end

# ─── Helper ───────────────────────────────────────────────────────────
def create_message(conversation, sender, type, content, created_at: Time.current)
  Message.create!(
    account: conversation.account,
    conversation: conversation,
    inbox: conversation.inbox,
    sender: sender,
    message_type: type,
    content: content,
    created_at: created_at
  )
end

# ═══════════════════════════════════════════════════════════════════════
# 1) EMAIL INBOX
# ═══════════════════════════════════════════════════════════════════════
email_channel = Channel::Email.find_or_initialize_by(
  email: 'ventas@energyb2b.mx',
  account_id: account.id
)
email_channel.forward_to_email ||= "#{SecureRandom.hex}@#{account.inbound_email_domain}"
email_channel.save!

email_inbox = Inbox.find_or_create_by!(
  channel: email_channel,
  account: account,
  name: 'Energy Ventas (Email)'
)
puts "✓ Email inbox: #{email_inbox.name}"

# ═══════════════════════════════════════════════════════════════════════
# 2) WHATSAPP INBOX (skip external validations)
# ═══════════════════════════════════════════════════════════════════════
wa_channel = Channel::Whatsapp.find_or_initialize_by(
  phone_number: '+526641234567',
  account_id: account.id
)
wa_channel.provider = 'whatsapp_cloud'
wa_channel.provider_config = {
  'api_key' => 'demo_key_not_real',
  'business_account_id' => 'demo_ba_id',
  'phone_number_id' => 'demo_phone_id',
  'webhook_verify_token' => SecureRandom.hex(16)
}
wa_channel.save!(validate: false) # skip external API validation

wa_inbox = Inbox.find_or_create_by!(
  channel: wa_channel,
  account: account,
  name: 'Energy WhatsApp'
)
puts "✓ WhatsApp inbox: #{wa_inbox.name}"

# ═══════════════════════════════════════════════════════════════════════
# 3) DEMO CONTACTS
# ═══════════════════════════════════════════════════════════════════════
CONTACTS = [
  { name: 'Ing. Ricardo Vega',       email: 'rvega@flotillaleon.mx',        phone: '+526641001001', company_name: 'Transportes León' },
  { name: 'Lic. Patricia Soto',      email: 'psoto@grupotriunfo.com.mx',   phone: '+526641001002', company_name: 'Grupo Triunfo SA' },
  { name: 'Fernando Ruiz',           email: 'fruiz@expressfuel.mx',         phone: '+526641001003', company_name: 'Express Fuel SA' },
  { name: 'Ing. Laura Castillo',     email: 'lcastillo@aerobcsa.com',      phone: '+526641001004', company_name: 'AeroBC SA' },
  { name: 'Marco Torres',            email: 'mtorres@bajabuild.mx',        phone: '+526641001005', company_name: 'Baja Build SA' },
  { name: 'Dra. Gabriela Peña',      email: 'gpena@cetys.edu.mx',          phone: '+526641001006', company_name: 'CETYS Universidad' },
  { name: 'Juan Carlos Ibarra',      email: 'jcibarra@grupominerobc.mx',   phone: '+526641001007', company_name: 'Grupo Minero BC' },
  { name: 'Alejandra Morales',       email: 'amorales@insurgente.mx',      phone: '+526641001008', company_name: 'Insurgente SA' }
].freeze

contacts = CONTACTS.map do |data|
  c = account.contacts.find_or_create_by!(email: data[:email]) do |ct|
    ct.name = data[:name]
    ct.phone_number = data[:phone]
  end
  # Link to company if it exists
  company = begin
    account.companies.find_by('name ILIKE ?', "%#{data[:company_name]}%")
  rescue StandardError
    nil
  end
  c.update(company_id: company.id) if company && c.company_id.nil?
  c
end
puts "✓ #{contacts.count} contacts ready"

# ═══════════════════════════════════════════════════════════════════════
# 4) EMAIL CONVERSATIONS
# ═══════════════════════════════════════════════════════════════════════
puts "\n── Email Conversations ──"

email_conversations = [
  {
    contact_idx: 0, agent_idx: 0, status: :open,
    subject: 'Cotización Diesel — Flotilla Transportes León',
    messages: [
      { type: :incoming, offset_hours: -72,
        text: "Buenos días,\n\nSoy Ricardo Vega, gerente de operaciones de Transportes León. Tenemos una flotilla de 45 unidades (tráilers Freightliner Cascadia) que operan la ruta Mexicali–Tijuana–Ensenada.\n\nActualmente cargamos con Pemex pero estamos evaluando opciones. ¿Podrían enviarnos una cotización para diesel de ultra bajo azufre? El consumo promedio es de 85,000 litros/mes.\n\nQuedo al pendiente.\n\nIng. Ricardo Vega\nTransportes León" },
      { type: :outgoing, offset_hours: -70,
        text: "Estimado Ing. Vega,\n\nGracias por contactarnos. Energy B2B estaría encantado de atender a Transportes León.\n\nPara preparar la cotización necesito confirmar:\n1. ¿Requieren carga en estación o servicio de pipa?\n2. ¿Cuántas unidades cargan diario en promedio?\n3. ¿Tienen preferencia de estación en la ruta?\n\nAdjunto nuestro portafolio de servicios para flotillas.\n\nSaludos cordiales,\nJohn" },
      { type: :incoming, offset_hours: -48,
        text: "John,\n\nGracias por la respuesta rápida.\n\n1. Preferimos carga en estación, pero también necesitaríamos servicio de pipa para nuestra base en Otay (aprox. 20,000 L/semana)\n2. Entre 8 y 12 unidades diarias\n3. Las estaciones de Otay y Playas nos quedan muy bien por la ruta\n\n¿Manejan algún sistema de monitoreo de cargas? Actualmente lo hacemos manual con bitácora.\n\nSaludos,\nRicardo" },
      { type: :outgoing, offset_hours: -46,
        text: "Ing. Vega,\n\nExcelente, con esa información ya puedo armar la propuesta. Puntos clave que incluiré:\n\n• Precio preferencial por volumen (85,000+ L/mes)\n• Servicio de pipa semanal a base Otay\n• Acceso a nuestro sistema de tracking digital — cada operador tiene su app con control de cargas, rendimiento por unidad y alertas\n\nLe envío la cotización formal mañana a primera hora. ¿Le parece bien agendar una llamada el jueves para revisar juntos?\n\nQuedo al pendiente.\nJohn" },
      { type: :incoming, offset_hours: -24,
        text: "Perfecto John, el jueves a las 10am me funciona.\n\nEl tema del tracking digital es muy interesante, justo es algo que necesitamos para controlar el consumo por unidad. Algunos operadores cargan de más.\n\nNos vemos el jueves.\n\nRicardo" }
    ]
  },
  {
    contact_idx: 1, agent_idx: 1, status: :open,
    subject: 'Propuesta Comercial — Gasolinera El Triunfo',
    messages: [
      { type: :outgoing, offset_hours: -96,
        text: "Estimada Lic. Soto,\n\nFue un gusto conocerla en la Expo Energía Tijuana la semana pasada. Como platicamos, le comparto nuestra propuesta comercial para suministro de combustible a Gasolinera El Triunfo.\n\nPuntos principales:\n• Precio preferencial: $23.85/L diesel, $22.10/L regular\n• Entrega garantizada 3 veces por semana\n• Crédito a 15 días\n• Dashboard de control de inventario en tiempo real\n\nAdjunto la propuesta completa en PDF. ¿Cuándo podríamos agendar una reunión con el Lic. Triunfo para presentar los detalles?\n\nAna García\nEnergy B2B" },
      { type: :incoming, offset_hours: -72,
        text: "Ana,\n\nGracias por enviar la propuesta, la revisé con el Lic. Triunfo. Nos parece interesante pero tenemos algunas dudas:\n\n1. El precio del diesel está arriba de lo que nos da nuestro proveedor actual ($23.50). ¿Hay margen para negociar si firmamos contrato anual?\n2. El dashboard suena bien pero necesitamos que se integre con nuestro sistema SAP\n3. ¿Pueden hacer entrega diaria en lugar de 3 veces por semana?\n\nSaludos,\nPatricia Soto" },
      { type: :outgoing, offset_hours: -68,
        text: "Lic. Soto,\n\nGracias por la retroalimentación. Respondo punto por punto:\n\n1. Con contrato anual podemos bajar a $23.45/L en diesel — eso está $0.05 debajo de su precio actual 💪\n2. Nuestro equipo de IT puede hacer la integración con SAP, ya tenemos casos similares. Agendamos una call técnica con su equipo de TI.\n3. Entrega diaria sí es posible, solo ajustaríamos el mínimo por entrega a 8,000L\n\n¿Le parece si nos reunimos la próxima semana? Puedo ir directamente a sus oficinas.\n\nAna García" },
      { type: :incoming, offset_hours: -24,
        text: "Ana,\n\nExcelente respuesta. El precio con contrato anual nos convence.\n\nLa reunión la agendamos para el martes a las 3pm en nuestras oficinas de Zona Río. Te envío la dirección exacta por WhatsApp.\n\nConfirma por favor.\n\nPatricia" }
    ]
  },
  {
    contact_idx: 3, agent_idx: 2, status: :open,
    subject: 'RE: Solicitud de Información — Combustible Aviación',
    messages: [
      { type: :incoming, offset_hours: -120,
        text: "Buen día,\n\nSoy Laura Castillo, directora de operaciones de AeroBC. Estamos buscando proveedor de turbosina (Jet A-1) para nuestra operación de vuelos chárter en el aeropuerto de Tijuana.\n\nConsumo estimado: 350,000 litros/mes\nRequerimiento: certificación de calidad IATA\n\n¿Manejan este tipo de combustible? Si es así, agradecería una reunión para conocer sus capacidades.\n\nIng. Laura Castillo\nAeroBC SA" },
      { type: :outgoing, offset_hours: -116,
        text: "Ing. Castillo,\n\nGracias por contactar a Energy B2B. ¡Qué gusto saber del interés de AeroBC!\n\nSí manejamos Jet A-1 con certificación IATA. Somos uno de los pocos proveedores en la región con esta capacidad.\n\nDado el volumen y la naturaleza del producto, sugiero una reunión presencial para:\n1. Mostrarles nuestra certificación y cadena de custodia\n2. Discutir logística de entrega al aeropuerto\n3. Revisar esquema de precios por volumen\n\n¿Le funcionaría el próximo miércoles? Puedo ir a sus oficinas o recibirlos en nuestra planta.\n\nMaría López\nEnergy B2B" },
      { type: :incoming, offset_hours: -90,
        text: "María,\n\nEl miércoles perfecto, prefiero en su planta para conocer las instalaciones y el proceso de control de calidad. ¿A las 11am?\n\nAdicionalmente, necesitaríamos:\n- Muestra de laboratorio del producto\n- Certificado de origen\n- Referencias de otros clientes de aviación\n\n¿Pueden preparar eso para la visita?\n\nSaludos,\nLaura" },
      { type: :outgoing, offset_hours: -88,
        text: "Ing. Castillo,\n\nConfirmado: miércoles 11am en nuestra planta (Blvd. Industrial #4520, Otay).\n\nTendremos todo listo:\n✓ Muestra certificada de laboratorio\n✓ Certificado de origen y cadena de custodia\n✓ Presentación con 3 referencias de clientes de aviación\n✓ Recorrido por la planta de almacenamiento\n\nLe envío la ubicación exacta en Google Maps. Preguntar por María López en recepción.\n\n¡Nos vemos el miércoles!\nMaría" }
    ]
  },
  {
    contact_idx: 5, agent_idx: 0, status: :resolved,
    subject: 'Cotización Generador — CETYS Universidad',
    messages: [
      { type: :incoming, offset_hours: -240,
        text: "Buenas tardes,\n\nDe parte del departamento de Servicios Generales de CETYS Universidad campus Tijuana, solicitamos cotización para suministro de diesel para nuestros 3 generadores de emergencia.\n\nConsumo estimado: 30,000 litros/mes (varía según temporada de calor)\nEntrega: mensual, pipa de 10,000L\nUbicación: Campus Tijuana, Calzada CETYS\n\nRequerimos factura fiscal y crédito a 30 días.\n\nDra. Gabriela Peña\nCoordinadora de Compras" },
      { type: :outgoing, offset_hours: -236,
        text: "Dra. Peña,\n\nGracias por la solicitud. Es un gusto para Energy B2B poder cotizar para CETYS Universidad.\n\nCotización:\n• Diesel UBA: $23.90/L\n• Entrega en pipa de 10,000L\n• Frecuencia: 3 entregas/mes\n• Factura CFDI 4.0\n• Crédito: 30 días naturales\n\nTotal estimado mensual: $717,000 + IVA\n\nIncluye monitoreo de nivel en sus tanques con nuestro sensor IoT (sin costo adicional).\n\n¿Requieren algún documento adicional para el proceso de compra?\n\nJohn" },
      { type: :incoming, offset_hours: -168,
        text: "John,\n\nGracias por la cotización. Necesitamos los siguientes documentos para integrar el expediente de proveedor:\n\n1. Constancia de situación fiscal\n2. Opinión de cumplimiento SAT positiva\n3. Póliza de seguro de responsabilidad civil\n4. Certificado de calidad del producto\n\nUna vez que tengamos eso, el comité de compras evalúa y en 2 semanas les damos respuesta.\n\nGracias,\nGabriela" },
      { type: :outgoing, offset_hours: -165,
        text: "Dra. Peña,\n\nAdjunto los 4 documentos solicitados:\n\n1. CSF_EnergyB2B_2025.pdf\n2. Opinion_SAT_Mayo2025.pdf\n3. Poliza_RC_2025-2026.pdf\n4. Certificado_Calidad_Diesel.pdf\n\nQuedamos atentos a la resolución del comité. Cualquier información adicional que requieran, con gusto la proporcionamos.\n\nSaludos cordiales,\nJohn" },
      { type: :incoming, offset_hours: -48,
        text: "John,\n\nBuenas noticias: el comité aprobó a Energy B2B como proveedor autorizado de CETYS Universidad. 🎉\n\nEl departamento jurídico les enviará el contrato esta semana para revisión y firma.\n\nLa primera entrega la necesitaríamos para el 1 de junio.\n\nFelicidades,\nGabriela" },
      { type: :outgoing, offset_hours: -46,
        text: "¡Excelente noticia, Dra. Peña! 🎊\n\nGracias por la confianza. Quedamos atentos al contrato y confirmamos la entrega para el 1 de junio sin problema.\n\nEs un placer tenerlos como cliente. Cualquier cosa que necesiten, aquí estamos.\n\nSaludos,\nJohn" }
    ]
  }
]

email_conversations.each do |conv_data|
  contact = contacts[conv_data[:contact_idx]]
  agent = agents[conv_data[:agent_idx]] || main_agent

  # Create contact inbox (use source_id unique per inbox)
  source = contact.email || SecureRandom.hex(8)
  ci = ContactInbox.find_by(inbox: email_inbox, source_id: source)
  ci ||= ContactInbox.create!(contact: contact, inbox: email_inbox, source_id: source)

  conversation = Conversation.create!(
    account: account,
    inbox: email_inbox,
    contact: contact,
    contact_inbox: ci,
    assignee: agent,
    status: conv_data[:status],
    additional_attributes: { 'mail_subject' => conv_data[:subject] }
  )

  conv_data[:messages].each do |msg|
    sender = msg[:type] == :incoming ? contact : agent
    create_message(
      conversation, sender, msg[:type], msg[:text],
      created_at: Time.current + msg[:offset_hours].hours
    )
  end

  puts "  ✉ #{conv_data[:subject]} (#{conv_data[:messages].count} msgs, #{conv_data[:status]})"
end

# ═══════════════════════════════════════════════════════════════════════
# 5) WHATSAPP CONVERSATIONS
# ═══════════════════════════════════════════════════════════════════════
puts "\n── WhatsApp Conversations ──"

wa_conversations = [
  {
    contact_idx: 2, agent_idx: 3, status: :open,
    messages: [
      { type: :incoming, offset_hours: -8,
        text: 'Hola buenas tardes, soy Fernando Ruiz de Express Fuel. Les marcaron ayer pero no me pudieron comunicar 📞' },
      { type: :outgoing, offset_hours: -7.5,
        text: '¡Hola Fernando! Sí, te marcó Roberto del equipo de ventas. Era para darle seguimiento a la cotización que enviamos la semana pasada para la estación Otay Express. ¿Tuviste oportunidad de revisarla?' },
      { type: :incoming, offset_hours: -7,
        text: 'Sí la revisé con mi socio. Nos interesa mucho pero tenemos una duda: ¿el precio de $23.60 por litro incluye el servicio de monitoreo de tanques?' },
      { type: :outgoing, offset_hours: -6.5,
        text: "Correcto Fernando, el precio ya incluye:\n\n✅ Suministro de diesel y gasolina\n✅ Monitoreo IoT de niveles de tanque\n✅ Dashboard en tiempo real\n✅ Alertas automáticas cuando baje al 20%\n\nEs un servicio integral, no hay costos ocultos 👍" },
      { type: :incoming, offset_hours: -6,
        text: 'Órale muy bien. Y otra cosa, ¿en cuánto tiempo pueden instalar los sensores?' },
      { type: :outgoing, offset_hours: -5.5,
        text: "La instalación de sensores toma 1 día hábil. Normalmente agendamos para un martes o miércoles para no afectar el flujo de venta del fin de semana.\n\n¿Quieres que agendemos una visita técnica esta semana para hacer el levantamiento?" },
      { type: :incoming, offset_hours: -5,
        text: 'Sí porfa, el jueves me funcionaría. En la mañana de preferencia' },
      { type: :outgoing, offset_hours: -4.5,
        text: "Perfecto, agendado: jueves a las 9am en Estación Otay Express.\n\nVa Roberto (nuestro técnico) junto con Carlos del equipo comercial para cerrar detalles del contrato.\n\n¿Me confirmas la dirección exacta? 📍" },
      { type: :incoming, offset_hours: -4,
        text: 'Blvd. Bellas Artes 3402, Otay. Pregunten por mí en la oficina de atrás 👋' },
      { type: :outgoing, offset_hours: -3.5,
        text: 'Anotado Fernando. Te mando recordatorio el miércoles en la tarde. ¡Gracias y nos vemos el jueves! 🤝' }
    ]
  },
  {
    contact_idx: 4, agent_idx: 2, status: :open,
    messages: [
      { type: :incoming, offset_hours: -48,
        text: 'Buenas tardes, soy Marco Torres de Baja Build. Nos urge diesel para la obra del libramiento Rosarito. ¿Pueden surtir esta semana?' },
      { type: :outgoing, offset_hours: -47,
        text: 'Hola Marco, claro que sí. ¿Cuántos litros necesitan y en qué dirección es la obra?' },
      { type: :incoming, offset_hours: -46.5,
        text: 'Necesitamos 15,000 litros. La obra está en km 28 de la carretera libre TJ-Rosarito. Hay acceso para pipa grande' },
      { type: :outgoing, offset_hours: -46,
        text: "Perfecto Marco. Te confirmo:\n\n🚛 15,000 L de diesel UBA\n📍 Km 28 carretera libre TJ-Rosarito\n💰 $23.85/L = $357,750 + IVA\n📅 Entrega: jueves antes de las 8am\n\n¿Necesitan factura a nombre de Baja Build SA de CV?" },
      { type: :incoming, offset_hours: -45,
        text: 'Si correcto, factura a Baja Build SA de CV, RFC BBU190315XX9. ¿Aceptan transferencia?' },
      { type: :outgoing, offset_hours: -44.5,
        text: "Sí, transferencia está bien. Te comparto los datos bancarios:\n\n🏦 Energy B2B SA de CV\n📌 BBVA\n📝 Cuenta: 0123456789\n📝 CLABE: 012020001234567890\n\nCon el comprobante de transferencia programamos la entrega inmediatamente 👌" },
      { type: :incoming, offset_hours: -24,
        text: 'Listo María, ya hicimos la transferencia. Te mando el comprobante 📎' },
      { type: :outgoing, offset_hours: -23,
        text: "Recibido Marco ✅\n\nLa pipa sale mañana jueves a las 6am, llega a la obra antes de las 8am como lo solicitaste.\n\nEl chofer se llama Héctor, te va a marcar cuando esté a 15 min de llegar.\n\n¿Algo más que necesiten?" },
      { type: :incoming, offset_hours: -22.5,
        text: 'Perfecto, muchas gracias María. Probablemente necesitemos otro pedido la próxima semana. Les aviso 👍' },
      { type: :outgoing, offset_hours: -22,
        text: "¡Claro Marco! Aquí estamos para lo que necesiten. Si van a tener pedidos recurrentes, te recomiendo que veamos un contrato mensual — les sale mejor precio por volumen. \n\nLo platicamos la próxima semana. ¡Buen día! 🙌" }
    ]
  },
  {
    contact_idx: 6, agent_idx: 0, status: :open,
    messages: [
      { type: :incoming, offset_hours: -4,
        text: 'Buena tarde, Juan Carlos Ibarra de Grupo Minero BC. El Ing. Vega de Transportes León me recomendó contactarlos' },
      { type: :outgoing, offset_hours: -3.5,
        text: '¡Hola Juan Carlos! Qué gusto, Ricardo es un gran cliente nuestro. ¿En qué podemos apoyarte?' },
      { type: :incoming, offset_hours: -3,
        text: 'Tenemos operación minera en San Quintín. Usamos maquinaria pesada CAT y Komatsu. El consumo es alto: unos 400,000 litros de diesel al mes' },
      { type: :outgoing, offset_hours: -2.5,
        text: "Wow, ese es un volumen importante 💪\n\nPara una operación de ese tamaño puedo ofrecerte:\n\n• Precio industrial preferencial\n• Tanque de almacenamiento en sitio (20,000L o 40,000L)\n• Entregas programadas 2-3 veces por semana\n• Sistema de despacho con control por operador\n• Reportes mensuales de consumo por equipo\n\n¿Te interesaría una visita para conocer la operación y hacer un levantamiento?" },
      { type: :incoming, offset_hours: -2,
        text: 'Sí me interesa mucho. Pero San Quintín está a 3 horas de Tijuana, ¿no es problema la distancia para las entregas?' },
      { type: :outgoing, offset_hours: -1.5,
        text: "Para nada Juan Carlos. Tenemos pipas que cubren toda la ruta de Baja California, incluyendo San Quintín y hasta San Felipe.\n\nDe hecho tenemos otro cliente minero en la zona, así que ya hacemos esa ruta regularmente.\n\n¿Qué día te funciona para la visita? Puedo ir yo personalmente con nuestro ingeniero de campo 🚗" },
      { type: :incoming, offset_hours: -1,
        text: 'La próxima semana me funciona, martes o miércoles. Te mando la ubicación exacta del campamento minero por maps' },
      { type: :outgoing, offset_hours: -0.5,
        text: "Perfecto, agendemos el martes. Me mandas la ubicación y yo confirmo con el ingeniero.\n\nMientras tanto te voy preparando una propuesta preliminar basada en el volumen que mencionas. La revisamos in situ.\n\n¡Gracias por la confianza Juan Carlos! 🤝" }
    ]
  },
  {
    contact_idx: 7, agent_idx: 1, status: :resolved,
    messages: [
      { type: :incoming, offset_hours: -168,
        text: 'Hola Ana, soy Alejandra de Cervecería Insurgente. Necesitamos renovar nuestro contrato de diesel que vence este mes' },
      { type: :outgoing, offset_hours: -167,
        text: "¡Hola Ale! Claro, ya tenía en el calendario la renovación. Tu contrato actual es por 55,000 L/mes a $23.70/L.\n\nPara la renovación te ofrezco:\n📉 Nuevo precio: $23.45/L (por buen historial de pago)\n📅 Contrato: 12 meses\n📦 Mismo esquema de entrega semanal\n\n¿Les funciona?" },
      { type: :incoming, offset_hours: -144,
        text: 'Nos funciona perfecto Ana. Pero este año vamos a crecer — estamos abriendo la nueva planta en Otay. El consumo subirá a unos 80,000 L/mes' },
      { type: :outgoing, offset_hours: -143,
        text: "¡Qué buena noticia! Felicidades por la expansión 🎉\n\nCon 80,000 L/mes puedo bajar aún más:\n📉 $23.20/L \n🏭 Entrega dividida: 2 entregas/semana a planta Tijuana + 1 entrega/semana a nueva planta Otay\n\nTotal estimado mensual: $1,856,000 + IVA\n\n¿Quieres que les envíe el contrato actualizado?" },
      { type: :incoming, offset_hours: -120,
        text: 'Si porfa, envía el contrato. Se lo paso a nuestro abogado esta semana y la próxima les confirmamos para firmar' },
      { type: :outgoing, offset_hours: -119,
        text: "Enviado por email Ale ✉️\n\nContrato Energy B2B – Cervecería Insurgente 2025-2026\n80,000 L/mes | $23.20/L | 12 meses\n\nCualquier duda del contrato me marcas. ¡Éxito con la nueva planta! 🍺🙌" },
      { type: :incoming, offset_hours: -48,
        text: 'Ana! Ya firmó el abogado. Te mando el contrato firmado. ¿Cuándo arrancamos con la nueva planta?' },
      { type: :outgoing, offset_hours: -47,
        text: "¡Listo Ale! Contrato recibido y procesado ✅\n\nPrimera entrega a planta nueva Otay: próximo lunes\nPrimera entrega a planta TJ: miércoles como siempre\n\nTodo listo, gracias por seguir confiando en Energy B2B 💪🍺" }
    ]
  }
]

wa_conversations.each do |conv_data|
  contact = contacts[conv_data[:contact_idx]]
  agent = agents[conv_data[:agent_idx]] || main_agent

  # WhatsApp source_id must be digits only (no + sign)
  source = (contact.phone_number || '').gsub(/\D/, '')
  source = SecureRandom.hex(8) if source.blank?
  ci = ContactInbox.find_by(inbox: wa_inbox, source_id: source)
  ci ||= ContactInbox.create!(contact: contact, inbox: wa_inbox, source_id: source)

  conversation = Conversation.create!(
    account: account,
    inbox: wa_inbox,
    contact: contact,
    contact_inbox: ci,
    assignee: agent,
    status: conv_data[:status]
  )

  conv_data[:messages].each do |msg|
    sender = msg[:type] == :incoming ? contact : agent
    create_message(
      conversation, sender, msg[:type], msg[:text],
      created_at: Time.current + msg[:offset_hours].hours
    )
  end

  puts "  📱 #{contact.name} (#{conv_data[:messages].count} msgs, #{conv_data[:status]})"
end

puts "\n✅ Done! Created #{email_conversations.count} email + #{wa_conversations.count} WhatsApp conversations."
puts "   Email inbox: #{email_inbox.name}"
puts "   WhatsApp inbox: #{wa_inbox.name}"
