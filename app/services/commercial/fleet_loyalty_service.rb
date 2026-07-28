module Commercial
  # Lealtad de una flotilla B2C: el lider acumula puntos de todo lo que recargan
  # sus miembros (esquema tipo Energy Club).
  class FleetLoyaltyService
    PUNTOS_POR_LITRO = 1.5

    def initialize(fleet)
      @fleet = fleet
    end

    def call
      emitidos = puntos_emitidos
      canjeados = puntos_canjeados
      {
        puntos_emitidos: emitidos,
        puntos_canjeados: canjeados,
        puntos_disponibles: [emitidos - canjeados, 0].max,
        litros_flotilla: litros_total.round(1),
        num_unidades: @fleet.contacts.count,
        nivel: nivel(emitidos),
        canjes_recientes: canjes_recientes
      }
    end

    private

    def recargas
      @recargas ||= @fleet.contacts
                          .pluck(Arel.sql("additional_attributes->'recargas'"))
                          .compact.flatten.select { |r| r.is_a?(Hash) }
    end

    def canjes
      @canjes ||= @fleet.contacts
                        .pluck(Arel.sql("additional_attributes->'productos_canjeados'"))
                        .compact.flatten.select { |c| c.is_a?(Hash) }
    end

    def litros_total
      recargas.sum { |r| r['litros'].to_f }
    end

    def puntos_emitidos
      (litros_total * PUNTOS_POR_LITRO).round
    end

    def puntos_canjeados
      canjes.sum { |c| c['puntos_usados'].to_i }
    end

    def nivel(emitidos)
      return 'Oro' if emitidos >= 15_000
      return 'Plata' if emitidos >= 6_000

      'Bronce'
    end

    def canjes_recientes
      canjes.sort_by { |c| c['fecha'].to_s }.reverse.first(10)
    end
  end
end
