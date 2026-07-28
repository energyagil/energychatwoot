module Commercial
  # Arma el payload financiero/comercial de una empresa para la ficha del CRM:
  # snapshot de credito, semaforo, salud comercial, comparativo mensual y
  # comportamiento de consumo. El semaforo y la salud se calculan en vivo para
  # que la ficha siempre este actualizada (el job nocturno los persiste para la
  # lista de clientes).
  class CompanyOverviewService
    MESES_COMPARATIVO = 6

    def initialize(owner)
      @owner = owner
      @financial = owner.financial
    end

    def call
      return { financial: nil, semaforo: nil, health_score: nil } if @financial.nil?

      semaforo = SemaforoService.new(@financial).call
      health = HealthScoreService.new(@owner, financial: @financial).call

      {
        financial: financial_payload,
        semaforo: semaforo[:semaforo],
        dias_vencido: semaforo[:dias_vencido],
        health_score: health[:score],
        health_factors: health[:factors],
        comparativo_mensual: comparativo_mensual,
        comportamiento: comportamiento(health[:factors])
      }
    end

    private

    def financial_payload
      @financial.slice(
        :id, :modalidad, :fecha_alta, :moneda, :saldo_inicial, :linea_credito,
        :saldo_disponible, :saldo_pendiente, :consumo_mes_litros, :consumo_mes_importe,
        :proximo_vencimiento, :sincronizado_en
      )
    end

    def recargas
      @recargas ||= @owner.contacts
                            .pluck(Arel.sql("additional_attributes->'recargas'"))
                            .compact
                            .flatten
                            .select { |r| r.is_a?(Hash) }
    end

    def parse_date(value)
      Date.parse(value.to_s)
    rescue ArgumentError, TypeError
      nil
    end

    def comparativo_mensual
      buckets = {}
      (0...MESES_COMPARATIVO).each do |i|
        month = i.months.ago.beginning_of_month.to_date
        buckets[month.strftime('%Y-%m')] = { periodo: month.strftime('%Y-%m'), litros: 0.0, importe: 0.0, recargas: 0 }
      end

      recargas.each do |recarga|
        date = parse_date(recarga['fecha'])
        next if date.nil?

        key = date.strftime('%Y-%m')
        next unless buckets.key?(key)

        buckets[key][:litros] += recarga['litros'].to_f
        buckets[key][:importe] += recarga['total'].to_f
        buckets[key][:recargas] += 1
      end

      buckets.values.sort_by { |bucket| bucket[:periodo] }
    end

    def comportamiento(factors)
      {
        carga_constante: factors[:frecuencia] >= 60,
        consumo_a_la_baja: factors[:tendencia_consumo] < 70,
        ticket_a_la_baja: factors[:tendencia_ticket] < 70,
        paga_puntual: factors[:puntualidad_pago] >= 80,
        usa_beneficios: factors[:uso_beneficios] >= 50,
        dias_sin_cargar: dias_sin_cargar
      }
    end

    def dias_sin_cargar
      dates = recargas.filter_map { |recarga| parse_date(recarga['fecha']) }
      return nil if dates.empty?

      (Date.current - dates.max).to_i
    end
  end
end
