<template>
  <div class="table-wrap">
    <table>
      <thead>
        <tr>
          <th class="col-check">
            <input type="checkbox" :checked="allSelected" @change="toggleAll" />
          </th>
          <th class="sortable" @click="sort('nom')">
            Nom <span v-if="sortKey === 'nom'">{{ sortDir === 'asc' ? '▲' : '▼' }}</span>
          </th>
          <th class="sortable" @click="sort('ville')">
            Ville <span v-if="sortKey === 'ville'">{{ sortDir === 'asc' ? '▲' : '▼' }}</span>
          </th>
          <th>Statut</th>
          <th class="sortable" @click="sort('operateur')">
            Opérateur <span v-if="sortKey === 'operateur'">{{ sortDir === 'asc' ? '▲' : '▼' }}</span>
          </th>
          <th class="sortable" @click="sort('puissance_kw')">
            kW <span v-if="sortKey === 'puissance_kw'">{{ sortDir === 'asc' ? '▲' : '▼' }}</span>
          </th>
          <th></th>
        </tr>
      </thead>
      <tbody>
        <tr
          v-for="s in sortedStations"
          :key="s.id"
          :class="{ highlighted: hoveredId === s.id, selected: isSelected(s.id) }"
          @mouseenter="$emit('hover', s.id)"
          @mouseleave="$emit('hover', null)"
        >
          <td><input type="checkbox" :checked="isSelected(s.id)" @change="$emit('toggle', s.id)" /></td>
          <td>{{ s.nom }}</td>
          <td>{{ s.ville }}</td>
          <td><StatusBadge :statut="s.statut" /></td>
          <td>{{ getOperatorName(s) }}</td>
          <td>{{ s.puissance_kw }}</td>
          <td><button class="edit-btn" @click="$emit('edit', s)">Modifier</button></td>
        </tr>
      </tbody>
    </table>
  </div>
</template>

<script setup lang="ts">
import { ref, computed } from 'vue';
import type { Station } from '../types';
import StatusBadge from './StatusBadge.vue';

const props = defineProps<{
  stations: Station[];
  hoveredId: number | null;
  isSelected: (id: number) => boolean;
  allSelected: boolean;
}>();

const emit = defineEmits<{
  (e: 'edit', station: Station): void;
  (e: 'hover', id: number | null): void;
  (e: 'toggle', id: number): void;
  (e: 'toggle-all'): void;
}>();

const sortKey = ref<string>('nom');
const sortDir = ref<'asc' | 'desc'>('asc');

function sort(key: string) {
  if (sortKey.value === key) {
    sortDir.value = sortDir.value === 'asc' ? 'desc' : 'asc';
  } else {
    sortKey.value = key;
    sortDir.value = 'asc';
  }
}

function getOperatorName(s: Station): string {
  if (s.operateur_id && typeof s.operateur_id === 'object') {
    return s.operateur_id.nom;
  }
  return '';
}

const sortedStations = computed(() => {
  const list = [...props.stations];
  const key = sortKey.value;
  const dir = sortDir.value === 'asc' ? 1 : -1;

  return list.sort((a, b) => {
    let va: string | number | null;
    let vb: string | number | null;

    if (key === 'operateur') {
      va = getOperatorName(a);
      vb = getOperatorName(b);
    } else {
      va = (a as Record<string, unknown>)[key] as string | number | null;
      vb = (b as Record<string, unknown>)[key] as string | number | null;
    }

    if (va == null) return 1;
    if (vb == null) return -1;
    if (typeof va === 'string' && typeof vb === 'string') {
      return va.localeCompare(vb) * dir;
    }
    return (va < vb ? -1 : va > vb ? 1 : 0) * dir;
  });
});

function toggleAll() {
  emit('toggle-all');
}
</script>

<style scoped>
.table-wrap {
  overflow: auto;
  flex: 1;
}
table {
  width: 100%;
  border-collapse: collapse;
  font-size: 14px;
}
th, td {
  text-align: left;
  padding: 8px 10px;
  border-bottom: 1px solid var(--border-subdued, #e4e4e4);
}
th {
  font-weight: 600;
  font-size: 13px;
  color: var(--foreground-subdued, #666);
  user-select: none;
}
th.sortable {
  cursor: pointer;
}
th.sortable:hover {
  color: var(--foreground-normal, #333);
}
.col-check {
  width: 36px;
}
tr.highlighted {
  background: var(--background-highlight, #e8f0fe);
}
tr.selected {
  background: var(--primary-alt, #e3f2fd);
}
.edit-btn {
  border: 1px solid var(--border-normal, #ccc);
  background: transparent;
  padding: 3px 10px;
  border-radius: 4px;
  cursor: pointer;
  font-size: 12px;
}
.edit-btn:hover {
  background: var(--background-normal, #f0f4f9);
}
</style>
