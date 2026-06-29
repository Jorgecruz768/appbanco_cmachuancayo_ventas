import React from 'react'
import { ArrowLeft, ShieldAlert, User, Briefcase, FileText, Eye, Lock } from 'lucide-react'
import { ComiteDocumentosGrid, ComiteFirmaBlock } from './ComiteDocumentos'
import MapaUbicacionWidget from './MapaUbicacionWeb'
import { puedeModificarComite } from '../utils/comiteExpediente'

function calcularEdad(fechaNac) {
  if (!fechaNac) return '—'
  const birth = new Date(fechaNac)
  const today = new Date()
  let age = today.getFullYear() - birth.getFullYear()
  const m = today.getMonth() - birth.getMonth()
  if (m < 0 || (m === 0 && today.getDate() < birth.getDate())) {
    age--
  }
  return `${age} años`
}

function buroEnListaNegra(buro) {
  if (!buro?.resultado_json) return false
  const r = buro.resultado_json
  if (typeof r === 'string') {
    try {
      const parsed = JSON.parse(r)
      return parsed?.en_lista_negra === true
    } catch {
      return false
    }
  }
  return typeof r === 'object' && r.en_lista_negra === true
}

export default function ComiteRevision({
  solicitud,
  detalle,
  loadingDetalle,
  modoRevision = 'detalle',
  estadoLabels,
  saving,
  onVolver,
  onEnEvaluacion,
  onAprobar,
  onRechazar,
  onViewImage,
}) {
  const cliente = solicitud?.clientes || {}
  const asesorNombre = solicitud?.asesores_negocio
    ? `${solicitud.asesores_negocio.nombres} ${solicitud.asesores_negocio.apellidos}`
    : 'Sin asignar'

  const soloLectura = modoRevision === 'detalle' || !puedeModificarComite(solicitud.estado)
  const esNuevoEnComite = modoRevision === 'atender' && solicitud.estado === 'recibido_comite'
  const puedeResolver = !soloLectura

  return (
    <div className="comite-revision-screen">
      <nav className="comite-breadcrumb" aria-label="Navegación">
        <button type="button" className="comite-back-btn" onClick={onVolver}>
          <ArrowLeft size={18} />
          Volver a la bandeja
        </button>
        <span className="comite-breadcrumb-sep">/</span>
        <span className="comite-breadcrumb-current">{solicitud.numero_expediente}</span>
      </nav>

      <header className="comite-revision-header">
        <div className="comite-revision-title-block">
          <h1>{cliente.nombres} {cliente.apellidos}</h1>
          <p>
            Expediente <strong>{solicitud.numero_expediente}</strong>
            {' · '}
            Enviado por <strong>{asesorNombre}</strong>
            {' · '}
            {new Date(solicitud.updated_at || solicitud.created_at).toLocaleString('es-PE')}
          </p>
        </div>
        <span className={`badge badge-${solicitud.estado} comite-status-badge`}>
          {estadoLabels[solicitud.estado] || solicitud.estado}
        </span>
      </header>

      {soloLectura && !loadingDetalle && (
        <div className="comite-readonly-banner">
          <Lock size={18} />
          <div>
            <strong>Expediente cerrado — solo consulta</strong>
            <p>Esta solicitud ya fue resuelta. Puede revisar la documentación y la decisión, pero no modificarla.</p>
          </div>
        </div>
      )}

      {modoRevision === 'continuar' && !loadingDetalle && (
        <div className="comite-readonly-banner comite-readonly-banner-info">
          <Eye size={18} />
          <div>
            <strong>Evaluación en curso</strong>
            <p>Puede retomar la revisión y registrar la decisión del comité.</p>
          </div>
        </div>
      )}

      {loadingDetalle ? (
        <div className="empty-state comite-revision-loading">
          <p>Cargando expediente completo...</p>
        </div>
      ) : (
        <div className="comite-revision-layout">
          <div className="comite-revision-main">
            {detalle?.buro && buroEnListaNegra(detalle.buro) && (
              <div className="comite-blacklist-alert">
                <ShieldAlert size={20} />
                <div>
                  <strong>LISTA NEGRA — RESTRICCIÓN SBS</strong>
                  <p>El buró reporta restricción. Revise documentación antes de aprobar.</p>
                </div>
              </div>
            )}

            <ComiteDocumentosGrid
              documentos={detalle?.documentos || []}
              onViewImage={onViewImage}
            />

            <ComiteFirmaBlock
              firmaUrl={solicitud.firma_digital_url}
              onViewImage={onViewImage}
            />

            {(solicitud.estado === 'aprobado' || solicitud.estado === 'desembolsado') && (
              <div className="comite-resolucion">
                <h3>Resolución del comité</h3>
                <p>Monto aprobado: <strong>S/ {(solicitud.monto_aprobado || solicitud.monto_solicitado).toLocaleString('es-PE')}</strong></p>
                <p>Cuota definitiva: S/ {(solicitud.cuota_definitiva || solicitud.cuota_estimada).toLocaleString('es-PE')}</p>
                {solicitud.comentario_comite && <p>{solicitud.comentario_comite}</p>}
                {solicitud.estado === 'desembolsado' && (
                  <p className="comite-muted">Crédito desembolsado el {solicitud.fecha_desembolso || '—'}.</p>
                )}
              </div>
            )}

            {solicitud.estado === 'rechazado' && (
              <div className="comite-resolucion rejected">
                <h3>Motivo de rechazo</h3>
                <p>{solicitud.motivo_rechazo || 'No especificado'}</p>
              </div>
            )}
          </div>

          <aside className="comite-revision-sidebar">
            <div className="comite-sidebar-card">
              <h3><User size={16} /> Cliente</h3>
              <dl className="comite-dl">
                <dt>DNI</dt><dd>{cliente.numero_documento || '—'}</dd>
                <dt>Edad</dt><dd>{calcularEdad(cliente.fecha_nacimiento)}</dd>
                <dt>SBS</dt><dd>{cliente.calificacion_sbs || 'Normal'}</dd>
              </dl>
            </div>

            <div className="comite-sidebar-card">
              <h3><Briefcase size={16} /> Negocio</h3>
              <dl className="comite-dl">
                <dt>Nombre</dt><dd>{solicitud.nombre_negocio}</dd>
                <dt>Rubro</dt><dd>{solicitud.tipo_negocio}</dd>
                <dt>Ingresos</dt><dd>S/ {(solicitud.ingresos_estimados || 0).toLocaleString('es-PE')}</dd>
                <dt>Gastos</dt><dd>S/ {(solicitud.gastos_mensuales || 0).toLocaleString('es-PE')}</dd>
                <dt>Prioridad</dt>
                <dd><span className={`badge badge-prioridad-${solicitud.prioridad_etiqueta || 'normal'}`}>{(solicitud.prioridad_etiqueta || 'normal').toUpperCase()}</span></dd>
              </dl>
            </div>

            <MapaUbicacionWidget
              latitud={solicitud.latitud}
              longitud={solicitud.longitud}
              direccion={solicitud.direccion_visita}
            />

            <div className="comite-sidebar-card">
              <h3><Briefcase size={16} /> Crédito</h3>
              <dl className="comite-dl">
                <dt>Monto</dt>
                <dd className="comite-highlight">S/ {(solicitud.monto_solicitado || 0).toLocaleString('es-PE', { minimumFractionDigits: 2 })}</dd>
                <dt>Plazo</dt><dd>{solicitud.plazo_meses} meses</dd>
                <dt>TEA</dt><dd>{solicitud.tea_referencial ?? '—'}%</dd>
                <dt>Cuota est.</dt><dd>S/ {(solicitud.cuota_estimada || 0).toLocaleString('es-PE', { minimumFractionDigits: 2 })}</dd>
                <dt>Destino</dt><dd>{solicitud.destino_credito || '—'}</dd>
              </dl>
            </div>

            <div className="comite-sidebar-card">
              <h3><FileText size={16} /> Buró</h3>
              {detalle?.buro ? (
                <dl className="comite-dl">
                  <dt>SBS buró</dt><dd>{detalle.buro.calificacion_sbs || '—'}</dd>
                  <dt>Deuda total</dt><dd>S/ {(detalle.buro.deuda_total_pen || 0).toLocaleString('es-PE')}</dd>
                  <dt>Mayor deuda</dt><dd>S/ {(detalle.buro.mayor_deuda || 0).toLocaleString('es-PE')}</dd>
                  <dt>Días mora</dt><dd>{detalle.buro.dias_mayor_mora || 0}</dd>
                </dl>
              ) : (
                <p className="comite-muted">Sin consulta de buró registrada.</p>
              )}
            </div>

            <div className="comite-sidebar-actions">
              {puedeResolver && (
                <>
                  {esNuevoEnComite && (
                    <button type="button" className="btn btn-secondary" style={{ width: '100%' }} onClick={onEnEvaluacion} disabled={saving}>
                      Poner en evaluación
                    </button>
                  )}
                  <button type="button" className="btn btn-primary" style={{ width: '100%' }} onClick={onAprobar} disabled={saving}>
                    Aprobar crédito
                  </button>
                  <button
                    type="button"
                    className="btn"
                    style={{ width: '100%', background: 'var(--danger-light)', color: 'var(--danger)' }}
                    onClick={onRechazar}
                    disabled={saving}
                  >
                    Rechazar
                  </button>
                </>
              )}
              <button type="button" className="btn btn-secondary" style={{ width: '100%' }} onClick={onVolver}>
                <ArrowLeft size={16} /> Volver a la bandeja
              </button>
            </div>
          </aside>
        </div>
      )}

      {puedeResolver && !loadingDetalle && (
        <div className="comite-revision-sticky-bar">
          <button type="button" className="comite-back-btn" onClick={onVolver}>
            <ArrowLeft size={16} /> Bandeja
          </button>
          <div className="comite-sticky-actions">
            {esNuevoEnComite && (
              <button type="button" className="btn btn-secondary" onClick={onEnEvaluacion} disabled={saving}>
                En evaluación
              </button>
            )}
            <button type="button" className="btn btn-primary" onClick={onAprobar} disabled={saving}>Aprobar</button>
            <button type="button" className="btn" style={{ background: 'var(--danger-light)', color: 'var(--danger)' }} onClick={onRechazar} disabled={saving}>
              Rechazar
            </button>
          </div>
        </div>
      )}
    </div>
  )
}
