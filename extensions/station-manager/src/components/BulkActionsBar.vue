<template>
  <div v-if="count > 0" class="bulk-bar">
    <span class="bulk-count">{{ count }} station{{ count > 1 ? 's' : '' }} sélectionnée{{ count > 1 ? 's' : '' }}</span>
    <button class="bulk-btn active" @click="$emit('bulk-status', 'active')">Active</button>
    <button class="bulk-btn maintenance" @click="$emit('bulk-status', 'maintenance')">Maintenance</button>
    <button class="bulk-btn hors_service" @click="$emit('bulk-status', 'hors_service')">Hors service</button>
    <button class="bulk-btn clear" @click="$emit('clear')">Annuler</button>
  </div>
</template>

<script setup lang="ts">
defineProps<{ count: number }>();
defineEmits<{
  (e: 'bulk-status', statut: string): void;
  (e: 'clear'): void;
}>();
</script>

<style scoped>
.bulk-bar {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px 16px;
  background: var(--background-normal, #f0f4f9);
  border-radius: 8px;
  margin-bottom: 12px;
}
.bulk-count {
  font-weight: 600;
  margin-right: 8px;
  font-size: 14px;
}
.bulk-btn {
  border: none;
  padding: 4px 14px;
  border-radius: 6px;
  cursor: pointer;
  font-size: 13px;
  font-weight: 500;
}
.bulk-btn.active { background: #d4edda; color: #155724; }
.bulk-btn.maintenance { background: #fff3cd; color: #856404; }
.bulk-btn.hors_service { background: #f8d7da; color: #721c24; }
.bulk-btn.clear { background: var(--border-subdued, #ddd); color: var(--foreground-normal, #333); }
.bulk-btn:hover { opacity: 0.85; }
</style>
