# frozen_string_literal: true

# Run with: rails runner lib/tasks/seed_pipeline.rb
# Creates rich demo data for Pipeline module

account = Account.first
user = account.users.first

# Create additional agents for demo
DEMO_AGENTS = [
  { name: 'Ana García', email: 'ana.garcia@energy.mx' },
  { name: 'Carlos Mendoza', email: 'carlos.mendoza@energy.mx' },
  { name: 'María López', email: 'maria.lopez@energy.mx' },
  { name: 'Roberto Sánchez', email: 'roberto.sanchez@energy.mx' }
].freeze

agents = [user]
DEMO_AGENTS.each do |agent_data|
  u = User.find_or_create_by!(email: agent_data[:email]) do |new_user|
    new_user.name = agent_data[:name]
    new_user.password = 'Password1!'
    new_user.confirmed_at = Time.current
  end
  # Ensure account_user exists
  AccountUser.find_or_create_by!(account: account, user: u) do |au|
    au.role = :agent
  end
  agents << u
end
puts "Agents ready: #{agents.map(&:name).join(', ')}"

pipeline = account.pipelines.first
unless pipeline
  puts 'No pipeline found — create one first.'
  exit
end

stages = pipeline.pipeline_stages.order(:position)
if stages.empty?
  puts 'No stages found — create stages first.'
  exit
end

puts "Seeding pipeline: #{pipeline.name} (#{stages.count} stages)"

# Clean existing data
PipelineActivity.where(pipeline_opportunity: pipeline.pipeline_opportunities).delete_all
PipelineNote.where(pipeline_opportunity: pipeline.pipeline_opportunities).delete_all
pipeline.pipeline_opportunities.delete_all

puts 'Cleaned existing data.'

