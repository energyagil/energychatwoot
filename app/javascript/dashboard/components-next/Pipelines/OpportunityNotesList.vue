<script setup>
import { ref, onMounted, computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useAlert } from 'dashboard/composables';
import PipelineAPI from 'dashboard/api/pipelines';
import Avatar from 'dashboard/components-next/avatar/Avatar.vue';
import Button from 'dashboard/components-next/button/Button.vue';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';

const props = defineProps({
  pipelineId: { type: [Number, String], required: true },
  opportunityId: { type: [Number, String], required: true },
});

const { t } = useI18n();

const notes = ref([]);
const isLoading = ref(false);
const isSending = ref(false);
const newNote = ref('');

const sortedNotes = computed(() =>
  [...notes.value].sort(
    (a, b) => new Date(b.created_at) - new Date(a.created_at)
  )
);

const fetchNotes = async () => {
  isLoading.value = true;
  try {
    const { data } = await PipelineAPI.getNotes(
      props.pipelineId,
      props.opportunityId
    );
    notes.value = data.payload || data || [];
  } catch {
    // silent
  } finally {
    isLoading.value = false;
  }
};

const addNote = async () => {
  const content = newNote.value.trim();
  if (!content) return;
  isSending.value = true;
  try {
    const { data } = await PipelineAPI.createNote(
      props.pipelineId,
      props.opportunityId,
      content
    );
    notes.value.push(data);
    newNote.value = '';
    useAlert(t('PIPELINES.NOTES.ADDED_SUCCESS'));
  } catch {
    useAlert(t('PIPELINES.NOTES.ADD_ERROR'));
  } finally {
    isSending.value = false;
  }
};

const deleteNote = async noteId => {
  try {
    await PipelineAPI.deleteNote(props.pipelineId, props.opportunityId, noteId);
    notes.value = notes.value.filter(n => n.id !== noteId);
    useAlert(t('PIPELINES.NOTES.DELETED_SUCCESS'));
  } catch {
    useAlert(t('PIPELINES.NOTES.DELETE_ERROR'));
  }
};

const formatDate = dateStr => {
  if (!dateStr) return '';
  const d = new Date(dateStr);
  return d.toLocaleDateString('es-MX', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  });
};

onMounted(fetchNotes);
</script>

<template>
  <div class="flex flex-col gap-3">
    <h4 class="text-sm font-semibold text-n-slate-12">
      {{ $t('PIPELINES.NOTES.TITLE') }}
    </h4>

    <!-- New note input -->
    <div class="flex gap-2">
      <textarea
        v-model="newNote"
        rows="2"
        :placeholder="$t('PIPELINES.NOTES.PLACEHOLDER')"
        class="flex-1 px-3 py-2 rounded-lg border border-n-strong bg-n-alpha-2 text-sm text-n-slate-12 placeholder:text-n-slate-9 outline-none focus:border-blue-500 resize-none"
        @keydown.meta.enter="addNote"
        @keydown.ctrl.enter="addNote"
      />
      <Button
        :label="$t('PIPELINES.NOTES.SEND')"
        icon="i-lucide-send"
        size="sm"
        :disabled="!newNote.trim() || isSending"
        :is-loading="isSending"
        @click="addNote"
      />
    </div>

    <!-- Loading -->
    <div v-if="isLoading" class="flex justify-center py-4">
      <Spinner />
    </div>

    <!-- Empty state -->
    <p
      v-else-if="sortedNotes.length === 0"
      class="text-xs text-n-slate-10 py-2"
    >
      {{ $t('PIPELINES.NOTES.EMPTY_STATE') }}
    </p>

    <!-- Notes timeline -->
    <div v-else class="flex flex-col gap-3">
      <div
        v-for="note in sortedNotes"
        :key="note.id"
        class="flex gap-2.5 group"
      >
        <Avatar
          :name="note.user?.name || 'U'"
          :src="note.user?.thumbnail"
          :size="28"
          rounded-full
          class="flex-shrink-0 mt-0.5"
        />
        <div class="flex-1 min-w-0">
          <div class="flex items-center gap-2 mb-0.5">
            <span class="text-xs font-medium text-n-slate-12">
              {{ note.user?.name || $t('PIPELINES.NOTES.DEFAULT_USER') }}
            </span>
            <span class="text-[10px] text-n-slate-9">
              {{ formatDate(note.created_at) }}
            </span>
            <button
              class="opacity-0 group-hover:opacity-100 text-n-slate-9 hover:text-red-500 transition-opacity ml-auto"
              :title="$t('PIPELINES.NOTES.DELETE_TOOLTIP')"
              @click="deleteNote(note.id)"
            >
              <span class="i-lucide-trash-2 size-3" />
            </button>
          </div>
          <p class="text-sm text-n-slate-11 whitespace-pre-wrap break-words">
            {{ note.content }}
          </p>
        </div>
      </div>
    </div>
  </div>
</template>
