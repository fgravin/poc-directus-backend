import type { GeoJSONPoint } from '../types';

export function parseGeometry(geom: unknown): GeoJSONPoint | null {
  if (!geom) return null;

  if (typeof geom === 'object' && geom !== null && 'type' in geom) {
    return geom as GeoJSONPoint;
  }

  if (typeof geom === 'string') {
    try {
      const parsed = JSON.parse(geom);
      if (parsed && parsed.type === 'Point') return parsed;
    } catch {
      // not JSON, try WKT
    }

    const pointMatch = geom.match(/POINT\s*\(\s*([-\d.]+)\s+([-\d.]+)\s*\)/i);
    if (pointMatch) {
      return {
        type: 'Point',
        coordinates: [parseFloat(pointMatch[1]), parseFloat(pointMatch[2])],
      };
    }
  }

  return null;
}
