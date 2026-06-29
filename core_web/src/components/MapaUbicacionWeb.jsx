import React from 'react'
import { MapPin, Navigation } from 'lucide-react'

export default function MapaUbicacionWeb({ latitud, longitud, direccion }) {
  const tieneCoords = latitud != null && longitud != null && !Number.isNaN(Number(latitud)) && !Number.isNaN(Number(longitud))

  const abrirRuta = () => {
    if (!tieneCoords) return
    window.open(`https://www.google.com/maps/dir/?api=1&destination=${latitud},${longitud}&travelmode=driving`, '_blank', 'noopener,noreferrer')
  }

  const bbox = tieneCoords
    ? `${Number(longitud) - 0.008},${Number(latitud) - 0.006},${Number(longitud) + 0.008},${Number(latitud) + 0.006}`
    : null

  return (
    <div className="comite-sidebar-card comite-map-card">
      <h3><MapPin size={16} /> Ubicación de visita</h3>
      <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)', marginBottom: '10px' }}>
        {direccion || 'Sin dirección registrada'}
      </p>
      {tieneCoords ? (
        <>
          <p className="comite-muted" style={{ marginBottom: '8px' }}>
            {Number(latitud).toFixed(6)}, {Number(longitud).toFixed(6)}
          </p>
          <div className="comite-map-embed">
            <iframe
              title="Mapa ubicación cliente"
              src={`https://www.openstreetmap.org/export/embed.html?bbox=${bbox}&layer=mapnik&marker=${latitud}%2C${longitud}`}
              loading="lazy"
            />
          </div>
          <button type="button" className="btn btn-secondary" style={{ width: '100%', marginTop: '10px' }} onClick={abrirRuta}>
            <Navigation size={16} /> Abrir ruta en Google Maps
          </button>
        </>
      ) : (
        <p className="comite-muted">El cliente aún no registró coordenadas GPS.</p>
      )}
    </div>
  )
}
