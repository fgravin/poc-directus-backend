<template>
  <private-view title="Opérateurs">
    <template #title-outer:prepend>
      <v-button class="header-icon" rounded disabled icon secondary>
        <v-icon name="business" />
      </v-button>
    </template>

    <div class="operateur-list">
      <div v-if="loading" class="loading">Chargement...</div>
      <table v-else class="table">
        <thead>
          <tr>
            <th>Nom</th>
            <th>Email</th>
            <th>Téléphone</th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="op in operateurs"
            :key="op.id"
            class="row"
            @click="$router.push(`/operateur-form/${op.id}`)"
          >
            <td>{{ op.nom }}</td>
            <td>{{ op.contact_email || '—' }}</td>
            <td>{{ op.telephone || '—' }}</td>
          </tr>
          <tr v-if="operateurs.length === 0">
            <td colspan="3" class="empty">Aucun opérateur trouvé</td>
          </tr>
        </tbody>
      </table>
    </div>
  </private-view>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue';
import { useApi } from '@directus/extensions-sdk';

interface Operateur {
  id: number;
  nom: string;
  contact_email: string | null;
  telephone: string | null;
}

const api = useApi();
const operateurs = ref<Operateur[]>([]);
const loading = ref(false);

async function fetchOperateurs() {
  loading.value = true;
  try {
    const res = await api.get('/items/operateurs', {
      params: { fields: 'id,nom,contact_email,telephone', limit: -1 },
    });
    operateurs.value = res.data.data;
  } finally {
    loading.value = false;
  }
}

onMounted(fetchOperateurs);
</script>

<style scoped>
.operateur-list {
  padding: 20px;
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
.header-icon {
  margin-right: 8px;
}
</style>
