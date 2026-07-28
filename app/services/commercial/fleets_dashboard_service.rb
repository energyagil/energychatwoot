module Commercial
  # Agregado de todas las flotillas B2C de una cuenta para el dashboard.
  class FleetsDashboardService
    PUNTOS_POR_LITRO = 1.5

    def initialize(account)
      @account = account
    end

    def call
      rows = @account.energy_fleets.includes(:financial).ordered_by_name.map { |fleet| fleet_row(fleet) }

      {
        totales: {
          flotillas: rows.size,
          unidades: rows.sum { |r| r[:unidades] },
          litros: rows.sum { |r| r[:litros] }.round(1),
          puntos: rows.sum { |r| r[:puntos] }
        },
        por_tipo: por_tipo(rows),
        por_semaforo: rows.group_by { |r| r[:semaforo] }.transform_values(&:size),
        top_flotillas: rows.sort_by { |r| -r[:litros] }.first(5)
      }
    end

    private

    def fleet_row(fleet)
      litros = litros_de(fleet)
      {
        id: fleet.id,
        name: fleet.name,
        tipo: fleet.tipo,
        unidades: fleet.contacts.count,
        litros: litros.round(1),
        puntos: (litros * PUNTOS_POR_LITRO).round,
        semaforo: fleet.financial&.semaforo,
        health_score: fleet.financial&.health_score
      }
    end

    def litros_de(fleet)
      fleet.contacts
           .pluck(Arel.sql("additional_attributes->'recargas'"))
           .compact.flatten.select { |r| r.is_a?(Hash) }
           .sum { |r| r['litros'].to_f }
    end

    def por_tipo(rows)
      rows.group_by { |r| r[:tipo] }.transform_values do |group|
        { flotillas: group.size, litros: group.sum { |r| r[:litros] }.round(1), unidades: group.sum { |r| r[:unidades] } }
      end
    end
  end
end
