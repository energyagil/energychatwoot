<script setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';
import { useMapGetter } from 'dashboard/composables/store';

const { t } = useI18n();

const route = useRoute();
const contactsById = useMapGetter('contacts/getContactById');

const selectedContact = computed(() =>
  contactsById.value(route.params.contactId)
);

const canjes = computed(() => {
  const attrs = selectedContact.value?.additionalAttributes || {};
  // camelcaseKeys transforma productos_canjeados → productosCanjeados
  const list = attrs.productosCanjeados || attrs.productos_canjeados || [];
  return [...list].sort((a, b) => (a.fecha < b.fecha ? 1 : -1));
});

const totalPuntos = computed(() =>
  // puntosUsados (camelCase) o puntos_usados (fallback)
  canjes.value.reduce(
    (sum, c) => sum + (c.puntosUsados || c.puntos_usados || 0),
    0
  )
);

const formatDate = dateStr => {
  const d = new Date(dateStr + 'T12:00:00');
  return d.toLocaleDateString('es-MX', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
  });
};

const PRODUCT_EMOJI = {
  'Aceite Bardhal 1L': '🛢️',
  'Anticongelante 30': '🧊',
  'Gasolina Gratis 5L': '⛽',
  'Limpiador de Inyectores': '🔧',
  'Aditivo para Gasolina': '⚡',
  'Toalla absorbente': '🧹',
  'Desengrasante multiusos': '🫧',
  'Aromatizante para auto': '🌸',
};

const emoji = producto => PRODUCT_EMOJI[producto] || '🎁';
</script>

<template>
  <div class="px-6 py-4">
    <!-- Resumen -->
    <div
      v-if="canjes.length > 0"
      class="flex items-center justify-between p-3 mb-4 rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3"
    >
      <div>
        <p class="text-xs text-n-slate-11">
          {{ t('CONTACT_PANEL.REDEEMED_PRODUCTS.PRODUCTS_REDEEMED') }}
        </p>
        <p class="text-lg font-bold text-n-slate-12">{{ canjes.length }}</p>
      </div>
      <div class="text-right">
        <p class="text-xs text-n-slate-11">
          {{ t('CONTACT_PANEL.REDEEMED_PRODUCTS.POINTS_USED') }}
        </p>
        <p class="text-base font-bold text-orange-500">
          {{ totalPuntos.toLocaleString('es-MX') }}
          {{ t('CONTACT_PANEL.REDEEMED_PRODUCTS.PTS_SUFFIX') }}
        </p>
      </div>
    </div>

    <!-- Lista de canjes -->
    <div v-if="canjes.length > 0" class="flex flex-col gap-2">
      <div
        v-for="(canje, index) in canjes"
        :key="index"
        class="p-3 rounded-xl bg-n-alpha-1 dark:bg-n-alpha-3 border border-n-strong"
      >
        <div class="flex items-start gap-3">
          <span class="text-2xl leading-none mt-0.5 shrink-0">{{
            emoji(canje.producto)
          }}</span>
          <div class="flex-1 min-w-0">
            <p class="text-xs font-semibold text-n-slate-12 truncate">
              {{ canje.producto }}
            </p>
            <p class="text-xs text-n-slate-11 truncate mt-0.5">
              {{ canje.estacion }}
            </p>
          </div>
          <div class="text-right shrink-0">
            <p class="text-xs text-n-slate-11">{{ formatDate(canje.fecha) }}</p>
            <p class="text-xs font-semibold text-orange-500 mt-0.5">
              -{{ canje.puntosUsados || canje.puntos_usados }}
              {{ t('CONTACT_PANEL.REDEEMED_PRODUCTS.PTS_SUFFIX') }}
            </p>
          </div>
        </div>
      </div>
    </div>

    <p v-else class="py-10 text-sm leading-6 text-center text-n-slate-11">
      {{ t('CONTACT_PANEL.REDEEMED_PRODUCTS.EMPTY') }}
    </p>
  </div>
</template>
