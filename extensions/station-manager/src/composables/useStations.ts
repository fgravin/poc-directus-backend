import { ref } from 'vue';
import { useApi } from '@directus/extensions-sdk';
import type { Station, Operateur } from '../types';

export function useStations() {
  const api = useApi();
  const stations = ref<Station[]>([]);
  const operateurs = ref<Operateur[]>([]);
  const loading = ref(false);

  async function fetchStations() {
    loading.value = true;
    try {
      const [stationsRes, operateursRes] = await Promise.all([
        api.get('/items/stations', {
          params: { fields: '*,operateur_id.*', limit: -1 },
        }),
        api.get('/items/operateurs', {
          params: { fields: '*', limit: -1 },
        }),
      ]);
      stations.value = stationsRes.data.data;
      operateurs.value = operateursRes.data.data;
    } finally {
      loading.value = false;
    }
  }

  async function updateStation(id: number, patch: Partial<Station>) {
    await api.patch(`/items/stations/${id}`, patch);
    const idx = stations.value.findIndex((s) => s.id === id);
    if (idx !== -1) {
      stations.value[idx] = { ...stations.value[idx], ...patch };
    }
  }

  async function bulkUpdateStatus(ids: number[], statut: Station['statut']) {
    await api.patch('/items/stations', {
      keys: ids,
      data: { statut },
    });
    stations.value = stations.value.map((s) =>
      ids.includes(s.id) ? { ...s, statut } : s,
    );
  }

  return { stations, operateurs, loading, fetchStations, updateStation, bulkUpdateStatus };
}
