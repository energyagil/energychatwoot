<script setup>
import { ref, reactive } from 'vue';
import { useAlert } from 'dashboard/composables';
import EnergyClubAPI from 'dashboard/api/energyClub';
import ContactAPI from 'dashboard/api/contacts';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';

const folioQuery = ref('');
const isSearching = ref(false);
const searched = ref(false);
const results = ref([]);

const completeFor = ref(null);
const completeForm = reactive({ name: '', phone_number: '', email: '' });
const isSaving = ref(false);

const mergeFor = ref(null);
const mergeQuery = ref('');
const mergeCandidates = ref([]);
const isSearchingCandidates = ref(false);
const isMerging = ref(false);

const fmt = value => (Number(value) || 0).toLocaleString('es-MX');

const doSearch = async () => {
  const folio = folioQuery.value.trim();
  if (!folio) return;
  isSearching.value = true;
  completeFor.value = null;
  mergeFor.value = null;
  try {
    const { data } = await EnergyClubAPI.lookup(folio);
    results.value = data.payload || [];
    searched.value = true;
  } catch {
    useAlert('No se pudo realizar la búsqueda');
  } finally {
    isSearching.value = false;
  }
};

// --- Completar datos ---
const openComplete = contact => {
  mergeFor.value = null;
  completeFor.value = completeFor.value === contact.id ? null : contact.id;
  completeForm.name = contact.name || '';
  completeForm.phone_number = contact.phone_number || '';
  completeForm.email = contact.email || '';
};

const submitComplete = async contact => {
  isSaving.value = true;
  try {
    await EnergyClubAPI.complete({
      contact_id: contact.id,
      name: completeForm.name,
      phone_number: completeForm.phone_number,
      email: completeForm.email,
    });
    useAlert('Datos actualizados');
    completeFor.value = null;
    await doSearch();
  } catch (error) {
    useAlert(
      error?.response?.data?.error || 'No se pudieron guardar los datos'
    );
  } finally {
    isSaving.value = false;
  }
};

// --- Fusionar ---
const openMerge = contact => {
  completeFor.value = null;
  mergeQuery.value = '';
  mergeCandidates.value = [];
  mergeFor.value = mergeFor.value === contact.id ? null : contact.id;
};

const searchCandidates = async folioContact => {
  const q = mergeQuery.value.trim();
  if (!q) return;
  isSearchingCandidates.value = true;
  try {
    const { data } = await ContactAPI.search(q, 1);
    mergeCandidates.value = (data.payload || []).filter(
      c => c.id !== folioContact.id
    );
  } catch {
    useAlert('No se pudo buscar contactos');
  } finally {
    isSearchingCandidates.value = false;
  }
};

const confirmMerge = async (folioContact, target) => {
  const ok = window.confirm(
    `Se conservará "${target.name || 'Sin nombre'}" y se le fusionarán los puntos e historial de "${folioContact.name || 'Sin nombre'}" (folio ${folioContact.folio}).\n\nEl registro del folio se eliminará. ¿Continuar?`
  );
  if (!ok) return;
  isMerging.value = true;
  try {
    // base = superviviente (registro nuevo/completo); mergee = registro del folio (viejo)
    await EnergyClubAPI.merge(target.id, folioContact.id);
    useAlert('Contactos fusionados');
    mergeFor.value = null;
    await doSearch();
  } catch (error) {
    useAlert(error?.response?.data?.error || 'No se pudo fusionar');
  } finally {
    isMerging.value = false;
  }
};

const missingLabels = missing => {
  const out = [];
  if (missing?.name) out.push('nombre');
  if (missing?.phone_number) out.push('teléfono');
  if (missing?.email) out.push('correo');
  return out;
};
</script>

