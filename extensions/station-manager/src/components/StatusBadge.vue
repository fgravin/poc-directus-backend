<template>
  <span class="status-badge" :class="statut">{{ label }}</span>
</template>

<script setup lang="ts">
import { computed } from 'vue';

const props = defineProps<{ statut: string }>();

const label = computed(() => {
  const labels: Record<string, string> = {
    active: 'Active',
    maintenance: 'Maintenance',
    hors_service: 'Hors service',
  };
  return labels[props.statut] || props.statut;
});
</script>

<style scoped>
.status-badge {
  display: inline-block;
  padding: 2px 10px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 600;
  white-space: nowrap;
}
.status-badge.active {
  background: #d4edda;
  color: #155724;
}
.status-badge.maintenance {
  background: #fff3cd;
  color: #856404;
}
.status-badge.hors_service {
  background: #f8d7da;
  color: #721c24;
}
</style>
