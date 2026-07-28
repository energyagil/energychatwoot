// Estatus de semaforo comercial (credito / prepago) y colores asociados.
export const SEMAFORO_OPTIONS = [
  {
    value: 'verde',
    label: 'Al corriente',
    description: 'Sin pagos vencidos, buen comportamiento de pago.',
    dotClass: 'bg-green-500',
    textClass: 'text-green-600 dark:text-green-400',
    bgClass: 'bg-green-500/10',
    borderClass: 'border-l-green-500',
  },
  {
    value: 'amarillo',
    label: 'Próximo a vencer',
    description: 'Pago pendiente en los próximos 3 a 5 días.',
    dotClass: 'bg-yellow-400',
    textClass: 'text-yellow-600 dark:text-yellow-400',
    bgClass: 'bg-yellow-400/10',
    borderClass: 'border-l-yellow-400',
  },
  {
    value: 'naranja',
    label: 'Vencido reciente',
    description: 'Pago vencido (1 a 7 días). Requiere contacto inmediato.',
    dotClass: 'bg-orange-500',
    textClass: 'text-orange-600 dark:text-orange-400',
    bgClass: 'bg-orange-500/10',
    borderClass: 'border-l-orange-500',
  },
  {
    value: 'rojo',
    label: 'Cartera vencida',
    description: 'Riesgo de suspensión del crédito. Seguimiento prioritario.',
    dotClass: 'bg-red-500',
    textClass: 'text-red-600 dark:text-red-400',
    bgClass: 'bg-red-500/10',
    borderClass: 'border-l-red-500',
  },
];

export const getSemaforoOption = value =>
  SEMAFORO_OPTIONS.find(option => option.value === value) || null;

export const MODALIDAD_LABELS = {
  credito: 'Crédito',
  debito: 'Débito',
  prepago: 'Prepago (monedero)',
};

// Color del score de Salud Comercial (0-100).
export const getHealthColor = score => {
  if (score >= 80)
    return {
      dotClass: 'bg-green-500',
      textClass: 'text-green-600 dark:text-green-400',
    };
  if (score >= 60)
    return {
      dotClass: 'bg-yellow-400',
      textClass: 'text-yellow-600 dark:text-yellow-400',
    };
  if (score >= 40)
    return {
      dotClass: 'bg-orange-500',
      textClass: 'text-orange-600 dark:text-orange-400',
    };
  return {
    dotClass: 'bg-red-500',
    textClass: 'text-red-600 dark:text-red-400',
  };
};

// Etiquetas legibles de cada factor de salud comercial.
// Claves en camelCase para coincidir con el store (camelcaseKeys).
export const HEALTH_FACTOR_LABELS = {
  frecuencia: 'Frecuencia de carga',
  tendenciaConsumo: 'Tendencia de consumo',
  puntualidadPago: 'Puntualidad de pago',
  usoBeneficios: 'Uso de beneficios',
  recencia: 'Actividad reciente',
  tendenciaTicket: 'Tendencia de ticket',
};

export const MOVEMENT_TYPE_LABELS = {
  cargo: 'Cargo',
  abono: 'Abono',
  consumo: 'Consumo',
  pago: 'Pago',
  ajuste: 'Ajuste',
};
