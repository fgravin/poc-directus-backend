import { defineModule } from '@directus/extensions-sdk';
import StationManagerView from './components/StationManagerView.vue';

export default defineModule({
  id: 'station-manager',
  name: 'Station Manager',
  icon: 'ev_station',
  routes: [
    {
      path: '',
      component: StationManagerView,
    },
  ],
});