<template>
  <!-- eslint-disable vue/no-bare-strings-in-template -->
  <div class="flex flex-col flex-1 h-full overflow-auto bg-n-surface-1">
    <div class="px-6 py-4 border-b border-n-strong">
      <div class="flex items-center gap-2">
        <span class="i-lucide-id-card size-5 text-amber-500" />
        <h1 class="text-lg font-semibold text-n-slate-12">Energy Club</h1>
      </div>
      <p class="text-sm text-n-slate-11">
        Busca por folio de tarjeta para completar datos faltantes o fusionar
        registros duplicados
      </p>
    </div>

    <!-- Buscador -->
    <div class="px-6 pt-5">
      <form class="flex items-center gap-2 max-w-xl" @submit.prevent="doSearch">
        <div class="relative flex-1">
          <span
            class="absolute -translate-y-1/2 pointer-events-none i-lucide-search left-3 top-1/2 size-4 text-n-slate-10"
          />
          <input
            v-model="folioQuery"
            type="text"
            placeholder="Folio de tarjeta (ej. EC-000501)"
            class="block w-full text-sm rounded-lg reset-base h-9 pl-9 pr-3 outline outline-1 outline-offset-[-1px] outline-n-weak focus:outline-n-brand bg-n-alpha-black2 text-n-slate-12 placeholder:text-n-slate-10"
          />
        </div>
        <button
          type="submit"
          class="px-4 text-sm font-medium text-white rounded-lg h-9 bg-n-brand disabled:opacity-50"
          :disabled="isSearching || !folioQuery.trim()"
        >
          Buscar
        </button>
      </form>
    </div>

    <div v-if="isSearching" class="flex items-center justify-center py-10">
      <Spinner />
    </div>

    <div
      v-else-if="searched && !results.length"
      class="flex flex-col items-center justify-center gap-1 py-14 text-n-slate-11"
    >
      <span class="i-lucide-search-x size-6" />
      <p class="text-sm">No se encontró ningún registro con ese folio</p>
    </div>

    <!-- Resultados -->
    <div v-else class="flex flex-col gap-3 px-6 py-5">
      <div
        v-for="contact in results"
        :key="contact.id"
        class="p-4 border rounded-xl bg-n-alpha-2 dark:bg-n-alpha-3 border-n-strong"
      >
        <div class="flex flex-wrap items-start justify-between gap-3">
          <div class="min-w-0">
            <div class="flex flex-wrap items-center gap-2">
              <span class="font-medium text-n-slate-12">
                {{ contact.name || 'Sin nombre' }}
              </span>
              <span
                class="px-2 py-0.5 text-xs rounded-full bg-n-alpha-2 text-n-slate-11 font-mono"
              >
                {{ contact.folio || 's/folio' }}
              </span>
              <span
                v-if="contact.es_energy_club"
                class="inline-flex items-center gap-1 px-2 py-0.5 text-xs rounded-full bg-amber-400/15 text-amber-600 dark:text-amber-400"
              >
                <span class="i-lucide-crown size-3" />
                Energy Club
              </span>
            </div>
            <div
              class="flex flex-wrap items-center mt-1 gap-x-3 gap-y-1 text-xs text-n-slate-11"
            >
              <span class="inline-flex items-center gap-1">
                <span class="i-lucide-phone size-3" />
                {{ contact.phone_number || '—' }}
              </span>
              <span class="inline-flex items-center gap-1">
                <span class="i-lucide-mail size-3" />
                {{ contact.email || '—' }}
              </span>
              <span
                class="inline-flex items-center gap-1 text-amber-600 dark:text-amber-400"
              >
                <span class="i-lucide-trophy size-3" />
                {{ fmt(contact.puntos_disponibles) }} pts
              </span>
              <span v-if="contact.loyalty_group"
                >· {{ contact.loyalty_group }}</span
              >
            </div>
            <!-- Faltantes -->
            <div
              v-if="missingLabels(contact.missing).length"
              class="flex flex-wrap items-center gap-1 mt-2"
            >
              <span class="text-xs text-n-slate-11">Falta:</span>
              <span
                v-for="m in missingLabels(contact.missing)"
                :key="m"
                class="px-2 py-0.5 text-xs rounded-full bg-red-500/10 text-red-600 dark:text-red-400"
              >
                {{ m }}
              </span>
            </div>
          </div>

          <div class="flex gap-2 shrink-0">
            <button
              class="px-2.5 py-1 text-xs rounded-md border border-n-weak text-n-slate-11 hover:bg-n-alpha-2"
              @click="openComplete(contact)"
            >
              Completar datos
            </button>
            <button
              class="px-2.5 py-1 text-xs rounded-md border border-n-weak text-n-slate-11 hover:bg-n-alpha-2"
              @click="openMerge(contact)"
            >
              Fusionar
            </button>
          </div>
        </div>

        <!-- Form completar -->
        <div
          v-if="completeFor === contact.id"
          class="grid grid-cols-1 gap-3 pt-4 mt-4 border-t sm:grid-cols-3 border-n-weak"
        >
          <label class="flex flex-col gap-1 text-xs text-n-slate-11">
            Nombre completo
            <input
              v-model="completeForm.name"
              type="text"
              class="reset-base w-full px-3 py-1.5 text-sm rounded-md outline outline-1 outline-offset-[-1px] outline-n-weak focus:outline-n-brand bg-n-alpha-black2 text-n-slate-12"
            />
          </label>
          <label class="flex flex-col gap-1 text-xs text-n-slate-11">
            Teléfono
            <input
              v-model="completeForm.phone_number"
              type="text"
              placeholder="+52..."
              class="reset-base w-full px-3 py-1.5 text-sm rounded-md outline outline-1 outline-offset-[-1px] outline-n-weak focus:outline-n-brand bg-n-alpha-black2 text-n-slate-12"
            />
          </label>
          <label class="flex flex-col gap-1 text-xs text-n-slate-11">
            Correo (opcional)
            <input
              v-model="completeForm.email"
              type="email"
              class="reset-base w-full px-3 py-1.5 text-sm rounded-md outline outline-1 outline-offset-[-1px] outline-n-weak focus:outline-n-brand bg-n-alpha-black2 text-n-slate-12"
            />
          </label>
          <div class="sm:col-span-3">
            <button
              class="px-3 py-1.5 text-xs font-medium rounded-md bg-n-brand text-white disabled:opacity-50"
              :disabled="isSaving"
              @click="submitComplete(contact)"
            >
              {{ isSaving ? 'Guardando...' : 'Guardar datos' }}
            </button>
          </div>
        </div>

        <!-- Flujo fusionar -->
        <div
          v-if="mergeFor === contact.id"
          class="pt-4 mt-4 border-t border-n-weak"
        >
          <p class="mb-2 text-xs text-n-slate-11">
            Busca el registro con el que se quedará esta persona (por nombre,
            teléfono o correo). Los puntos e historial del folio
            <span class="font-mono">{{ contact.folio }}</span> se conservarán.
          </p>
          <form
            class="flex items-center gap-2"
            @submit.prevent="searchCandidates(contact)"
          >
            <input
              v-model="mergeQuery"
              type="text"
              placeholder="Nombre, teléfono o correo del registro nuevo"
              class="reset-base flex-1 px-3 py-1.5 text-sm rounded-md outline outline-1 outline-offset-[-1px] outline-n-weak focus:outline-n-brand bg-n-alpha-black2 text-n-slate-12"
            />
            <button
              type="submit"
              class="px-3 py-1.5 text-xs font-medium rounded-md border border-n-weak text-n-slate-11 hover:bg-n-alpha-2"
              :disabled="isSearchingCandidates || !mergeQuery.trim()"
            >
              Buscar
            </button>
          </form>

          <div v-if="isSearchingCandidates" class="flex justify-center py-4">
            <Spinner />
          </div>
          <div
            v-else-if="mergeCandidates.length"
            class="flex flex-col gap-2 mt-3"
          >
            <div
              v-for="cand in mergeCandidates"
              :key="cand.id"
              class="flex items-center justify-between gap-3 p-2.5 rounded-lg bg-n-alpha-1 border border-n-weak"
            >
              <div class="min-w-0">
                <p class="text-sm font-medium truncate text-n-slate-12">
                  {{ cand.name || 'Sin nombre' }}
                </p>
                <p class="text-xs truncate text-n-slate-11">
                  {{ cand.phone_number || '—' }} · {{ cand.email || '—' }}
                </p>
              </div>
              <button
                class="px-2.5 py-1 text-xs font-medium rounded-md bg-n-brand text-white shrink-0 disabled:opacity-50"
                :disabled="isMerging"
                @click="confirmMerge(contact, cand)"
              >
                Fusionar aquí
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
