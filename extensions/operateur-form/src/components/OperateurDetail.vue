<template>
  <private-view :title="operateur ? operateur.nom : 'Opérateur'">
    <template #title-outer:prepend>
      <v-button class="header-icon" rounded icon secondary @click="$router.push('/operateur-form')">
        <v-icon name="arrow_back" />
      </v-button>
    </template>

    <template #actions>
      <v-button
        v-tooltip.bottom="'Supprimer'"
        rounded
        icon
        secondary
        kind="danger"
        :disabled="saving"
        @click="showDeleteConfirm = true"
      >
        <v-icon name="delete" />
      </v-button>
      <v-button
        v-tooltip.bottom="'Enregistrer'"
        rounded
        icon
        :loading="saving"
        @click="save"
      >
        <v-icon name="check" />
      </v-button>
    </template>

    <div v-if="loading" class="loading">Chargement...</div>

    <div v-else-if="operateur" class="detail-page">
      <!-- Summary cards -->
      <div class="summary-cards">
        <div class="card">
          <div class="card-value">{{ stationsCount }}</div>
          <div class="card-label">Stations</div>
        </div>
        <div class="card">
          <div class="card-value">{{ zonesCount }}</div>
          <div class="card-label">Zones de couverture</div>
        </div>
        <div class="card">
          <div class="card-value">{{ formatDate(operateur.created_at) }}</div>
          <div class="card-label">Créé le</div>
        </div>
      </div>

      <!-- Form -->
      <div class="form">
        <div class="field">
          <label class="field-label">Nom <span class="required">*</span></label>
          <input v-model="form.nom" type="text" class="field-input" required />
        </div>

        <div class="field">
          <label class="field-label">Email de contact</label>
          <input v-model="form.contact_email" type="email" class="field-input" />
        </div>

        <div class="field">
          <label class="field-label">Téléphone</label>
          <input v-model="form.telephone" type="tel" class="field-input" />
        </div>

        <div class="field">
          <label class="field-label">Site web</label>
          <input v-model="form.site_web" type="url" class="field-input" placeholder="https://" />
        </div>

        <div class="field">
          <label class="field-label">URL du logo</label>
          <input v-model="form.logo_url" type="url" class="field-input" placeholder="https://" />
          <div v-if="form.logo_url" class="logo-preview">
            <img :src="form.logo_url" alt="Logo preview" @error="logoError = true" />
            <span v-if="logoError" class="logo-error">Image non disponible</span>
          </div>
        </div>
      </div>
    </div>

    <!-- Delete confirmation dialog -->
    <v-dialog v-model="showDeleteConfirm" @esc="showDeleteConfirm = false">
      <v-card>
        <v-card-title>Supprimer cet opérateur ?</v-card-title>
        <v-card-text>Cette action est irréversible.</v-card-text>
        <v-card-actions>
          <v-button secondary @click="showDeleteConfirm = false">Annuler</v-button>
          <v-button kind="danger" :loading="deleting" @click="confirmDelete">Supprimer</v-button>
        </v-card-actions>
      </v-card>
    </v-dialog>
  </private-view>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, watch } from 'vue';
import { useApi } from '@directus/extensions-sdk';
import { useRouter } from 'vue-router';

const props = defineProps<{ id: string }>();

const api = useApi();
const router = useRouter();

interface Operateur {
  id: number;
  nom: string;
  contact_email: string | null;
  telephone: string | null;
  site_web: string | null;
  logo_url: string | null;
  created_at: string;
}

const operateur = ref<Operateur | null>(null);
const loading = ref(false);
const saving = ref(false);
const deleting = ref(false);
const showDeleteConfirm = ref(false);
const logoError = ref(false);
const stationsCount = ref(0);
const zonesCount = ref(0);

const form = reactive({
  nom: '',
  contact_email: '',
  telephone: '',
  site_web: '',
  logo_url: '',
});

watch(() => form.logo_url, () => {
  logoError.value = false;
});

function formatDate(dateStr: string): string {
  return new Date(dateStr).toLocaleDateString('fr-FR', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  });
}

async function fetchOperateur() {
  loading.value = true;
  try {
    const [opRes, stationsRes, zonesRes] = await Promise.all([
      api.get(`/items/operateurs/${props.id}`),
      api.get('/items/stations', {
        params: { filter: { operateur_id: { _eq: props.id } }, aggregate: { count: 'id' } },
      }),
      api.get('/items/zones_de_couverture', {
        params: { filter: { operateur_id: { _eq: props.id } }, aggregate: { count: 'id' } },
      }),
    ]);

    const op = opRes.data.data;
    operateur.value = op;

    form.nom = op.nom || '';
    form.contact_email = op.contact_email || '';
    form.telephone = op.telephone || '';
    form.site_web = op.site_web || '';
    form.logo_url = op.logo_url || '';

    stationsCount.value = Number(stationsRes.data.data?.[0]?.count?.id ?? 0);
    zonesCount.value = Number(zonesRes.data.data?.[0]?.count?.id ?? 0);
  } finally {
    loading.value = false;
  }
}

async function save() {
  saving.value = true;
  try {
    await api.patch(`/items/operateurs/${props.id}`, {
      nom: form.nom,
      contact_email: form.contact_email || null,
      telephone: form.telephone || null,
      site_web: form.site_web || null,
      logo_url: form.logo_url || null,
    });
    const res = await api.get(`/items/operateurs/${props.id}`);
    operateur.value = res.data.data;
  } finally {
    saving.value = false;
  }
}

async function confirmDelete() {
  deleting.value = true;
  try {
    await api.delete(`/items/operateurs/${props.id}`);
    router.push('/operateur-form');
  } finally {
    deleting.value = false;
  }
}

onMounted(fetchOperateur);
</script>

<style scoped>
.detail-page {
  padding: 20px;
  max-width: 720px;
}
.summary-cards {
  display: flex;
  gap: 16px;
  margin-bottom: 28px;
}
.card {
  flex: 1;
  background: var(--background-normal, #f5f5f5);
  border-radius: 8px;
  padding: 16px;
  text-align: center;
}
.card-value {
  font-size: 20px;
  font-weight: 700;
  color: var(--foreground-normal, #333);
}
.card-label {
  font-size: 12px;
  color: var(--foreground-subdued, #999);
  margin-top: 4px;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}
.form {
  display: flex;
  flex-direction: column;
  gap: 20px;
}
.field-label {
  display: block;
  font-size: 13px;
  font-weight: 600;
  color: var(--foreground-normal, #333);
  margin-bottom: 6px;
}
.required {
  color: var(--danger, #e35169);
}
.field-input {
  width: 100%;
  padding: 10px 12px;
  border: 1px solid var(--border-normal, #ccc);
  border-radius: 6px;
  font-size: 14px;
  background: var(--background-page, #fff);
  color: var(--foreground-normal, #333);
  transition: border-color 0.15s;
  box-sizing: border-box;
}
.field-input:focus {
  outline: none;
  border-color: var(--primary, #6644ff);
  box-shadow: 0 0 0 2px var(--primary-10, rgba(102, 68, 255, 0.1));
}
.logo-preview {
  margin-top: 8px;
}
.logo-preview img {
  max-width: 200px;
  max-height: 100px;
  border-radius: 6px;
  border: 1px solid var(--border-subdued, #f0f0f0);
}
.logo-error {
  font-size: 12px;
  color: var(--danger, #e35169);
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
