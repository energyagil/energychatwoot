export const STATUS_OPTIONS = [
  { value: 'cliente', label: 'Cliente', emoji: '🟢', color: 'teal' },
  { value: 'en_proceso', label: 'En proceso', emoji: '🔵', color: 'blue' },
  {
    value: 'interes_leve',
    label: 'Interés leve',
    emoji: '🟠',
    color: 'amber',
  },
  {
    value: 'sin_respuesta',
    label: 'Sin respuesta',
    emoji: '🟡',
    color: 'iris',
  },
  {
    value: 'no_interesado',
    label: 'No interesado',
    emoji: '🔴',
    color: 'ruby',
  },
  { value: 'pausado', label: 'Pausado', emoji: '⚫', color: 'slate' },
];

export const PRIORITY_OPTIONS = [
  {
    value: 'alta',
    label: 'Alta',
    icon: 'i-lucide-chevrons-up',
    color: 'ruby',
  },
  { value: 'media', label: 'Media', icon: 'i-lucide-minus', color: 'amber' },
  {
    value: 'baja',
    label: 'Baja',
    icon: 'i-lucide-chevron-down',
    color: 'slate',
  },
];

export const ACTIVITY_TYPES = [
  { value: 'call', label: 'Llamada', icon: 'i-lucide-phone', color: 'blue' },
  {
    value: 'visit',
    label: 'Visita',
    icon: 'i-lucide-map-pin',
    color: 'teal',
  },
  {
    value: 'info_sent',
    label: 'Info enviada',
    icon: 'i-lucide-send',
    color: 'amber',
  },
  {
    value: 'meeting',
    label: 'Reunion',
    icon: 'i-lucide-users',
    color: 'iris',
  },
];

export const getStatusOption = value =>
  STATUS_OPTIONS.find(s => s.value === value) || STATUS_OPTIONS[1];

export const getPriorityOption = value =>
  PRIORITY_OPTIONS.find(p => p.value === value) || PRIORITY_OPTIONS[1];
