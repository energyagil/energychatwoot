module Commercial
  # Deriva el estatus de semaforo (verde/amarillo/naranja/rojo) de un cliente
  # a partir de su posicion de credito o prepago.
  #
  #   verde   -> al corriente, sin pagos vencidos
  #   amarillo-> proximo a vencer (pago dentro de los siguientes 0-5 dias)
  #   naranja -> pago vencido recientemente (1-7 dias)
  #   rojo    -> cartera vencida (>7 dias) o, en prepago, saldo agotado
  class SemaforoService
    PROXIMO_VENCIMIENTO_DIAS = 5
    VENCIDO_RECIENTE_DIAS = 7

    def initialize(financial)
      @financial = financial
    end

    def call
      { semaforo: semaforo, dias_vencido: dias_vencido }
    end

    def semaforo
      return prepago_semaforo if @financial.modalidad_prepago?

      return :rojo if dias_vencido > VENCIDO_RECIENTE_DIAS
      return :naranja if dias_vencido >= 1
      return :amarillo if proximo_por_vencer?

      :verde
    end

    def dias_vencido
      due = @financial.proximo_vencimiento
      return 0 if due.blank?

      diff = (Date.current - due).to_i
      diff.positive? ? diff : 0
    end

    private

    def proximo_por_vencer?
      due = @financial.proximo_vencimiento
      return false if due.blank?

      (due - Date.current).to_i.between?(0, PROXIMO_VENCIMIENTO_DIAS)
    end

    def prepago_semaforo
      saldo = @financial.saldo_disponible.to_f
      inicial = @financial.saldo_inicial.to_f

      return :rojo if saldo <= 0
      return :amarillo if inicial.positive? && saldo <= (inicial * 0.15)

      :verde
    end
  end
end
