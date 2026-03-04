export interface GeoJSONPolygon {
  type: 'Polygon';
  coordinates: number[][][];
}

export function parsePolygonGeometry(geom: unknown): GeoJSONPolygon | null {
  if (!geom) return null;

  if (typeof geom === 'object' && geom !== null && 'type' in geom) {
    const g = geom as { type: string; coordinates?: number[][][] };
    if (g.type === 'Polygon') return g as GeoJSONPolygon;
    return null;
  }

  if (typeof geom === 'string') {
    try {
      const parsed = JSON.parse(geom);
      if (parsed && parsed.type === 'Polygon') return parsed;
    } catch {
      // not JSON, try WKT
    }

    const polyMatch = geom.match(/POLYGON\s*\(\((.+)\)\)/i);
    if (polyMatch) {
      const coords = polyMatch[1].split(',').map((p: string) => {
        const [lon, lat] = p.trim().split(/\s+/).map(Number);
        return [lon, lat];
      });
      return { type: 'Polygon', coordinates: [coords] };
    }
  }

  return null;
}
