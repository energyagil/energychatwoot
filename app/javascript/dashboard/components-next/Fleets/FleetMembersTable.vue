<script setup>
defineProps({
  members: {
    type: Array,
    default: () => [],
  },
});

const formatNumber = value =>
  (Number(value) || 0).toLocaleString('es-MX', { maximumFractionDigits: 1 });

const formatDate = value => {
  if (!value) return '—';
  return new Date(value).toLocaleDateString('es-MX', {
    year: '2-digit',
    month: 'short',
    day: 'numeric',
  });
};
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div class="overflow-hidden border rounded-xl border-n-strong">
    <table class="w-full text-sm">
      <thead class="bg-n-alpha-2 dark:bg-n-alpha-3">
        <tr class="text-xs text-left text-n-slate-11">
          <th class="px-4 py-2.5 font-medium">Unidad / conductor</th>
          <th class="px-4 py-2.5 font-medium">Vehículo</th>
          <th class="px-4 py-2.5 font-medium">Placa</th>
          <th class="px-4 py-2.5 font-medium text-right">Litros acum.</th>
          <th class="px-4 py-2.5 font-medium">Última recarga</th>
        </tr>
      </thead>
      <tbody>
        <tr
          v-for="member in members"
          :key="member.id"
          class="border-t border-n-weak"
        >
          <td class="px-4 py-2.5 text-n-slate-12">{{ member.name }}</td>
          <td class="px-4 py-2.5 text-n-slate-11">
            {{ member.vehiculo || '—' }}
          </td>
          <td class="px-4 py-2.5 text-n-slate-11">{{ member.placa || '—' }}</td>
          <td class="px-4 py-2.5 text-right text-n-slate-12">
            {{ formatNumber(member.litrosAcumulados) }} L
          </td>
          <td class="px-4 py-2.5 text-n-slate-11">
            {{ formatDate(member.ultimaRecarga) }}
          </td>
        </tr>
        <tr v-if="!members.length">
          <td colspan="5" class="px-4 py-6 text-center text-n-slate-11">
            Sin unidades registradas
          </td>
        </tr>
      </tbody>
    </table>
  </div>
</template>
