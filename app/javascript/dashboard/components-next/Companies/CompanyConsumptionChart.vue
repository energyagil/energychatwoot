<script setup>
import { computed } from 'vue';
import { Bar } from 'vue-chartjs';
import {
  Chart as ChartJS,
  Title,
  Tooltip,
  Legend,
  BarController,
  BarElement,
  LineController,
  LineElement,
  PointElement,
  CategoryScale,
  LinearScale,
} from 'chart.js';

const props = defineProps({
  data: {
    type: Array,
    default: () => [],
  },
});

ChartJS.register(
  Title,
  Tooltip,
  Legend,
  BarController,
  BarElement,
  LineController,
  LineElement,
  PointElement,
  CategoryScale,
  LinearScale
);

const labelFor = periodo => {
  if (!periodo) return '';
  const [year, month] = periodo.split('-');
  const date = new Date(Number(year), Number(month) - 1, 1);
  return date.toLocaleDateString('es-MX', { month: 'short', year: '2-digit' });
};

const chartData = computed(() => ({
  labels: props.data.map(row => labelFor(row.periodo)),
  datasets: [
    {
      type: 'bar',
      label: 'Litros',
      data: props.data.map(row => Number(row.litros) || 0),
      backgroundColor: 'rgba(59, 130, 246, 0.6)',
      borderRadius: 4,
      yAxisID: 'y',
      order: 2,
    },
    {
      type: 'line',
      label: 'Importe (MXN)',
      data: props.data.map(row => Number(row.importe) || 0),
      borderColor: 'rgb(249, 115, 22)',
      backgroundColor: 'rgb(249, 115, 22)',
      tension: 0.3,
      yAxisID: 'y1',
      order: 1,
    },
  ],
}));

const chartOptions = {
  responsive: true,
  maintainAspectRatio: false,
  interaction: { mode: 'index', intersect: false },
  plugins: {
    legend: {
      position: 'bottom',
      labels: { boxWidth: 12, usePointStyle: true },
    },
  },
  scales: {
    y: {
      type: 'linear',
      position: 'left',
      title: { display: true, text: 'Litros' },
      grid: { display: false },
    },
    y1: {
      type: 'linear',
      position: 'right',
      title: { display: true, text: 'Importe' },
      grid: { drawOnChartArea: false },
    },
  },
};
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div
    class="p-5 border rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border-n-strong"
  >
    <h2 class="mb-1 text-base font-semibold text-n-slate-12">
      Comportamiento de consumo
    </h2>
    <p class="mb-4 text-xs text-n-slate-11">
      Comparativo mensual de litros e importe (últimos 6 meses)
    </p>
    <div class="h-64">
      <Bar :data="chartData" :options="chartOptions" />
    </div>
  </div>
</template>
