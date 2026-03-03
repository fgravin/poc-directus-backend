const DIRECTUS_URL = window.location.protocol + '//' + window.location.hostname + ':8055';
const OPERATOR_COLORS = ['#e74c3c', '#3498db', '#2ecc71', '#f39c12', '#9b59b6'];
const STATUS_COLORS = { active: '#2ecc71', maintenance: '#f39c12', hors_service: '#e74c3c' };

const map = L.map('map').setView([46.6, 2.3], 6);
L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
  attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
  maxZoom: 19
}).addTo(map);

const operatorLayers = {};
const zoneLayers = {};
let allOperators = [];

// Sidebar toggle for mobile
document.getElementById('sidebar-toggle').addEventListener('click', () => {
  document.getElementById('sidebar').classList.toggle('open');
});

function showError(msg) {
  const banner = document.getElementById('error-banner');
  banner.textContent = msg;
  banner.classList.remove('hidden');
}

function parseGeometry(geom) {
  if (!geom) return null;
  if (typeof geom === 'object' && geom.type) return geom;
  if (typeof geom === 'string') {
    try { return JSON.parse(geom); } catch (e) { /* not JSON */ }
    // Try WKT POINT
    const pointMatch = geom.match(/POINT\s*\(\s*([-\d.]+)\s+([-\d.]+)\s*\)/i);
    if (pointMatch) return { type: 'Point', coordinates: [parseFloat(pointMatch[1]), parseFloat(pointMatch[2])] };
    // Try WKT POLYGON
    const polyMatch = geom.match(/POLYGON\s*\(\((.+)\)\)/i);
    if (polyMatch) {
      const coords = polyMatch[1].split(',').map(p => {
        const [lon, lat] = p.trim().split(/\s+/).map(Number);
        return [lon, lat];
      });
      return { type: 'Polygon', coordinates: [coords] };
    }
  }
  return null;
}

async function fetchFromDirectus(endpoint) {
  const url = `${DIRECTUS_URL}${endpoint}`;
  let res = await fetch(url);
  if (res.status === 403) {
    showError(
      'Erreur 403 : Accès refusé. Configurez les permissions du rôle "Public" dans Directus ' +
      '(Settings → Access Control → Public) pour autoriser la lecture des collections stations, ' +
      'operateurs et zones_de_couverture.'
    );
    return null;
  }
  if (!res.ok) {
    showError(`Erreur ${res.status} lors du chargement des données.`);
    return null;
  }
  const json = await res.json();
  return json.data;
}

function getOperatorColor(operatorId) {
  const idx = allOperators.findIndex(o => o.id === operatorId);
  return OPERATOR_COLORS[idx % OPERATOR_COLORS.length];
}

function buildPopup(station) {
  const op = station.operateur_id;
  const operatorName = (op && typeof op === 'object') ? op.nom : 'Inconnu';
  const statusClass = station.statut || 'active';
  return `
    <div class="popup-title">${station.nom || 'Station'}</div>
    <div class="popup-field"><strong>Opérateur :</strong> ${operatorName}</div>
    <div class="popup-field"><strong>Adresse :</strong> ${station.adresse || ''}, ${station.ville || ''} ${station.code_postal || ''}</div>
    <div class="popup-field"><strong>Puissance :</strong> ${station.puissance_kw || '?'} kW</div>
    <div class="popup-field"><strong>Bornes :</strong> ${station.nombre_bornes || '?'}</div>
    <div class="popup-field"><strong>Prises :</strong> ${station.type_prise || '?'}</div>
    <div class="popup-field"><strong>Statut :</strong> <span class="status-badge ${statusClass}">${statusClass.replace('_', ' ')}</span></div>
  `;
}

function renderStations(stations) {
  stations.forEach(station => {
    const geom = parseGeometry(station.position);
    if (!geom || geom.type !== 'Point') return;

    const opId = (station.operateur_id && typeof station.operateur_id === 'object')
      ? station.operateur_id.id : station.operateur_id;
    const color = getOperatorColor(opId);
    const statusColor = STATUS_COLORS[station.statut] || STATUS_COLORS.active;

    const marker = L.circleMarker([geom.coordinates[1], geom.coordinates[0]], {
      radius: 7,
      fillColor: color,
      color: statusColor,
      weight: 2,
      opacity: 1,
      fillOpacity: 0.8
    }).bindPopup(buildPopup(station));

    if (!operatorLayers[opId]) operatorLayers[opId] = L.layerGroup().addTo(map);
    marker.addTo(operatorLayers[opId]);
  });
}

