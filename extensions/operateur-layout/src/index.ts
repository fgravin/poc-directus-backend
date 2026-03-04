import { ref, toRefs } from 'vue';
import { defineLayout, useCollection, useItems, useSync } from '@directus/extensions-sdk';
import LayoutComponent from './layout.vue';

export default defineLayout({
  id: 'operateur-custom',
  name: 'Opérateurs (custom form)',
  icon: 'business',
  component: LayoutComponent,
  slots: {
    options: () => null,
    sidebar: () => null,
    actions: () => null,
  },
  setup(props, { emit }) {
    const selection = useSync(props, 'selection', emit);

    const { collection, filter, filterSystem, search } = toRefs(props);

    const { primaryKeyField } = useCollection(collection);

    const page = ref(1);
    const limit = ref(-1);
    const sort = ref(['nom']);
    const fields = ref(['id', 'nom', 'contact_email', 'telephone', 'created_at']);

    const { items, loading, error, totalCount } = useItems(collection, {
      sort,
      limit,
      page,
      fields,
      filter,
      search,
      filterSystem,
    });

    return {
      items,
      loading,
      error,
      totalCount,
      selection,
      primaryKeyField,
    };
  },
});
