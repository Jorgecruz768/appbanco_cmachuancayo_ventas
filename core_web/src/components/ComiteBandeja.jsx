import React from 'react'
import { RefreshCw, Search, FolderOpen, Hourglass, CheckCircle, XCircle, Wallet } from 'lucide-react'
import { etiquetaBotonBandeja, claseBotonBandeja } from '../utils/comiteExpediente'

export default function ComiteBandeja({
  loading,
  query,
  setQuery,
  filtroEstado,
  setFiltroEstado,
  filtradas,
  kpis,
  estadoLabels,
  onRefresh,
  onRevisar,
}) {
  return (
    <>
      <div className="comite-intro">
        <div>
          <h1>Bandeja del Comité</h1>
          <p>Seleccione un expediente enviado por un operador para revisarlo en pantalla completa.</p>
        </div>
        <button type="button" className="btn btn-secondary" onClick={onRefresh} disabled={loading}>
          <RefreshCw size={16} /> Refrescar
        </button>
      </div>

      <div className="kpi-grid kpi-grid-5">
        <div className="kpi-card info">
          <div className="kpi-data"><h3>Total en bandeja</h3><p>{kpis.total}</p></div>
          <div className="kpi-icon-wrapper"><FolderOpen size={22} /></div>
        </div>
        <div className="kpi-card warning">
          <div className="kpi-data"><h3>Pendientes</h3><p>{kpis.pendientes}</p></div>
          <div className="kpi-icon-wrapper"><Hourglass size={22} /></div>
        </div>
        <div className="kpi-card success">
          <div className="kpi-data"><h3>Aprobadas</h3><p>{kpis.aprobadas}</p></div>
          <div className="kpi-icon-wrapper"><CheckCircle size={22} /></div>
        </div>
        <div className="kpi-card primary">
          <div className="kpi-data"><h3>Rechazadas</h3><p>{kpis.rechazadas}</p></div>
          <div className="kpi-icon-wrapper"><XCircle size={22} /></div>
        </div>
        <div className="kpi-card purple">
          <div className="kpi-data"><h3>Monto aprobado</h3><p>S/ {kpis.montoAprobado.toLocaleString('es-PE', { maximumFractionDigits: 0 })}</p></div>
          <div className="kpi-icon-wrapper"><Wallet size={22} /></div>
        </div>
      </div>

      <section className="comite-panel comite-list-panel">
        <div className="comite-toolbar">
          <div className="comite-search">
            <Search size={18} />
            <input
              type="text"
              placeholder="Buscar por cliente, DNI o expediente..."
              value={query}
              onChange={(e) => setQuery(e.target.value)}
            />
          </div>
          <select value={filtroEstado} onChange={(e) => setFiltroEstado(e.target.value)} className="comite-filter">
            <option value="todos">Todos los estados</option>
            <option value="recibido_comite">Recibido Comité</option>
            <option value="en_evaluacion">En Evaluación</option>
            <option value="aprobado">Aprobados</option>
            <option value="condicionado">Condicionados</option>
            <option value="rechazado">Rechazados</option>
            <option value="desembolsado">Desembolsados</option>
          </select>
        </div>

        {loading ? (
          <div className="empty-state"><p>Cargando expedientes...</p></div>
        ) : filtradas.length === 0 ? (
          <div className="empty-state"><p>No hay solicitudes para revisar.</p></div>
        ) : (
          <div className="comite-table-wrap">
            <table className="comite-table">
              <thead>
                <tr>
                  <th>Expediente</th>
                  <th>Cliente</th>
                  <th>DNI</th>
                  <th>Monto</th>
                  <th>Plazo</th>
                  <th>Operador</th>
                      <th>Prioridad</th>
                      <th>Estado</th>
                  <th></th>
                </tr>
              </thead>
              <tbody>
                {filtradas.map((s) => {
                  const c = s.clientes || {}
                  const op = s.asesores_negocio
                  return (
                    <tr key={s.id}>
                      <td><strong>{s.numero_expediente}</strong></td>
                      <td>{c.nombres} {c.apellidos}</td>
                      <td>{c.numero_documento}</td>
                      <td>S/ {(s.monto_solicitado || 0).toLocaleString('es-PE')}</td>
                      <td>{s.plazo_meses} meses</td>
                      <td>{op ? `${op.nombres} ${op.apellidos}` : '—'}</td>
                      <td><span className={`badge badge-prioridad-${s.prioridad_etiqueta || 'normal'}`}>{(s.prioridad_etiqueta || 'normal').toUpperCase()}</span></td>
                      <td><span className={`badge badge-${s.estado}`}>{estadoLabels[s.estado] || s.estado}</span></td>
                      <td>
                        <button
                          type="button"
                          className={claseBotonBandeja(s.estado)}
                          onClick={() => onRevisar(s)}
                        >
                          {etiquetaBotonBandeja(s.estado)}
                        </button>
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </>
  )
}
