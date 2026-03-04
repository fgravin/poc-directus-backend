<template>
  <div ref="mapContainer" class="map-container"></div>
</template>

<script setup lang="ts">
import { ref, onMounted, onBeforeUnmount, watch } from 'vue';
import 'leaflet/dist/leaflet.css';
import L from 'leaflet';
import type { Station } from '../types';
import { parseGeometry } from '../utils/geometry';

const STATUS_COLORS: Record<string, string> = {
  active: '#2ecc71',
  maintenance: '#f39c12',
  hors_service: '#e74c3c',
};

const props = defineProps<{
  stations: Station[];
  hoveredId: number | null;
}>();

const emit = defineEmits<{
  (e: 'click', station: Station): void;
  (e: 'hover', id: number | null): void;
}>();

const mapContainer = ref<HTMLElement | null>(null);
let map: L.Map | null = null;
const markers = new Map<number, L.CircleMarker>();

onMounted(() => {
  if (!mapContainer.value) return;

  map = L.map(mapContainer.value).setView([46.6, 2.3], 6);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '&copy; OpenStreetMap',
    maxZoom: 19,
  }).addTo(map);

  renderMarkers();
});

onBeforeUnmount(() => {
  if (map) {
    map.remove();
    map = null;
  }
});

function renderMarkers() {
  if (!map) return;

  markers.forEach((m) => m.remove());
  markers.clear();

  props.stations.forEach((station) => {
    const geom = parseGeometry(station.position);
    if (!geom || geom.type !== 'Point') return;

    const color = STATUS_COLORS[station.statut] || STATUS_COLORS.active;
    const marker = L.circleMarker([geom.coordinates[1], geom.coordinates[0]], {
      radius: 7,
      fillColor: color,
      color: '#fff',
      weight: 2,
      opacity: 1,
      fillOpacity: 0.9,
    }).addTo(map!);

    marker.bindTooltip(station.nom, { direction: 'top', offset: [0, -8] });
    marker.on('click', () => emit('click', station));
    marker.on('mouseover', () => emit('hover', station.id));
    marker.on('mouseout', () => emit('hover', null));

    markers.set(station.id, marker);
  });
}

watch(() => props.stations, renderMarkers, { deep: true });

watch(() => props.hoveredId, (newId, oldId) => {
  if (oldId != null) {
    const prev = markers.get(oldId);
    if (prev) prev.setRadius(7);
  }
  if (newId != null) {
    const curr = markers.get(newId);
    if (curr) {
      curr.setRadius(12);
      curr.bringToFront();
    }
  }
});
</script>

<style scoped>
.map-container {
  width: 100%;
  height: 100%;
  min-height: 300px;
  border-radius: 8px;
  overflow: hidden;
}
</style>