function renderZones(zones) {
  zones.forEach(zone => {
    const geom = parseGeometry(zone.perimetre);
    if (!geom || geom.type !== 'Polygon') return;

    const opId = (zone.operateur_id && typeof zone.operateur_id === 'object')
      ? zone.operateur_id.id : zone.operateur_id;
    const color = getOperatorColor(opId);

    const latlngs = geom.coordinates[0].map(c => [c[1], c[0]]);
    const polygon = L.polygon(latlngs, {
      color: color,
      fillColor: color,
      fillOpacity: 0.15,
      weight: 2
    }).bindPopup(`<div class="popup-title">${zone.nom || 'Zone'}</div>
      <div class="popup-field">${zone.description || ''}</div>
      <div class="popup-field"><strong>Population :</strong> ${zone.population_couverte ? zone.population_couverte.toLocaleString('fr-FR') : '?'}</div>`);

    if (!zoneLayers[opId]) zoneLayers[opId] = L.layerGroup().addTo(map);
    polygon.addTo(zoneLayers[opId]);
  });
}

function renderSidebar(operators, stations) {
  const list = document.getElementById('operators-list');
  list.innerHTML = '';

  operators.forEach((op, idx) => {
    const color = OPERATOR_COLORS[idx % OPERATOR_COLORS.length];
    const stationCount = stations.filter(s => {
      const opId = (s.operateur_id && typeof s.operateur_id === 'object') ? s.operateur_id.id : s.operateur_id;
      return opId === op.id;
    }).length;

    const card = document.createElement('div');
    card.className = 'operator-card';
    card.innerHTML = `
      <div class="operator-color" style="background:${color}"></div>
      <div class="operator-info">
        <div class="operator-name">${op.nom}</div>
        <div class="operator-stats">${stationCount} station${stationCount !== 1 ? 's' : ''}</div>
      </div>
      <div class="operator-toggle">visible</div>
    `;

    let visible = true;
    card.addEventListener('click', () => {
      visible = !visible;
      card.classList.toggle('disabled', !visible);
      card.querySelector('.operator-toggle').textContent = visible ? 'visible' : 'masqué';

      if (operatorLayers[op.id]) {
        visible ? map.addLayer(operatorLayers[op.id]) : map.removeLayer(operatorLayers[op.id]);
      }
      if (zoneLayers[op.id]) {
        visible ? map.addLayer(zoneLayers[op.id]) : map.removeLayer(zoneLayers[op.id]);
      }
    });

    list.appendChild(card);
  });
}

async function init() {
  const [operators, stations, zones] = await Promise.all([
    fetchFromDirectus('/items/operateurs?fields=*&limit=-1'),
    fetchFromDirectus('/items/stations?fields=*,operateur_id.*&limit=-1'),
    fetchFromDirectus('/items/zones_de_couverture?fields=*,operateur_id.*&limit=-1')
  ]);

  if (!operators && !stations && !zones) return;

  allOperators = operators || [];
  const stationsList = stations || [];
  const zonesList = zones || [];

  renderStations(stationsList);
  renderZones(zonesList);
  renderSidebar(allOperators, stationsList);

  // Layer control
  const overlays = {};
  allOperators.forEach((op, idx) => {
    const name = `<span style="color:${OPERATOR_COLORS[idx % OPERATOR_COLORS.length]}">●</span> ${op.nom}`;
    if (operatorLayers[op.id]) overlays[name + ' (stations)'] = operatorLayers[op.id];
    if (zoneLayers[op.id]) overlays[name + ' (zones)'] = zoneLayers[op.id];
  });
  if (Object.keys(overlays).length > 0) {
    L.control.layers(null, overlays, { collapsed: true }).addTo(map);
  }
}

init();
