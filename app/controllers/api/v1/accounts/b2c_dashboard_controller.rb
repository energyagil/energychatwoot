class Api::V1::Accounts::B2cDashboardController < Api::V1::Accounts::BaseController
  def show
    account = Current.account
    contacts = account.contacts

    render json: {
      operations: build_operations(contacts),
      loyalty: build_loyalty(contacts),
      geography: build_geography(contacts),
      retention: build_retention(contacts),
      trends: build_trends(contacts),
      alerts: build_alerts(contacts),
      date_range: { start_date: parsed_start_date&.iso8601, end_date: parsed_end_date&.iso8601 },
      station_filter: params[:station]
    }
  end

  private

  def parsed_start_date
    @parsed_start_date ||= Date.parse(params[:start_date]) if params[:start_date].present?
  rescue Date::Error
    nil
  end

  def parsed_end_date
    @parsed_end_date ||= Date.parse(params[:end_date]) if params[:end_date].present?
  rescue Date::Error
    nil
  end

  # ── OPERATIONS ──────────────────────────────────────────────────────────
  def build_operations(contacts)
    recargas = extract_recargas(contacts)
    recargas = filter_recargas_by_date(recargas)
    recargas = filter_recargas_by_station(recargas) if params[:station].present?

    total_litros = recargas.sum { |r| r['litros'].to_f }
    total_venta = recargas.sum { |r| r['total'].to_f }
    total_recargas = recargas.size
    ticket_promedio = total_recargas.positive? ? (total_venta / total_recargas) : 0

    # Volume by station
    by_station = recargas.group_by { |r| r['estacion'] }
                         .transform_values { |rs| { litros: rs.sum { |r| r['litros'].to_f }, recargas: rs.size, venta: rs.sum { |r| r['total'].to_f } } }
                         .sort_by { |_k, v| -v[:litros] }
                         .to_h

    # Fuel mix
    by_fuel = recargas.group_by { |r| r['tipo_combustible'] }
                      .transform_values { |rs| { litros: rs.sum { |r| r['litros'].to_f }, recargas: rs.size, venta: rs.sum { |r| r['total'].to_f } } }

    # Average price per liter by fuel type
    fuel_prices = recargas.group_by { |r| r['tipo_combustible'] }
                          .transform_values { |rs| rs.map { |r| r['precio_por_litro'].to_f }.select(&:positive?) }
                          .transform_values { |prices| prices.any? ? (prices.sum / prices.size).round(2) : 0 }

    # Payment method distribution
    by_payment = recargas.group_by { |r| r['metodo_pago'] }
                         .transform_values { |rs| { recargas: rs.size, venta: rs.sum { |r| r['total'].to_f } } }
                         .sort_by { |_k, v| -v[:venta] }
                         .to_h

    stations_with_activity = by_station.keys.size

    {
      total_litros: total_litros.round(1),
      total_venta: total_venta.round(2),
      total_recargas: total_recargas,
      ticket_promedio: ticket_promedio.round(2),
      stations_active: stations_with_activity,
      by_station: by_station,
      by_fuel: by_fuel,
      fuel_prices: fuel_prices,
      by_payment: by_payment
    }
  end

  # ── LOYALTY ─────────────────────────────────────────────────────────────
  def build_loyalty(contacts)
    # Tier distribution
    tiers = contacts.where("additional_attributes->>'loyalty_group' IS NOT NULL")
                    .group("additional_attributes->>'loyalty_group'")
                    .count

    # Segment distribution
    segments = contacts.where("additional_attributes->>'segmento' IS NOT NULL")
                       .group("additional_attributes->>'segmento'")
                       .count

    # Points
    total_litros_acum = contacts.sum("COALESCE((additional_attributes->>'litros_acumulados')::numeric, 0)")
    puntos_emitidos = (total_litros_acum * 1.5).round(0)

    # Canjes
    canjes = extract_canjes(contacts)
    canjes = filter_canjes_by_date(canjes)

    total_puntos_canjeados = canjes.sum { |c| c['puntos_usados'].to_i }
    tasa_canje = puntos_emitidos.positive? ? ((total_puntos_canjeados.to_f / puntos_emitidos) * 100).round(1) : 0

    # Top products redeemed
    top_products = canjes.group_by { |c| c['producto'] }
                         .transform_values { |cs| { canjes: cs.size, puntos: cs.sum { |c| c['puntos_usados'].to_i } } }
                         .sort_by { |_k, v| -v[:canjes] }
                         .first(10)
                         .to_h

    # Contactability
    total_contacts = contacts.count
    with_whatsapp = contacts.where("additional_attributes->>'optin_whatsapp' = 'true'").count
    with_email = contacts.where("email IS NOT NULL AND email != ''").count
    with_phone = contacts.where("phone_number IS NOT NULL AND phone_number != ''").count

    {
      total_registered: total_contacts,
      tiers: tiers,
      segments: segments,
      puntos_emitidos: puntos_emitidos,
      puntos_canjeados: total_puntos_canjeados,
      canjes_count: canjes.size,
      tasa_canje: tasa_canje,
      top_products: top_products,
      contactability: {
        whatsapp_pct: total_contacts.positive? ? ((with_whatsapp.to_f / total_contacts) * 100).round(1) : 0,
        email_pct: total_contacts.positive? ? ((with_email.to_f / total_contacts) * 100).round(1) : 0,
        phone_pct: total_contacts.positive? ? ((with_phone.to_f / total_contacts) * 100).round(1) : 0
      }
    }
  end

  # ── GEOGRAPHY ───────────────────────────────────────────────────────────
  def build_geography(contacts)
    # By postal code
    by_postal = contacts.where("additional_attributes->>'postal_code' IS NOT NULL")
                        .group("additional_attributes->>'postal_code'")
                        .count
                        .sort_by { |_k, v| -v }
                        .first(15)
                        .to_h

    # By favorite station
    by_station = contacts.where("additional_attributes->>'estacion_favorita' IS NOT NULL")
                         .group("additional_attributes->>'estacion_favorita'")
                         .count
                         .sort_by { |_k, v| -v }
                         .to_h

    # By city
    by_city = contacts.where("additional_attributes->>'city' IS NOT NULL")
                      .group("additional_attributes->>'city'")
                      .count
                      .sort_by { |_k, v| -v }
                      .to_h

    total_postal_codes = contacts.where("additional_attributes->>'postal_code' IS NOT NULL")
                                 .distinct
                                 .count("additional_attributes->>'postal_code'")

    {
      by_postal_code: by_postal,
      by_favorite_station: by_station,
      by_city: by_city,
      total_postal_codes: total_postal_codes
    }
  end

  # ── RETENTION ───────────────────────────────────────────────────────────
  def build_retention(contacts)
    today = Date.today

    # Activity buckets based on ultima_recarga
    activos = contacts.where("(additional_attributes->>'ultima_recarga')::date >= ?", today - 30).count
    tibios = contacts.where("(additional_attributes->>'ultima_recarga')::date BETWEEN ? AND ?", today - 60, today - 31).count
    frios = contacts.where("(additional_attributes->>'ultima_recarga')::date BETWEEN ? AND ?", today - 90, today - 61).count
    inactivos = contacts.where("(additional_attributes->>'ultima_recarga')::date < ? OR additional_attributes->>'ultima_recarga' IS NULL", today - 90).count

    total = [activos + tibios + frios + inactivos, 1].max

    # LTV by tier
    ltv_by_tier = {}
    %w[Oro Plata Bronce].each do |tier|
      tier_contacts = contacts.where("additional_attributes->>'loyalty_group' = ?", tier)
      count = tier_contacts.count
      next if count.zero?

      avg_litros = tier_contacts.average("COALESCE((additional_attributes->>'litros_acumulados')::numeric, 0)").to_f
      recargas = extract_recargas(tier_contacts)
      avg_recargas_per_contact = count.positive? ? (recargas.size.to_f / count) : 0

      # Average recarga value
      avg_recarga_value = recargas.any? ? (recargas.sum { |r| r['total'].to_f } / recargas.size) : 0

      ltv_by_tier[tier] = {
        count: count,
        avg_litros_acumulados: avg_litros.round(0),
        avg_recargas: avg_recargas_per_contact.round(1),
        avg_recarga_value: avg_recarga_value.round(2)
      }
    end

    # New contacts this month
    new_this_month = contacts.where('created_at >= ?', today.beginning_of_month).count

    {
      activity: {
        activos: activos,
        tibios: tibios,
        frios: frios,
        inactivos: inactivos,
        activos_pct: ((activos.to_f / total) * 100).round(1),
        tibios_pct: ((tibios.to_f / total) * 100).round(1),
        frios_pct: ((frios.to_f / total) * 100).round(1),
        inactivos_pct: ((inactivos.to_f / total) * 100).round(1)
      },
      ltv_by_tier: ltv_by_tier,
      new_this_month: new_this_month
    }
  end

  # ── TRENDS ──────────────────────────────────────────────────────────────
  def build_trends(contacts)
    recargas = extract_recargas(contacts)
    end_date = parsed_end_date || Date.today
    start_date = parsed_start_date || (end_date - 12.weeks)

    # Weekly volume
    weekly = {}
    recargas.each do |r|
      fecha = Date.parse(r['fecha']) rescue next
      next if fecha < start_date || fecha > end_date

      week_start = fecha.beginning_of_week.iso8601
      weekly[week_start] ||= { litros: 0, recargas: 0, venta: 0 }
      weekly[week_start][:litros] += r['litros'].to_f
      weekly[week_start][:recargas] += 1
      weekly[week_start][:venta] += r['total'].to_f
    end

    # New contacts per week
    new_contacts_weekly = contacts
      .where('created_at >= ? AND created_at <= ?', start_date.beginning_of_day, end_date.end_of_day)
      .group("DATE_TRUNC('week', created_at)")
      .count
      .transform_keys { |k| k.to_date.iso8601 }

    {
      weekly_volume: weekly.sort.to_h,
      new_contacts_weekly: new_contacts_weekly
    }
  end

  # ── ALERTS ──────────────────────────────────────────────────────────────
  def build_alerts(contacts)
    today = Date.today
    alerts = []

    # VIP (Oro) clients inactive 15+ days
    oro_inactive = contacts.where("additional_attributes->>'loyalty_group' = 'Oro'")
                           .where("(additional_attributes->>'ultima_recarga')::date < ?", today - 15)
                           .count
    if oro_inactive.positive?
      alerts << { type: 'warning', message: "#{oro_inactive} clientes Oro sin recargar en 15+ dias", metric: oro_inactive }
    end

    # Stations with volume drop (compare current vs previous month)
    recargas_current = extract_recargas(contacts).select { |r| Date.parse(r['fecha']) rescue nil }.select do |r|
      fecha = Date.parse(r['fecha']) rescue nil
      fecha && fecha >= today.beginning_of_month && fecha <= today
    end
    recargas_prev = extract_recargas(contacts).select do |r|
      fecha = Date.parse(r['fecha']) rescue nil
      fecha && fecha >= (today - 1.month).beginning_of_month && fecha <= (today - 1.month).end_of_month
    end

    current_by_station = recargas_current.group_by { |r| r['estacion'] }.transform_values { |rs| rs.sum { |r| r['litros'].to_f } }
    prev_by_station = recargas_prev.group_by { |r| r['estacion'] }.transform_values { |rs| rs.sum { |r| r['litros'].to_f } }

    prev_by_station.each do |station, prev_vol|
      next if prev_vol.zero?

      current_vol = current_by_station[station] || 0
      change_pct = ((current_vol - prev_vol) / prev_vol * 100).round(1)
      if change_pct < -15
        alerts << { type: 'warning', message: "#{station} bajo #{change_pct.abs}% en volumen vs mes anterior", metric: change_pct }
      end
    end

    # Growing postal codes
    new_by_cp = contacts.where('created_at >= ?', today - 30)
                        .where("additional_attributes->>'postal_code' IS NOT NULL")
                        .group("additional_attributes->>'postal_code'")
                        .count
    new_by_cp.select { |_cp, count| count >= 5 }.each do |cp, count|
      alerts << { type: 'growth', message: "CP #{cp} crece con #{count} nuevos registros en 30 dias", metric: count }
    end

    # Bronce clients ready for upgrade
    bronce_upgrade = contacts.where("additional_attributes->>'loyalty_group' = 'Bronce'")
                             .where("COALESCE((additional_attributes->>'litros_acumulados')::numeric, 0) >= 3000")
                             .count
    if bronce_upgrade.positive?
      alerts << { type: 'opportunity', message: "#{bronce_upgrade} clientes Bronce con 3,000+ litros (candidatos Plata)", metric: bronce_upgrade }
    end

    # WhatsApp opt-in rate
    total = contacts.count
    optin = contacts.where("additional_attributes->>'optin_whatsapp' = 'true'").count
    optin_pct = total.positive? ? ((optin.to_f / total) * 100).round(0) : 0
    if optin_pct >= 60
      alerts << { type: 'opportunity', message: "#{optin_pct}% optin WhatsApp — canal viable para campanas de retencion", metric: optin_pct }
    end

    alerts
  end

  # ── HELPERS ─────────────────────────────────────────────────────────────
  def extract_recargas(contacts)
    contacts.where("additional_attributes->'recargas' IS NOT NULL")
            .pluck(Arel.sql("additional_attributes->'recargas'"))
            .compact
            .flat_map { |r| r.is_a?(Array) ? r : [] }
  end

  def extract_canjes(contacts)
    contacts.where("additional_attributes->'productos_canjeados' IS NOT NULL")
            .pluck(Arel.sql("additional_attributes->'productos_canjeados'"))
            .compact
            .flat_map { |c| c.is_a?(Array) ? c : [] }
  end

  def filter_recargas_by_date(recargas)
    return recargas unless parsed_start_date || parsed_end_date

    recargas.select do |r|
      fecha = Date.parse(r['fecha']) rescue nil
      next false unless fecha

      (parsed_start_date.nil? || fecha >= parsed_start_date) &&
        (parsed_end_date.nil? || fecha <= parsed_end_date)
    end
  end

  def filter_canjes_by_date(canjes)
    return canjes unless parsed_start_date || parsed_end_date

    canjes.select do |c|
      fecha = Date.parse(c['fecha']) rescue nil
      next false unless fecha

      (parsed_start_date.nil? || fecha >= parsed_start_date) &&
        (parsed_end_date.nil? || fecha <= parsed_end_date)
    end
  end

  def filter_recargas_by_station(recargas)
    station = params[:station]
    recargas.select { |r| r['estacion'] == station }
  end
end
