<template>
  <div v-if="station" class="drawer">
    <div class="drawer-header">
      <h3>Modifier la station</h3>
      <button class="close-btn" @click="$emit('close')">&times;</button>
    </div>

    <div class="drawer-body">
      <label>Nom
        <input v-model="form.nom" type="text" />
      </label>
      <label>Adresse
        <input v-model="form.adresse" type="text" />
      </label>
      <label>Ville
        <input v-model="form.ville" type="text" />
      </label>
      <label>Code postal
        <input v-model="form.code_postal" type="text" />
      </label>
      <label>Statut
        <select v-model="form.statut">
          <option value="active">Active</option>
          <option value="maintenance">Maintenance</option>
          <option value="hors_service">Hors service</option>
        </select>
      </label>
      <label>Puissance (kW)
        <input v-model.number="form.puissance_kw" type="number" step="0.01" />
      </label>
      <label>Nombre de bornes
        <input v-model.number="form.nombre_bornes" type="number" />
      </label>
      <label>Type de prise
        <input v-model="form.type_prise" type="text" />
      </label>
    </div>

    <div class="drawer-footer">
      <button class="btn-cancel" @click="$emit('close')">Annuler</button>
      <button class="btn-save" :disabled="saving" @click="save">{{ saving ? 'Saving...' : 'Enregistrer' }}</button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, watch } from 'vue';
import type { Station } from '../types';

const props = defineProps<{
  station: Station | null;
}>();

const emit = defineEmits<{
  (e: 'close'): void;
  (e: 'save', id: number, patch: Partial<Station>): void;
}>();

const saving = ref(false);
const form = ref({
  nom: '',
  adresse: '',
  ville: '',
  code_postal: '',
  statut: 'active' as Station['statut'],
  puissance_kw: 0,
  nombre_bornes: 0,
  type_prise: '',
});

watch(() => props.station, (s) => {
  if (s) {
    form.value = {
      nom: s.nom || '',
      adresse: s.adresse || '',
      ville: s.ville || '',
      code_postal: s.code_postal || '',
      statut: s.statut || 'active',
      puissance_kw: s.puissance_kw || 0,
      nombre_bornes: s.nombre_bornes || 0,
      type_prise: s.type_prise || '',
    };
  }
}, { immediate: true });

async function save() {
  if (!props.station) return;
  saving.value = true;
  emit('save', props.station.id, { ...form.value });
  saving.value = false;
}
</script>

<style scoped>
.drawer {
  display: flex;
  flex-direction: column;
  height: 100%;
  padding: 16px;
}
.drawer-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}
.drawer-header h3 {
  margin: 0;
  font-size: 16px;
}
.close-btn {
  border: none;
  background: none;
  font-size: 22px;
  cursor: pointer;
  color: var(--foreground-subdued, #999);
}
.drawer-body {
  flex: 1;
  overflow: auto;
  display: flex;
  flex-direction: column;
  gap: 12px;
}
.drawer-body label {
  display: flex;
  flex-direction: column;
  gap: 4px;
  font-size: 13px;
  font-weight: 600;
  color: var(--foreground-subdued, #666);
}
.drawer-body input,
.drawer-body select {
  padding: 8px;
  border: 1px solid var(--border-normal, #ccc);
  border-radius: 6px;
  font-size: 14px;
  background: var(--background-page, #fff);
  color: var(--foreground-normal, #333);
}
.drawer-footer {
  display: flex;
  gap: 8px;
  justify-content: flex-end;
  margin-top: 16px;
  padding-top: 12px;
  border-top: 1px solid var(--border-subdued, #e4e4e4);
}
.btn-cancel {
  padding: 6px 16px;
  border: 1px solid var(--border-normal, #ccc);
  border-radius: 6px;
  background: transparent;
  cursor: pointer;
  font-size: 14px;
}
.btn-save {
  padding: 6px 16px;
  border: none;
  border-radius: 6px;
  background: var(--primary, #6644ff);
  color: #fff;
  cursor: pointer;
  font-size: 14px;
  font-weight: 600;
}
.btn-save:disabled {
  opacity: 0.6;
  cursor: default;
}
</style>
