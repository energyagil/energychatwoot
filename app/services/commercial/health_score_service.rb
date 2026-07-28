module Commercial
  # Calcula el score de "Salud Comercial" (0-100) de un cliente empresa y
  # el desglose de factores que lo componen. Se alimenta de las recargas
  # (additional_attributes de los contactos de la empresa), los canjes de
  # beneficios y la posicion de credito.
  class HealthScoreService
    WEIGHTS = {
      frecuencia: 0.25,
      tendencia_consumo: 0.20,
      puntualidad_pago: 0.25,
      uso_beneficios: 0.10,
      recencia: 0.10,
      tendencia_ticket: 0.10
    }.freeze

    def initialize(owner, financial: nil)
      @owner = owner
      @financial = financial || owner.financial
    end

    def call
      factors = {
        frecuencia: frecuencia_score,
        tendencia_consumo: tendencia_consumo_score,
        puntualidad_pago: puntualidad_score,
        uso_beneficios: beneficios_score,
        recencia: recencia_score,
        tendencia_ticket: tendencia_ticket_score
      }
      score = WEIGHTS.sum { |factor, weight| factors[factor] * weight }.round
      { score: score.clamp(0, 100), factors: factors }
    end

    private

    def recargas
      @recargas ||= @owner.contacts
                            .pluck(Arel.sql("additional_attributes->'recargas'"))
                            .compact
                            .flatten
                            .select { |r| r.is_a?(Hash) }
    end

    def canjes
      @canjes ||= @owner.contacts
                          .pluck(Arel.sql("additional_attributes->'productos_canjeados'"))
                          .compact
                          .flatten
                          .select { |c| c.is_a?(Hash) }
    end

    def parse_date(value)
      Date.parse(value.to_s)
    rescue ArgumentError, TypeError
      nil
    end

    def recargas_in_range(from, to)
      recargas.select do |r|
        date = parse_date(r['fecha'])
        date && date >= from && date <= to
      end
    end

    def litros_of(list)
      list.sum { |r| r['litros'].to_f }
    end

    def ticket_of(list)
      return 0.0 if list.empty?

      list.sum { |r| r['total'].to_f } / list.size
    end

    # ~8 recargas en 30 dias = flotilla muy activa (100)
    def frecuencia_score
      count = recargas_in_range(30.days.ago.to_date, Date.current).size
      [(count / 8.0) * 100, 100].min.round
    end

    def tendencia_consumo_score
      actual = litros_of(recargas_in_range(Date.current.beginning_of_month, Date.current))
      anterior = litros_of(recargas_in_range(1.month.ago.beginning_of_month, 1.month.ago.end_of_month))
      ratio_score(actual, anterior)
    end

    def tendencia_ticket_score
      actual = ticket_of(recargas_in_range(Date.current.beginning_of_month, Date.current))
      anterior = ticket_of(recargas_in_range(1.month.ago.beginning_of_month, 1.month.ago.end_of_month))
      ratio_score(actual, anterior)
    end

    # 100 si crece o se mantiene; baja proporcional a la caida
    def ratio_score(actual, anterior)
      return 60 if anterior.zero?
      return 100 if actual >= anterior

      ((actual / anterior) * 100).clamp(0, 100).round
    end

    def puntualidad_score
      return 70 if @financial.blank?

      dias = Commercial::SemaforoService.new(@financial).dias_vencido
      (100 - (dias * 10)).clamp(0, 100)
    end

    def beneficios_score
      count = canjes.count do |c|
        date = parse_date(c['fecha'])
        date && date >= 90.days.ago.to_date
      end
      [(count / 3.0) * 100, 100].min.round
    end

    def recencia_score
      dates = recargas.filter_map { |r| parse_date(r['fecha']) }
      return 0 if dates.empty?

      dias = (Date.current - dates.max).to_i
      return 100 if dias <= 7

      [100 - ((dias - 7) * 3), 0].max
    end
  end
end