# Opportunity data — varied across all statuses, priorities, actions
OPPORTUNITIES = [
  # Stage 0 — first stage (Prospecto / lead)
  { name: 'Gasolinera El Triunfo', company: 'Grupo Triunfo SA', value: 450_000, status: :interes_leve, priority: :alta,
    next_action: 'Llamar para agendar visita', next_action_days: -2, custom: { tipo_de_negocio: 'Gasolinera', ubicacion: 'Tijuana, BC', litros_mensuales: 120_000 }, stage_idx: 0 },
  { name: 'Flotilla Transportes León', company: 'Transportes León', value: 280_000, status: :sin_respuesta, priority: :media,
    next_action: 'Reenviar cotización', next_action_days: -5, custom: { tipo_de_negocio: 'Flotilla', ubicacion: 'Mexicali, BC', litros_mensuales: 85_000 }, stage_idx: 0 },
  { name: 'Estación Rosarito Sur', company: 'Combustibles del Pacífico', value: 520_000, status: :en_proceso, priority: :alta,
    next_action: 'Enviar propuesta ejecutiva', next_action_days: 3, custom: { tipo_de_negocio: 'Gasolinera', ubicacion: 'Rosarito, BC', litros_mensuales: 150_000 }, stage_idx: 0 },
  { name: 'Constructora Baja Build', company: 'Baja Build SA', value: 180_000, status: :interes_leve, priority: :baja,
    next_action: 'Dar seguimiento en 2 semanas', next_action_days: 10, custom: { tipo_de_negocio: 'Construcción', ubicacion: 'Ensenada, BC', litros_mensuales: 45_000 }, stage_idx: 0 },

  # Stage 1 — Contactado
  { name: 'Gasolinera Reforma 2000', company: 'Grupo Reforma', value: 620_000, status: :en_proceso, priority: :alta,
    next_action: 'Presentar propuesta al director', next_action_days: 1, custom: { tipo_de_negocio: 'Gasolinera', ubicacion: 'Tijuana, BC', litros_mensuales: 200_000 }, stage_idx: 1 },
  { name: 'Maquiladora Precision Parts', company: 'Precision Parts Inc', value: 340_000, status: :en_proceso, priority: :media,
    next_action: 'Cotizar diesel industrial', next_action_days: -1, custom: { tipo_de_negocio: 'Maquiladora', ubicacion: 'Otay, BC', litros_mensuales: 95_000 }, stage_idx: 1 },
  { name: 'Transportes del Norte', company: 'TDN Logistics', value: 410_000, status: :interes_leve, priority: :alta,
    next_action: 'Agendar reunión con gerente de compras', next_action_days: -3, custom: { tipo_de_negocio: 'Flotilla', ubicacion: 'Tecate, BC', litros_mensuales: 130_000 }, stage_idx: 1 },
  { name: 'Hotel Baja Mar', company: 'Cadena Baja Mar', value: 95_000, status: :sin_respuesta, priority: :baja, next_action: 'Llamar nuevamente',
    next_action_days: -7, custom: { tipo_de_negocio: 'Hotelería', ubicacion: 'Ensenada, BC', litros_mensuales: 20_000 }, stage_idx: 1 },

  # Stage 2 — Propuesta
  { name: 'Gasolinera Otay Express', company: 'Express Fuel SA', value: 780_000, status: :en_proceso, priority: :alta,
    next_action: 'Negociar términos de contrato', next_action_days: 2, custom: { tipo_de_negocio: 'Gasolinera', ubicacion: 'Otay, BC', litros_mensuales: 250_000 }, stage_idx: 2 },
  { name: 'Grúas y Montacargas BC', company: 'GMB Industrial', value: 230_000, status: :en_proceso, priority: :media,
    next_action: 'Enviar contrato revisado', next_action_days: 0, custom: { tipo_de_negocio: 'Industrial', ubicacion: 'Tijuana, BC', litros_mensuales: 70_000 }, stage_idx: 2 },
  { name: 'Autobuses Águila', company: 'Líneas Águila', value: 550_000, status: :en_proceso, priority: :alta,
    next_action: 'Confirmar volumen mensual', next_action_days: -1, custom: { tipo_de_negocio: 'Transporte público', ubicacion: 'Tijuana, BC', litros_mensuales: 180_000 }, stage_idx: 2 },
  { name: 'Estación Valle Dorado', company: 'Gasolineras VD', value: 480_000, status: :interes_leve, priority: :media,
    next_action: 'Presentar benchmark de precios', next_action_days: 5, custom: { tipo_de_negocio: 'Gasolinera', ubicacion: 'Tijuana, BC', litros_mensuales: 140_000 }, stage_idx: 2 },

  # Stage 3 — Negociación
  { name: 'Gasolinera La Mesa Central', company: 'Combustibles Mesa SA', value: 890_000, status: :en_proceso, priority: :alta,
    next_action: 'Firma de contrato pendiente', next_action_days: 1, custom: { tipo_de_negocio: 'Gasolinera', ubicacion: 'Tijuana, BC', litros_mensuales: 300_000 }, stage_idx: 3 },
  { name: 'Minera Baja California', company: 'Grupo Minero BC', value: 1_200_000, status: :en_proceso, priority: :alta,
    next_action: 'Reunión final con CEO', next_action_days: 3, custom: { tipo_de_negocio: 'Minería', ubicacion: 'San Quintín, BC', litros_mensuales: 400_000 }, stage_idx: 3 },
  { name: 'Agrícola Valle de Guadalupe', company: 'AVG Agroindustrial', value: 310_000, status: :en_proceso, priority: :media,
    next_action: 'Revisar contrato con legal', next_action_days: -2, custom: { tipo_de_negocio: 'Agrícola', ubicacion: 'Valle de Guadalupe, BC', litros_mensuales: 90_000 }, stage_idx: 3 },

  # Stage 4 — Cierre (won/lost)
  { name: 'Gasolinera Playas de TJ', company: 'Fuel Plus SA', value: 670_000, status: :cliente, priority: :alta, next_action: nil,
    next_action_days: nil, custom: { tipo_de_negocio: 'Gasolinera', ubicacion: 'Playas de Tijuana, BC', litros_mensuales: 220_000 }, stage_idx: 4 },
  { name: 'Distribuidora Baja Fresh', company: 'Baja Fresh Logistics', value: 350_000, status: :cliente, priority: :media, next_action: nil,
    next_action_days: nil, custom: { tipo_de_negocio: 'Distribución', ubicacion: 'Tijuana, BC', litros_mensuales: 100_000 }, stage_idx: 4 },
  { name: 'Cervecería Insurgente', company: 'Insurgente SA', value: 190_000, status: :cliente, priority: :baja, next_action: nil,
    next_action_days: nil, custom: { tipo_de_negocio: 'Cervecería', ubicacion: 'Tijuana, BC', litros_mensuales: 55_000 }, stage_idx: 4 },
  { name: 'Retail Calimax Logística', company: 'Grupo Calimax', value: 430_000, status: :no_interesado, priority: :media, next_action: nil,
    next_action_days: nil, custom: { tipo_de_negocio: 'Retail', ubicacion: 'Tijuana, BC', litros_mensuales: 60_000 }, stage_idx: 4 },
  { name: 'Pesquera del Pacífico', company: 'Pesquera PP SA', value: 270_000, status: :pausado, priority: :baja, next_action: 'Recontactar en Q3',
    next_action_days: 45, custom: { tipo_de_negocio: 'Pesca', ubicacion: 'Ensenada, BC', litros_mensuales: 75_000 }, stage_idx: 4 },

  # Extra scattered
  { name: 'Servicios Aéreos BC', company: 'AeroBC SA', value: 950_000, status: :en_proceso, priority: :alta,
    next_action: 'Demo de plataforma de tracking', next_action_days: 2, custom: { tipo_de_negocio: 'Aviación', ubicacion: 'Tijuana, BC', litros_mensuales: 350_000 }, stage_idx: 2 },
  { name: 'Universidad CETYS', company: 'CETYS Universidad', value: 120_000, status: :sin_respuesta, priority: :baja,
    next_action: 'Contactar depto. de compras', next_action_days: -10, custom: { tipo_de_negocio: 'Educación', ubicacion: 'Mexicali, BC', litros_mensuales: 30_000 }, stage_idx: 0 }
].freeze

