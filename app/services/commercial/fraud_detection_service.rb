module Commercial
  # Detecta patrones de consumo/beneficios fuera de lo habitual en una cuenta
  # (contacto), para prevenir mal uso de beneficios (ej. un despachador que
  # registra cargas ajenas a su propio ID para acumular puntos).
  #
  # Devuelve un arreglo de alertas: { tipo, severidad, score, detalle }.
  class FraudDetectionService
    LIMITES = {
      normal: { volumen: 2500, frecuencia: 15, estaciones_dia: 3 },
      despachador: { volumen: 1500, frecuencia: 10, estaciones_dia: 2 }
    }.freeze
    PICO_RATIO = 2.0

    def initialize(contact)
      @contact = contact
      @attrs = contact.additional_attributes || {}
    end

    def call
      return [] if recargas.empty?

      [volumen_alert, frecuencia_alert, multi_estacion_alert, pico_alert].compact
    end

    private

    def despachador?
      ['true', true].include?(@attrs['es_despachador'])
    end

    def limites
      LIMITES[despachador? ? :despachador : :normal]
    end

    def recargas
      @recargas ||= Array(@attrs['recargas']).select { |r| r.is_a?(Hash) }
    end

    def parse_date(value)
      Date.parse(value.to_s)
    rescue ArgumentError, TypeError
      nil
    end

    def recargas_desde(from)
      recargas.select do |r|
        date = parse_date(r['fecha'])
        date && date >= from
      end
    end

    def litros_mes(offset)
      inicio = offset.months.ago.beginning_of_month.to_date
      fin = offset.months.ago.end_of_month.to_date
      recargas.select do |r|
        date = parse_date(r['fecha'])
        date && date >= inicio && date <= fin
      end.sum { |r| r['litros'].to_f }
    end

    def severidad(ratio)
      return :alta if ratio >= 2.0 || despachador?
      return :media if ratio >= 1.5

      :baja
    end

    def score(ratio)
      (ratio * 40).round.clamp(0, 100)
    end

    def volumen_alert
      valor = recargas_desde(30.days.ago.to_date).sum { |r| r['litros'].to_f }
      limite = limites[:volumen]
      return nil if valor <= limite

      ratio = valor / limite
      {
        tipo: :volumen_alto,
        severidad: severidad(ratio),
        score: score(ratio),
        detalle: { litros_30d: valor.round(1), limite: limite, es_despachador: despachador? }
      }
    end

    def frecuencia_alert
      valor = recargas_desde(7.days.ago.to_date).size
      limite = limites[:frecuencia]
      return nil if valor <= limite

      ratio = valor.to_f / limite
      {
        tipo: :frecuencia_alta,
        severidad: severidad(ratio),
        score: score(ratio),
        detalle: { recargas_7d: valor, limite: limite, es_despachador: despachador? }
      }
    end

    def multi_estacion_alert
      por_dia = recargas.group_by { |r| r['fecha'] }
                        .transform_values { |grupo| grupo.map { |r| r['estacion'] }.compact.uniq }
      dia, estaciones = por_dia.max_by { |_dia, est| est.size }
      max = estaciones.to_a.size
      limite = limites[:estaciones_dia]
      return nil if max <= limite

      {
        tipo: :multi_estacion,
        severidad: severidad(max.to_f / limite),
        score: score(max.to_f / limite),
        detalle: { fecha: dia, estaciones: estaciones, limite: limite, es_despachador: despachador? }
      }
    end

    def pico_alert
      actual = litros_mes(0)
      anterior = litros_mes(1)
      return nil unless anterior.positive? && actual > anterior * PICO_RATIO

      ratio = actual / anterior
      {
        tipo: :pico_puntos,
        severidad: severidad(ratio),
        score: score(ratio),
        detalle: { litros_mes_actual: actual.round(1), litros_mes_anterior: anterior.round(1), veces: ratio.round(1), es_despachador: despachador? }
      }
    end
  end
end
