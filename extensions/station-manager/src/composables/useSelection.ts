import { ref, computed } from 'vue';

export function useSelection() {
  const selectedIds = ref<Set<number>>(new Set());

  const selectedCount = computed(() => selectedIds.value.size);
  const hasSelection = computed(() => selectedIds.value.size > 0);

  function toggle(id: number) {
    const next = new Set(selectedIds.value);
    if (next.has(id)) {
      next.delete(id);
    } else {
      next.add(id);
    }
    selectedIds.value = next;
  }

  function selectAll(ids: number[]) {
    selectedIds.value = new Set(ids);
  }

  function clearSelection() {
    selectedIds.value = new Set();
  }

  function isSelected(id: number) {
    return selectedIds.value.has(id);
  }

  return { selectedIds, selectedCount, hasSelection, toggle, selectAll, clearSelection, isSelected };
}