activity_types = %i[call visit info_sent meeting]

OPPORTUNITIES.each_with_index do |opp_data, idx|
  stage = stages[opp_data[:stage_idx] % stages.count]

  next_date = (Date.today + opp_data[:next_action_days] if opp_data[:next_action_days])

  opp = PipelineOpportunity.create!(
    account: account,
    pipeline: pipeline,
    pipeline_stage: stage,
    name: opp_data[:name],
    # company_name is not a column — company is via company_id association
    value: opp_data[:value],
    status: opp_data[:status],
    priority: opp_data[:priority],
    next_action: opp_data[:next_action],
    next_action_date: next_date,
    custom_attributes: opp_data[:custom] || {},
    position: idx,
    assignee_id: agents.sample.id
  )

  # Create random activities (3-12 per opportunity)
  rand(3..12).times do
    PipelineActivity.create!(
      account: account,
      pipeline_opportunity: opp,
      user: user,
      activity_type: activity_types.sample,
      note: [
        'Llamada de seguimiento exitosa',
        'Se envió cotización por email',
        'Visita presencial a oficinas',
        'Reunión vía Zoom de 45 min',
        'Se presentó propuesta comercial',
        'Cliente solicitó más información',
        'Negociación de precios y volumen',
        'Revisión de contrato con legal',
        nil,
        nil
      ].sample,
      created_at: rand(30).days.ago
    )
  end

  # Create 1-3 notes per opportunity
  rand(1..3).times do
    PipelineNote.create!(
      pipeline_opportunity: opp,
      user: user,
      content: [
        "Cliente interesado en contrato anual. Volumen estimado: #{ActiveSupport::NumberHelper.number_to_delimited(opp_data[:custom]&.dig(:litros_mensuales) || 50_000)} L/mes.",
        "Contacto principal: Lic. #{%w[García López Hernández Martínez Rodríguez].sample}. Tel: 664-#{rand(100..999)}-#{rand(1000..9999)}.",
        "Competencia: actualmente compra a #{%w[Pemex BP Shell Mobil G500].sample}. Precio actual $#{rand(20..25)}.#{rand(10..99)}/L.",
        "Urgencia #{%w[alta media baja].sample}. #{%w[Necesita Requiere Solicita].sample} entrega #{%w[semanal quincenal mensual].sample}.",
        "Ubicación: #{opp_data[:custom]&.dig(:ubicacion) || 'Tijuana, BC'}. Acceso para pipa de 20,000L: #{%w[Sí No Pendiente].sample}."
      ].sample,
      created_at: rand(20).days.ago
    )
  end

  puts "  ✓ #{opp.name} (#{opp.status}, #{opp.priority}) — stage: #{stage.name}"
end

puts "\nDone! Created #{OPPORTUNITIES.length} opportunities with activities and notes."
