<template>
  <div class="zone-map-layout">
    <div v-if="loading" class="zone-loading">
      <span>Chargement...</span>
    </div>
    <template v-else>
      <div class="zone-list-panel">
        <div
          v-for="item in filteredItems"
          :key="item.id"
          :ref="(el) => { if (el) rowRefs[item.id] = el as HTMLElement }"
          :class="['zone-row', { highlighted: highlightedId === item.id }]"
          @click="onRowClick(item)"
          @mouseenter="onRowHover(item.id)"
          @mouseleave="onRowHover(null)"
        >
          <input
            type="checkbox"
            :checked="selection.includes(item.id)"
            @click.stop="toggleSelection(item.id)"
            class="zone-checkbox"
          />
          <div
            class="zone-color-dot"
            :style="{ background: getColor(item) }"
          ></div>
          <div class="zone-info">
            <div class="zone-name">{{ item.nom || 'Zone sans nom' }}</div>
            <div class="zone-meta">
              <span v-if="operatorName(item)">{{ operatorName(item) }}</span>
              <span v-if="item.population_couverte"> · {{ formatPop(item.population_couverte) }} hab.</span>
            </div>
            <div v-if="item.description" class="zone-desc">{{ truncate(item.description, 80) }}</div>
          </div>
        </div>
        <div v-if="filteredItems.length === 0" class="zone-empty">
          Aucune zone trouvée
        </div>
      </div>
      <div class="zone-map-panel" ref="mapContainer"></div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref, watch, onMounted, onBeforeUnmount, nextTick, computed } from 'vue';
import { useRouter } from 'vue-router';
import maplibregl from 'maplibre-gl';
import { parsePolygonGeometry } from './utils/geometry';
import type { GeoJSONPolygon } from './utils/geometry';

const OPERATOR_COLORS = ['#e74c3c', '#3498db', '#2ecc71', '#f39c12', '#9b59b6'];
const CARTO_VOYAGER = 'https://basemaps.cartocdn.com/gl/voyager-gl-style/style.json';

const props = defineProps<{
  items: any[];
  loading: boolean;
  selection: (string | number)[];
  search: string | null;
  filter: Record<string, any> | null;
}>();

const emit = defineEmits<{
  (e: 'update:selection', val: (string | number)[]): void;
}>();

const router = useRouter();
const mapContainer = ref<HTMLElement | null>(null);
const highlightedId = ref<number | string | null>(null);
const rowRefs: Record<string | number, HTMLElement> = {};

let map: maplibregl.Map | null = null;
let popup: maplibregl.Popup | null = null;
const SOURCE_ID = 'zones';

const operatorIndex = computed(() => {
  const ids: (number | string)[] = [];
  for (const item of props.items) {
    const opId = getOperatorId(item);
    if (opId !== null && !ids.includes(opId)) ids.push(opId);
  }
  return ids;
});

const filteredItems = computed(() => {
  if (!props.search) return props.items;
  const q = props.search.toLowerCase();
  return props.items.filter((item) => {
    const nom = (item.nom || '').toLowerCase();
    const desc = (item.description || '').toLowerCase();
    const op = operatorName(item).toLowerCase();
    return nom.includes(q) || desc.includes(q) || op.includes(q);
  });
});

const geojsonData = computed(() => {
  const features = filteredItems.value
    .map((item) => {
      const geom = parsePolygonGeometry(item.perimetre);
      if (!geom) return null;
      return {
        type: 'Feature' as const,
        properties: {
          id: item.id,
          nom: item.nom || 'Zone',
          operateur: operatorName(item),
          population: item.population_couverte,
          color: getColor(item),
        },
        geometry: geom,
      };
    })
    .filter(Boolean);

  return {
    type: 'FeatureCollection' as const,
    features,
  };
});

function getOperatorId(item: any): number | string | null {
  if (!item.operateur_id) return null;
  if (typeof item.operateur_id === 'object') return item.operateur_id.id;
  return item.operateur_id;
}

function operatorName(item: any): string {
  if (item.operateur_id && typeof item.operateur_id === 'object') {
    return item.operateur_id.nom || '';
  }
  return '';
}

function getColor(item: any): string {
  const opId = getOperatorId(item);
  if (opId === null) return '#999';
  const idx = operatorIndex.value.indexOf(opId);
  return OPERATOR_COLORS[idx % OPERATOR_COLORS.length];
}

function formatPop(pop: number): string {
  return pop.toLocaleString('fr-FR');
}

function truncate(text: string, len: number): string {
  return text.length > len ? text.slice(0, len) + '...' : text;
}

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

function getBounds(geom: GeoJSONPolygon): maplibregl.LngLatBounds {
  const bounds = new maplibregl.LngLatBounds();
  for (const coord of geom.coordinates[0]) {
    bounds.extend([coord[0], coord[1]]);
  }
  return bounds;
}

function onRowClick(item: any) {
  if (!map) return;
  const geom = parsePolygonGeometry(item.perimetre);
  if (!geom) return;
  map.fitBounds(getBounds(geom), { padding: 60, duration: 500 });
}

function onRowHover(id: number | string | null) {
  highlightedId.value = id;
  updateHighlight(id);
}

function updateHighlight(id: number | string | null) {
  if (!map || !map.getSource(SOURCE_ID)) return;

  // Update fill highlight
  map.setPaintProperty('zones-fill', 'fill-opacity', [
    'case',
    ['==', ['get', 'id'], id ?? ''],
    0.4,
    0.15,
  ]);
  map.setPaintProperty('zones-outline', 'line-width', [
    'case',
    ['==', ['get', 'id'], id ?? ''],
    4,
    2,
  ]);
}

