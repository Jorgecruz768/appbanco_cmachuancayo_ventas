import React, { useState } from 'react'
import { Image, ZoomIn, ZoomOut, X, CheckCircle, AlertCircle, Maximize2 } from 'lucide-react'

export const DOCUMENTO_CATALOGO = [
  { id: 'dni_anverso', titulo: 'DNI Anverso', obligatorio: true },
  { id: 'dni_reverso', titulo: 'DNI Reverso', obligatorio: true },
  { id: 'foto_negocio', titulo: 'Foto del Local/Negocio', obligatorio: true },
  { id: 'foto_visita', titulo: 'Foto de la Visita de Campo', obligatorio: true },
  { id: 'ruc', titulo: 'Ficha RUC', obligatorio: false },
  { id: 'recibo_servicios', titulo: 'Recibo de Servicios', obligatorio: false },
]

export function formatTipoDocumento(tipo) {
  const found = DOCUMENTO_CATALOGO.find((d) => d.id === tipo)
  if (found) return found.titulo
  return (tipo || 'Documento').replace(/_/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase())
}

/** Resuelve URL de imagen: http, data:image o base64 crudo */
export function resolveImageSrc(url) {
  if (url == null || typeof url !== 'string') return null
  const u = url.trim()
  if (!u) return null
  if (u.startsWith('http://') || u.startsWith('https://') || u.startsWith('data:image')) {
    return u
  }
  if (u.startsWith('firma_capturada_') || u.startsWith('doc_')) {
    return null
  }
  const mime = u.startsWith('iVBORw0KGgo') ? 'image/png' : 'image/jpeg'
  return `data:${mime};base64,${u}`
}

export function buildDocumentSlots(documentos = []) {
  const byTipo = {}
  documentos.forEach((d) => {
    if (d?.tipo_documento) byTipo[d.tipo_documento] = d
  })

  const slotsFromCatalog = DOCUMENTO_CATALOGO.map((tipo) => ({
    ...tipo,
    doc: byTipo[tipo.id] || null,
    listo: !!resolveImageSrc(byTipo[tipo.id]?.storage_url),
  }))

  const extras = documentos
    .filter((d) => !DOCUMENTO_CATALOGO.some((c) => c.id === d.tipo_documento))
    .map((d) => ({
      id: d.tipo_documento || d.id,
      titulo: formatTipoDocumento(d.tipo_documento),
      obligatorio: false,
      doc: d,
      listo: !!resolveImageSrc(d.storage_url),
    }))

  return [...slotsFromCatalog, ...extras]
}

export function ImageViewerModal({ title, src, onClose }) {
  const [scale, setScale] = useState(1)

  const zoomIn = () => setScale((s) => Math.min(s + 0.25, 4))
  const zoomOut = () => setScale((s) => Math.max(s - 0.25, 0.5))
  const resetZoom = () => setScale(1)

  return (
    <div className="doc-viewer-overlay" onClick={onClose} role="presentation">
      <div className="doc-viewer-panel" onClick={(e) => e.stopPropagation()}>
        <div className="doc-viewer-toolbar">
          <div>
            <strong>{title}</strong>
            <span className="doc-viewer-hint">Use los controles para ampliar la imagen</span>
          </div>
          <div className="doc-viewer-controls">
            <button type="button" onClick={zoomOut} title="Alejar"><ZoomOut size={18} /></button>
            <button type="button" onClick={resetZoom} title="Tamaño original"><Maximize2 size={18} /></button>
            <button type="button" onClick={zoomIn} title="Acercar"><ZoomIn size={18} /></button>
            <button type="button" className="doc-viewer-close" onClick={onClose} title="Cerrar"><X size={20} /></button>
          </div>
        </div>
        <div className="doc-viewer-canvas">
          <img
            src={src}
            alt={title}
            style={{ transform: `scale(${scale})` }}
            className="doc-viewer-img"
            draggable={false}
          />
        </div>
      </div>
    </div>
  )
}

