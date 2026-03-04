import { ref, toRefs } from 'vue';
import { defineLayout, useCollection, useItems, useSync } from '@directus/extensions-sdk';
import LayoutComponent from './layout.vue';
import ActionsComponent from './actions.vue';

export default defineLayout({
  id: 'zone-map',
  name: 'Zone Map',
  icon: 'map',
  component: LayoutComponent,
  slots: {
    options: () => null,
    sidebar: () => null,
    actions: ActionsComponent,
  },
  setup(props, { emit }) {
    const selection = useSync(props, 'selection', emit);
    const layoutOptions = useSync(props, 'layoutOptions', emit);
    const layoutQuery = useSync(props, 'layoutQuery', emit);

    const { collection, filter, filterSystem, search } = toRefs(props);

    const { info, primaryKeyField, fields: fieldsInCollection } = useCollection(collection);

    const page = ref(1);
    const limit = ref(-1);
    const sort = ref(['nom']);
    const fields = ref(['*', 'operateur_id.*']);

    const { items, loading, error, totalPages, itemCount, totalCount, getItems, getTotalCount } =
      useItems(collection, {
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
      totalPages,
      itemCount,
      totalCount,
      selection,
      layoutOptions,
      layoutQuery,
      primaryKeyField,
      info,
      fieldsInCollection,
      search,
      filter,
    };
  },
});
