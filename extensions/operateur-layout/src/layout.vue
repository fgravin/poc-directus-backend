<template>
  <div class="operateur-layout">
    <div v-if="loading" class="loading">Chargement...</div>
    <div v-else-if="!items || items.length === 0" class="empty">Aucun opérateur trouvé</div>
    <table v-else class="table">
      <thead>
        <tr>
          <th class="col-check">
            <input
              type="checkbox"
              :checked="allSelected"
              @change="toggleAll"
            />
          </th>
          <th>Nom</th>
          <th>Email</th>
          <th>Téléphone</th>
          <th>Créé le</th>
        </tr>
      </thead>
      <tbody>
        <tr
          v-for="item in items"
          :key="item.id"
          class="row"
          @click="onRowClick(item)"
        >
          <td class="col-check" @click.stop>
            <input
              type="checkbox"
              :checked="selection.includes(item.id)"
              @change="toggleSelection(item.id)"
            />
          </td>
          <td class="col-name">{{ item.nom }}</td>
          <td>{{ item.contact_email || '—' }}</td>
          <td>{{ item.telephone || '—' }}</td>
          <td>{{ formatDate(item.created_at) }}</td>
        </tr>
      </tbody>
    </table>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue';
import { useRouter } from 'vue-router';

const props = defineProps<{
  items: any[];
  loading: boolean;
  selection: (string | number)[];
}>();

const emit = defineEmits<{
  (e: 'update:selection', val: (string | number)[]): void;
}>();

const router = useRouter();

const allSelected = computed(() => {
  return props.items && props.items.length > 0 && props.items.every((i) => props.selection.includes(i.id));
});

function toggleSelection(id: number | string) {
  const current = [...props.selection];
  const idx = current.indexOf(id);
  if (idx >= 0) {
    current.splice(idx, 1);
  } else {
    current.push(id);
  }
  emit('update:selection', current);
}

function toggleAll() {
  if (allSelected.value) {
    emit('update:selection', []);
  } else {
    emit('update:selection', props.items.map((i) => i.id));
  }
}

function onRowClick(item: any) {
  router.push(`/operateur-form/${item.id}`);
}

function formatDate(dateStr: string): string {
  if (!dateStr) return '—';
  return new Date(dateStr).toLocaleDateString('fr-FR', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  });
}
</script>

<style scoped>
.operateur-layout {
  padding: 0 20px 20px;
}
.table {
  width: 100%;
  border-collapse: collapse;
}
.table th {
  text-align: left;
  padding: 10px 12px;
  border-bottom: 2px solid var(--border-normal, #e0e0e0);
  color: var(--foreground-subdued, #999);
  font-size: 13px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}
.table td {
  padding: 10px 12px;
  border-bottom: 1px solid var(--border-subdued, #f0f0f0);
  color: var(--foreground-normal, #333);
  font-size: 14px;
}
.col-check {
  width: 40px;
}
.col-name {
  font-weight: 600;
}
.row {
  cursor: pointer;
  transition: background-color 0.15s;
}
.row:hover {
  background-color: var(--background-normal, #f5f5f5);
}
.loading,
.empty {
  padding: 40px;
  text-align: center;
  color: var(--foreground-subdued, #999);
}
</style>
