export interface Operateur {
  id: number;
  nom: string;
  contact_email: string | null;
  telephone: string | null;
  site_web: string | null;
  logo_url: string | null;
}

export interface Station {
  id: number;
  nom: string;
  adresse: string | null;
  ville: string | null;
  code_postal: string | null;
  position: unknown;
  puissance_kw: number | null;
  nombre_bornes: number | null;
  type_prise: string | null;
  statut: 'active' | 'maintenance' | 'hors_service';
  operateur_id: number | Operateur | null;
  mise_en_service: string | null;
}

export interface GeoJSONPoint {
  type: 'Point';
  coordinates: [number, number];
}