function DocumentoCard({ slot, onView }) {
  const src = slot.doc ? resolveImageSrc(slot.doc.storage_url) : null
  const [imgError, setImgError] = useState(false)

  return (
    <button
      type="button"
      className={`doc-card ${slot.listo ? 'doc-card-ready' : 'doc-card-pending'}`}
      onClick={() => src && onView(slot.titulo, src)}
      disabled={!src}
    >
      <div className="doc-card-preview">
        {src && !imgError ? (
          <img
            src={src}
            alt={slot.titulo}
            onError={() => setImgError(true)}
          />
        ) : (
          <div className="doc-card-placeholder">
            <Image size={32} strokeWidth={1.5} />
          </div>
        )}
        {src && (
          <span className="doc-card-zoom-hint">
            <ZoomIn size={14} /> Ampliar
          </span>
        )}
      </div>
      <div className="doc-card-footer">
        <span className="doc-card-title">{slot.titulo}</span>
        <span className={`doc-card-status ${slot.listo ? 'ok' : 'pending'}`}>
          {slot.listo ? (
            <><CheckCircle size={12} /> Adjuntado</>
          ) : slot.obligatorio ? (
            <><AlertCircle size={12} /> Pendiente</>
          ) : (
            'Opcional'
          )}
        </span>
        {slot.doc?.tamanio_kb ? (
          <span className="doc-card-size">{slot.doc.tamanio_kb} KB</span>
        ) : null}
      </div>
    </button>
  )
}

export function ComiteDocumentosGrid({ documentos = [], onViewImage }) {
  const slots = buildDocumentSlots(documentos)
  const subidos = slots.filter((s) => s.listo).length
  const obligatorios = slots.filter((s) => s.obligatorio).length
  const obligatoriosOk = slots.filter((s) => s.obligatorio && s.listo).length

  const handleView = (titulo, src) => {
    if (onViewImage) onViewImage(titulo, src)
  }

  return (
    <div className="comite-docs-section">
      <div className="comite-docs-header">
        <h3>Documentación del cliente</h3>
        <span className="comite-docs-count">
          {subidos} adjuntos · {obligatoriosOk}/{obligatorios} obligatorios
        </span>
      </div>
      <div className="doc-grid">
        {slots.map((slot) => (
          <DocumentoCard key={slot.id} slot={slot} onView={handleView} />
        ))}
      </div>
    </div>
  )
}

export function ComiteFirmaBlock({ firmaUrl, onViewImage }) {
  if (firmaUrl == null || typeof firmaUrl !== 'string' || !firmaUrl.trim()) {
    return (
      <div className="comite-firma-section">
        <h3>Firma digital del cliente</h3>
        <p className="comite-muted">Sin firma registrada.</p>
      </div>
    )
  }

  const src = resolveImageSrc(firmaUrl)

  if (firmaUrl.trim().startsWith('firma_capturada_')) {
    return (
      <div className="comite-firma-section">
        <h3>Firma digital del cliente</h3>
        <p className="comite-muted">Firma capturada en formato anterior. Solicite al operador que vuelva a firmar.</p>
      </div>
    )
  }

  if (!src) {
    return (
      <div className="comite-firma-section">
        <h3>Firma digital del cliente</h3>
        <p className="comite-muted">No se pudo renderizar la firma.</p>
      </div>
    )
  }

  const esFirmaPesada = firmaUrl.length > 80000

  return (
    <div className="comite-firma-section">
      <h3>Firma digital del cliente</h3>
      {esFirmaPesada ? (
        <button
          type="button"
          className="btn btn-secondary"
          onClick={() => onViewImage?.('Firma digital del cliente', src)}
        >
          <ZoomIn size={16} /> Ver firma digital
        </button>
      ) : (
        <button
          type="button"
          className="comite-firma-clickable"
          onClick={() => onViewImage?.('Firma digital del cliente', src)}
        >
          <img src={src} alt="Firma del cliente" loading="lazy" />
          <span className="doc-card-zoom-hint"><ZoomIn size={14} /> Clic para ampliar</span>
        </button>
      )}
    </div>
  )
}

export default ComiteDocumentosGrid