function initMap() {
  if (!mapContainer.value || map) return;

  map = new maplibregl.Map({
    container: mapContainer.value,
    style: CARTO_VOYAGER,
    center: [2.3, 46.6],
    zoom: 5,
    attributionControl: true,
  });

  map.addControl(new maplibregl.NavigationControl(), 'top-right');

  popup = new maplibregl.Popup({
    closeButton: false,
    closeOnClick: false,
  });

  map.on('load', () => {
    addSourceAndLayers();
    fitToData();
  });

  map.on('mousemove', 'zones-fill', (e) => {
    if (!e.features || e.features.length === 0) return;
    const feature = e.features[0];
    const id = feature.properties?.id;
    highlightedId.value = id;
    updateHighlight(id);
    map!.getCanvas().style.cursor = 'pointer';

    const props = feature.properties!;
    const html =
      `<strong>${props.nom}</strong>` +
      (props.operateur ? `<br/>${props.operateur}` : '') +
      (props.population ? `<br/>Population: ${Number(props.population).toLocaleString('fr-FR')}` : '');
    popup!.setLngLat(e.lngLat).setHTML(html).addTo(map!);
  });

  map.on('mouseleave', 'zones-fill', () => {
    highlightedId.value = null;
    updateHighlight(null);
    map!.getCanvas().style.cursor = '';
    popup!.remove();
  });

  map.on('click', 'zones-fill', (e) => {
    if (!e.features || e.features.length === 0) return;
    const id = e.features[0].properties?.id;
    if (id != null) {
      router.push(`/content/zones_de_couverture/${id}`);
    }
  });
}

function addSourceAndLayers() {
  if (!map) return;

  if (map.getSource(SOURCE_ID)) {
    (map.getSource(SOURCE_ID) as maplibregl.GeoJSONSource).setData(geojsonData.value as any);
    return;
  }

  map.addSource(SOURCE_ID, {
    type: 'geojson',
    data: geojsonData.value as any,
  });

  map.addLayer({
    id: 'zones-fill',
    type: 'fill',
    source: SOURCE_ID,
    paint: {
      'fill-color': ['get', 'color'],
      'fill-opacity': 0.15,
    },
  });

  map.addLayer({
    id: 'zones-outline',
    type: 'line',
    source: SOURCE_ID,
    paint: {
      'line-color': ['get', 'color'],
      'line-width': 2,
    },
  });
}

function fitToData() {
  if (!map || filteredItems.value.length === 0) return;

  const bounds = new maplibregl.LngLatBounds();
  let hasValidBounds = false;

  for (const item of filteredItems.value) {
    const geom = parsePolygonGeometry(item.perimetre);
    if (!geom) continue;
    for (const coord of geom.coordinates[0]) {
      bounds.extend([coord[0], coord[1]]);
      hasValidBounds = true;
    }
  }

  if (hasValidBounds) {
    map.fitBounds(bounds, { padding: 60, duration: 500 });
  }
}

function updateMapData() {
  if (!map || !map.isStyleLoaded()) return;

  if (map.getSource(SOURCE_ID)) {
    (map.getSource(SOURCE_ID) as maplibregl.GeoJSONSource).setData(geojsonData.value as any);
  } else {
    addSourceAndLayers();
  }

  fitToData();
}

onMounted(() => {
  nextTick(() => initMap());
});

onBeforeUnmount(() => {
  if (popup) {
    popup.remove();
    popup = null;
  }
  if (map) {
    map.remove();
    map = null;
  }
});

watch(geojsonData, () => {
  nextTick(() => {
    if (!map) {
      initMap();
    } else {
      updateMapData();
    }
  });
});
</script>

<style>
@import 'maplibre-gl/dist/maplibre-gl.css';
</style>

<style scoped>
.zone-map-layout {
  display: flex;
  height: 100%;
  width: 100%;
  overflow: hidden;
}

.zone-loading {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 100%;
  height: 100%;
  color: var(--theme--foreground-subdued);
}

.zone-list-panel {
  width: 50%;
  overflow-y: auto;
  border-right: 1px solid var(--theme--border-color);
  background: var(--theme--background);
}

.zone-map-panel {
  width: 50%;
  height: 100%;
}

.zone-row {
  display: flex;
  align-items: flex-start;
  gap: 10px;
  padding: 12px 16px;
  border-bottom: 1px solid var(--theme--border-color-subdued);
  cursor: pointer;
  transition: background 0.15s;
}

.zone-row:hover,
.zone-row.highlighted {
  background: var(--theme--background-accent);
}

.zone-checkbox {
  margin-top: 3px;
  cursor: pointer;
  flex-shrink: 0;
}

.zone-color-dot {
  width: 12px;
  height: 12px;
  border-radius: 50%;
  flex-shrink: 0;
  margin-top: 4px;
}

.zone-info {
  flex: 1;
  min-width: 0;
}

.zone-name {
  font-weight: 600;
  font-size: 14px;
  color: var(--theme--foreground);
}

.zone-meta {
  font-size: 12px;
  color: var(--theme--foreground-subdued);
  margin-top: 2px;
}

.zone-desc {
  font-size: 12px;
  color: var(--theme--foreground-subdued);
  margin-top: 4px;
  line-height: 1.4;
}

.zone-empty {
  padding: 32px 16px;
  text-align: center;
  color: var(--theme--foreground-subdued);
}
</style>
