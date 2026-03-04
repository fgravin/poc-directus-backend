import { defineModule } from '@directus/extensions-sdk';
import OperateurList from './components/OperateurList.vue';
import OperateurDetail from './components/OperateurDetail.vue';

export default defineModule({
  id: 'operateur-form',
  name: 'Opérateurs',
  icon: 'business',
  routes: [
    {
      path: '',
      component: OperateurList,
    },
    {
      path: ':id',
      component: OperateurDetail,
      props: true,
    },
  ],
});
