<template>
  <span class="zone-count">{{ totalCount }} zone{{ totalCount !== 1 ? 's' : '' }}</span>
</template>

<script setup lang="ts">
defineProps<{
  totalCount: number;
}>();
</script>

<style scoped>
.zone-count {
  font-size: 14px;
  color: var(--theme--foreground-subdued);
  padding: 0 8px;
}
</style>
