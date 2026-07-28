<script setup>
import { computed } from 'vue';
import { MOVEMENT_TYPE_LABELS } from './commercialConstants';

const props = defineProps({
  movements: {
    type: Array,
    default: () => [],
  },
  meta: {
    type: Object,
    default: () => ({}),
  },
});

const emit = defineEmits(['pageChange']);

const currentPage = computed(() => Number(props.meta?.currentPage) || 1);
const totalPages = computed(() => Number(props.meta?.totalPages) || 1);

const esAbono = tipo => ['abono', 'pago'].includes(tipo);

const formatCurrency = value =>
  (Number(value) || 0).toLocaleString('es-MX', {
    style: 'currency',
    currency: 'MXN',
    minimumFractionDigits: 2,
  });

const formatDate = value => {
  if (!value) return '—';
  return new Date(value).toLocaleDateString('es-MX', {
    year: '2-digit',
    month: 'short',
    day: 'numeric',
  });
};

const tipoLabel = tipo => MOVEMENT_TYPE_LABELS[tipo] || tipo;

const changePage = page => {
  if (page < 1 || page > totalPages.value) return;
  emit('pageChange', page);
};
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div class="overflow-hidden border rounded-xl border-n-strong">
    <table class="w-full text-sm">
      <thead class="bg-n-alpha-2 dark:bg-n-alpha-3">
        <tr class="text-xs text-left text-n-slate-11">
          <th class="px-4 py-2.5 font-medium">Fecha</th>
          <th class="px-4 py-2.5 font-medium">Concepto</th>
          <th class="px-4 py-2.5 font-medium">Referencia</th>
          <th class="px-4 py-2.5 font-medium text-right">Cargo</th>
          <th class="px-4 py-2.5 font-medium text-right">Abono</th>
          <th class="px-4 py-2.5 font-medium text-right">Saldo</th>
          <th class="px-4 py-2.5 font-medium">Estatus</th>
        </tr>
      </thead>
      <tbody>
        <tr
          v-for="movement in movements"
          :key="movement.id"
          class="border-t border-n-weak"
        >
          <td class="px-4 py-2.5 text-n-slate-11 whitespace-nowrap">
            {{ formatDate(movement.fecha) }}
          </td>
          <td class="px-4 py-2.5 text-n-slate-12">
            {{ movement.concepto || tipoLabel(movement.tipo) }}
          </td>
          <td class="px-4 py-2.5 text-n-slate-11">{{ movement.referencia }}</td>
          <td class="px-4 py-2.5 text-right text-red-600 dark:text-red-400">
            {{ esAbono(movement.tipo) ? '' : formatCurrency(movement.monto) }}
          </td>
          <td class="px-4 py-2.5 text-right text-green-600 dark:text-green-400">
            {{ esAbono(movement.tipo) ? formatCurrency(movement.monto) : '' }}
          </td>
          <td class="px-4 py-2.5 font-medium text-right text-n-slate-12">
            {{ formatCurrency(movement.saldoResultante) }}
          </td>
          <td class="px-4 py-2.5">
            <span
              class="inline-flex px-2 py-0.5 rounded-full text-xs"
              :class="
                movement.estatus === 'pendiente'
                  ? 'bg-yellow-400/10 text-yellow-600 dark:text-yellow-400'
                  : 'bg-green-500/10 text-green-600 dark:text-green-400'
              "
            >
              {{ movement.estatus === 'pendiente' ? 'Pendiente' : 'Realizado' }}
            </span>
          </td>
        </tr>
        <tr v-if="!movements.length">
          <td colspan="7" class="px-4 py-6 text-center text-n-slate-11">
            Sin movimientos registrados
          </td>
        </tr>
      </tbody>
    </table>

    <div
      v-if="totalPages > 1"
      class="flex items-center justify-between px-4 py-2 border-t border-n-weak"
    >
      <span class="text-xs text-n-slate-11">
        Página {{ currentPage }} de {{ totalPages }}
      </span>
      <div class="flex gap-1">
        <button
          class="px-2 py-1 text-xs rounded-md text-n-slate-11 hover:bg-n-alpha-2 disabled:opacity-40"
          :disabled="currentPage <= 1"
          @click="changePage(currentPage - 1)"
        >
          Anterior
        </button>
        <button
          class="px-2 py-1 text-xs rounded-md text-n-slate-11 hover:bg-n-alpha-2 disabled:opacity-40"
          :disabled="currentPage >= totalPages"
          @click="changePage(currentPage + 1)"
        >
          Siguiente
        </button>
      </div>
    </div>
  </div>
</template>
