<template>
  <private-view title="Station Manager">
    <template #title-outer:prepend>
      <v-button class="header-icon" rounded disabled icon secondary>
        <v-icon name="ev_station" />
      </v-button>
    </template>

    <template #actions>
      <div class="toolbar">
        <input
          v-model="search"
          type="text"
          placeholder="Rechercher..."
          class="search-input"
        />
        <select v-model="statusFilter" class="status-filter">
          <option value="">Tous les statuts</option>
          <option value="active">Active</option>
          <option value="maintenance">Maintenance</option>
          <option value="hors_service">Hors service</option>
        </select>
      </div>
    </template>

    <template #sidebar>
      <StationEditDrawer
        :station="editingStation"
        @close="editingStation = null"
        @save="onSaveStation"
      />
    </template>

    <div class="station-manager">
      <BulkActionsBar
        :count="selectedCount"
        @bulk-status="onBulkStatus"
        @clear="clearSelection"
      />

      <div class="split-layout">
        <div class="panel-table">
          <div v-if="loading" class="loading">Chargement...</div>
          <StationTable
            v-else
            :stations="filteredStations"
            :hovered-id="hoveredId"
            :is-selected="isSelected"
            :all-selected="allFiltered"
            @edit="editingStation = $event"
            @hover="hoveredId = $event"
            @toggle="toggle"
            @toggle-all="onToggleAll"
          />
        </div>
        <div class="panel-map">
          <StationMap
            :stations="filteredStations"
            :hovered-id="hoveredId"
            @click="editingStation = $event"
            @hover="hoveredId = $event"
          />
        </div>
      </div>
    </div>
  </private-view>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue';
import type { Station } from '../types';
import { useStations } from '../composables/useStations';
import { useSelection } from '../composables/useSelection';
import StationTable from './StationTable.vue';
import StationMap from './StationMap.vue';
import StationEditDrawer from './StationEditDrawer.vue';
import BulkActionsBar from './BulkActionsBar.vue';

const { stations, loading, fetchStations, updateStation, bulkUpdateStatus } = useStations();
const { selectedCount, hasSelection, toggle, selectAll, clearSelection, isSelected } = useSelection();

const search = ref('');
const statusFilter = ref('');
const hoveredId = ref<number | null>(null);
const editingStation = ref<Station | null>(null);

const filteredStations = computed(() => {
  let list = stations.value;
  if (statusFilter.value) {
    list = list.filter((s) => s.statut === statusFilter.value);
  }
  if (search.value) {
    const q = search.value.toLowerCase();
    list = list.filter(
      (s) =>
        (s.nom && s.nom.toLowerCase().includes(q)) ||
        (s.ville && s.ville.toLowerCase().includes(q)) ||
        (s.adresse && s.adresse.toLowerCase().includes(q)),
    );
  }
  return list;
});

const allFiltered = computed(() => {
  const ids = filteredStations.value.map((s) => s.id);
  return ids.length > 0 && ids.every((id) => isSelected(id));
});

function onToggleAll() {
  if (allFiltered.value) {
    clearSelection();
  } else {
    selectAll(filteredStations.value.map((s) => s.id));
  }
}

async function onSaveStation(id: number, patch: Partial<Station>) {
  await updateStation(id, patch);
  editingStation.value = null;
}

async function onBulkStatus(statut: string) {
  const ids = [...filteredStations.value.filter((s) => isSelected(s.id)).map((s) => s.id)];
  await bulkUpdateStatus(ids, statut as Station['statut']);
  clearSelection();
}

onMounted(fetchStations);
</script>

<style scoped>
.station-manager {
  padding: 20px;
  height: 100%;
  display: flex;
  flex-direction: column;
}
.toolbar {
  display: flex;
  gap: 8px;
  align-items: center;
}
.search-input {
  padding: 6px 12px;
  border: 1px solid var(--border-normal, #ccc);
  border-radius: 6px;
  font-size: 14px;
  width: 200px;
  background: var(--background-page, #fff);
  color: var(--foreground-normal, #333);
}
.status-filter {
  padding: 6px 10px;
  border: 1px solid var(--border-normal, #ccc);
  border-radius: 6px;
  font-size: 14px;
  background: var(--background-page, #fff);
  color: var(--foreground-normal, #333);
}
.split-layout {
  display: flex;
  gap: 16px;
  flex: 1;
  min-height: 0;
}
.panel-table {
  flex: 1;
  overflow: auto;
  min-width: 0;
}
.panel-map {
  width: 400px;
  flex-shrink: 0;
}
.loading {
  padding: 40px;
  text-align: center;
  color: var(--foreground-subdued, #999);
}
.header-icon {
  margin-right: 8px;
}
</style>
