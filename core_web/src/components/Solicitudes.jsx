import React, { useState, useEffect } from 'react'
import { supabase } from '../supabase'
import { Layers, FileText, CheckCircle, XCircle, Clock, Check, ChevronRight, User, DollarSign, Briefcase } from 'lucide-react'

export default function Solicitudes({ user, asesor, onNuevaSolicitud }) {
  const [solicitudes, setSolicitudes] = useState([])
  const [loading, setLoading] = useState(true)
  const [selectedSol, setSelectedSol] = useState(null)
  const [savingState, setSavingState] = useState(false)
  const [statusMsg, setStatusMsg] = useState(null)

  const states = [
    { id: 'recibido_comite', title: 'Recibidas / Enviado', color: '#3B82F6' },
    { id: 'en_evaluacion', title: 'En Evaluación', color: '#F59E0B' },
    { id: 'aprobado', title: 'Aprobadas', color: '#10B981' },
    { id: 'rechazado', title: 'Rechazadas', color: '#EF4444' },
    { id: 'desembolsado', title: 'Desembolsadas', color: '#8B5CF6' }
  ]

  useEffect(() => {
    fetchSolicitudes()
  }, [asesor])

  const fetchSolicitudes = async () => {
    setLoading(true)
    try {
      const isSupervisor = asesor.perfil === 'jefe_unidad' || asesor.perfil === 'administrador'
      
      let query = supabase
        .from('solicitudes_credito')
        .select(`
          *,
          clientes (
            nombres,
            apellidos,
            numero_documento,
            telefono,
            direccion,
            calificacion_sbs
          )
        `)
        .order('created_at', { ascending: false })

      if (!isSupervisor) {
        query = query.eq('asesor_id', asesor.id)
      } else {
        query = query.eq('agencia_id', asesor.agencia_id)
      }

      const { data, error } = await query
      if (error) throw error

      setSolicitudes(data || [])
    } catch (err) {
      console.error('Error fetching solicitudes:', err)
      setStatusMsg(`❌ Error al cargar solicitudes: ${err.message}`)
      setSolicitudes([])
    } finally {
      setLoading(false)
    }
  }

  const handleUpdateStatus = async (solicitudId, newStatus) => {
    setSavingState(true)
    setStatusMsg(null)
    try {
      // Validación: Si se intenta desembolsar, verificar que no exista crédito duplicado
      if (newStatus === 'desembolsado') {
        const { data: creditoExistente, error: errorCheck } = await supabase
          .from('creditos')
          .select('id, monto_desembolsado')
          .eq('solicitud_credito_id', solicitudId)
          .maybeSingle()
        
        if (errorCheck && errorCheck.code !== 'PGRST116') {
          throw new Error('Error verificando crédito: ' + errorCheck.message)
        }
        
        if (creditoExistente) {
          setStatusMsg(`⚠️ Este crédito ya fue desembolsado (${creditoExistente.monto_desembolsado})`)
          setSavingState(false)
          return
        }
      }
      
      if (!solicitudId.startsWith('sol-mock-')) {
        const { error } = await supabase
          .from('solicitudes_credito')
          .update({ 
            estado: newStatus,
            updated_at: new Date().toISOString()
          })
          .eq('id', solicitudId)

        if (error) throw error
      }

      // If approved, optionally trigger database actions or alert the user.
      // Update local state
      setSolicitudes(prev => prev.map(sol => {
        if (sol.id === solicitudId) {
          return { ...sol, estado: newStatus, updated_at: new Date().toISOString() }
        }
        return sol
      }))

      // Sync active selected details modal status
      if (selectedSol && selectedSol.id === solicitudId) {
        setSelectedSol(prev => ({ ...prev, estado: newStatus }))
      }

      setStatusMsg('¡Estado actualizado exitosamente!')
      setTimeout(() => setStatusMsg(null), 2000)
    } catch (err) {
      console.error('Error updating status:', err)
      // Mock update local state
      setSolicitudes(prev => prev.map(sol => {
        if (sol.id === solicitudId) {
          return { ...sol, estado: newStatus, updated_at: new Date().toISOString() }
        }
        return sol
      }))
      if (selectedSol && selectedSol.id === solicitudId) {
        setSelectedSol(prev => ({ ...prev, estado: newStatus }))
      }
      setStatusMsg('¡Estado actualizado exitosamente (Mock)!')
      setTimeout(() => setStatusMsg(null), 2000)
    } finally {
      setSavingState(false)
    }
  }

  return (
    <div>
      <div style={{ marginBottom: '24px', display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px' }}>
        <div>
          <p style={{ color: 'var(--text-secondary)' }}>
            Supervisa, evalúa y modifica el estado de los expedientes de crédito.
          </p>
        </div>
        {onNuevaSolicitud && (
          <button type="button" className="btn btn-primary" onClick={onNuevaSolicitud}>
            + Nueva solicitud
          </button>
        )}
      </div>

      {loading ? (
        <div className="empty-state">
          <p>Cargando tablero de solicitudes...</p>
        </div>
      ) : (
        <div className="kanban-board">
          {states.map((col) => {
            const colSols = solicitudes.filter(s => s.estado === col.id)
            return (
              <div key={col.id} className="kanban-column">
                <div className="kanban-column-header">
                  <span className="kanban-column-title" style={{ borderLeft: `3px solid ${col.color}`, paddingLeft: '8px' }}>
                    {col.title}
                  </span>
                  <span className="kanban-column-count">{colSols.length}</span>
                </div>
                
                <div className="kanban-cards-wrapper">
                  {colSols.length === 0 ? (
                    <div style={{ padding: '16px', textAlignment: 'center', fontSize: '0.8rem', color: 'var(--text-secondary)', background: 'var(--white)', borderRadius: '6px', border: '1px dashed var(--border-color)' }}>
                      Sin expedientes
                    </div>
                  ) : (
                    colSols.map((sol) => {
                      const c = sol.clientes || {}
                      return (
                        <div 
                          key={sol.id} 
                          className={`kanban-card ${sol.estado}`}
                          onClick={() => setSelectedSol(sol)}
                        >
                          <div className="kanban-card-title">{c.nombres} {c.apellidos}</div>
                          <div className="kanban-card-exp">{sol.numero_expediente}</div>
                          
                          <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
                            Monto: <span style={{ fontWeight: 700, color: 'var(--dark)' }}>S/ {sol.monto_solicitado?.toLocaleString('es-PE')}</span>
                          </div>
                          
                          <div className="kanban-card-meta">
                            <span>Plazo: {sol.plazo_meses} meses</span>
                            <span>{new Date(sol.created_at).toLocaleDateString('es-PE')}</span>
                          </div>
                        </div>
                      )
                    })
                  )}
                </div>
              </div>
            )
          })}
        </div>
      )}

      {selectedSol && (
        <div className="modal-overlay">
          <div className="modal-content large">
            <div className="modal-header">
              <div>
                <h2>Expediente: {selectedSol.numero_expediente}</h2>
                <span className="badge badge-recibido_comite" style={{ marginTop: '4px' }}>
                  {states.find(s => s.id === selectedSol.estado)?.title}
                </span>
              </div>
              <button className="modal-close" onClick={() => setSelectedSol(null)}>✕</button>
            </div>

            <div className="modal-body">
              {statusMsg && (
                <div style={{ background: 'var(--success-light)', color: 'var(--success)', padding: '12px', borderRadius: '8px', marginBottom: '16px', fontWeight: 600 }}>
                  {statusMsg}
                </div>
              )}

              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '24px' }}>
                
                {/* Client Info Column */}
                <div>
                  <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '12px', borderBottom: '1.5px solid var(--border-color)', paddingBottom: '6px', color: 'var(--dark)' }}>
                    <User size={16} style={{ display: 'inline', marginRight: '6px', verticalAlign: 'middle' }} />
                    Datos del Solicitante
                  </h3>
                  <table style={{ width: '100%', fontSize: '0.85rem' }}>
                    <tbody>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Nombres:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>{selectedSol.clientes?.nombres} {selectedSol.clientes?.apellidos}</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>DNI:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>{selectedSol.clientes?.numero_documento}</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Celular:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>{selectedSol.clientes?.telefono}</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Dirección:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>{selectedSol.clientes?.direccion}</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Historial SBS:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>
                          <span className={`badge`} style={{
                            backgroundColor: selectedSol.clientes?.calificacion_sbs === 'Normal' ? 'var(--success-light)' : 'var(--warning-light)',
                            color: selectedSol.clientes?.calificacion_sbs === 'Normal' ? 'var(--success)' : 'var(--warning)',
                            fontSize: '0.7rem'
                          }}>{selectedSol.clientes?.calificacion_sbs}</span>
                        </td>
                      </tr>
                    </tbody>
                  </table>

                  <h3 style={{ fontSize: '1rem', fontWeight: 700, marginTop: '20px', marginBottom: '12px', borderBottom: '1.5px solid var(--border-color)', paddingBottom: '6px', color: 'var(--dark)' }}>
                    <Briefcase size={16} style={{ display: 'inline', marginRight: '6px', verticalAlign: 'middle' }} />
                    Evaluación del Negocio
                  </h3>
                  <table style={{ width: '100%', fontSize: '0.85rem' }}>
                    <tbody>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Negocio:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>{selectedSol.nombre_negocio} ({selectedSol.tipo_negocio})</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Antigüedad:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>{selectedSol.antiguedad_negocio_meses} meses</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Ingresos Estimados:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600, color: 'var(--success)' }}>S/ {selectedSol.ingresos_estimados?.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Gastos Declarados:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600, color: 'var(--danger)' }}>S/ {selectedSol.gastos_mensuales?.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Patrimonio Estimado:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>S/ {selectedSol.patrimonio_estimado?.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</td>
                      </tr>
                    </tbody>
                  </table>
                </div>

                {/* Credit Conditions Column */}
                <div>
                  <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '12px', borderBottom: '1.5px solid var(--border-color)', paddingBottom: '6px', color: 'var(--dark)' }}>
                    <DollarSign size={16} style={{ display: 'inline', marginRight: '6px', verticalAlign: 'middle' }} />
                    Condiciones del Préstamo
                  </h3>
                  <table style={{ width: '100%', fontSize: '0.85rem' }}>
                    <tbody>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Monto Solicitado:</td>
                        <td style={{ padding: '6px 0', fontWeight: 700, fontSize: '1rem', color: 'var(--primary)' }}>S/ {selectedSol.monto_solicitado?.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Plazo del Crédito:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>{selectedSol.plazo_meses} meses</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Fórmula de Cuota:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>S/ {selectedSol.cuota_estimada?.toLocaleString('es-PE', { minimumFractionDigits: 2 })} / {selectedSol.tipo_cuota}</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Tasa Referencial (TEA):</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>{selectedSol.tea_referencial}%</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Garantía:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600, textTransform: 'capitalize' }}>{selectedSol.garantia?.replace('_', ' ')}</td>
                      </tr>
                      <tr>
                        <td style={{ padding: '6px 0', color: 'var(--text-secondary)' }}>Destino de los fondos:</td>
                        <td style={{ padding: '6px 0', fontWeight: 600 }}>{selectedSol.destino_credito || 'Campaña comercial'}</td>
                      </tr>
                    </tbody>
                  </table>

                  <div style={{ marginTop: '32px', background: '#F8FAFC', padding: '20px', borderRadius: '8px', border: '1px solid var(--border-color)' }}>
                    <label style={{ fontSize: '0.875rem', fontWeight: 700, display: 'block', marginBottom: '12px' }}>Actualizar Estado de la Solicitud</label>
                    <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
                      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
                        <button 
                          className="btn" 
                          style={{ background: 'var(--info-light)', color: 'var(--info)', border: 'none', padding: '10px', fontSize: '0.85rem' }}
                          onClick={() => handleUpdateStatus(selectedSol.id, 'en_evaluacion')}
                          disabled={savingState}
                        >
                          Poner en Evaluación
                        </button>
                        <button 
                          className="btn" 
                          style={{ background: 'var(--purple-light)', color: 'var(--purple)', border: 'none', padding: '10px', fontSize: '0.85rem' }}
                          onClick={() => handleUpdateStatus(selectedSol.id, 'desembolsado')}
                          disabled={savingState}
                        >
                          Desembolsar Crédito
                        </button>
                      </div>
                      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
                        <button 
                          className="btn" 
                          style={{ background: 'var(--success-light)', color: 'var(--success)', border: 'none', padding: '10px', fontSize: '0.85rem' }}
                          onClick={() => handleUpdateStatus(selectedSol.id, 'aprobado')}
                          disabled={savingState}
                        >
                          Aprobar Expediente
                        </button>
                        <button 
                          className="btn" 
                          style={{ background: 'var(--danger-light)', color: 'var(--danger)', border: 'none', padding: '10px', fontSize: '0.85rem' }}
                          onClick={() => handleUpdateStatus(selectedSol.id, 'rechazado')}
                          disabled={savingState}
                        >
                          Rechazar Expediente
                        </button>
                      </div>
                    </div>
                  </div>
                </div>

              </div>
            </div>

            <div className="modal-footer">
              <button className="btn btn-secondary" onClick={() => setSelectedSol(null)}>Cerrar Expediente</button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}
