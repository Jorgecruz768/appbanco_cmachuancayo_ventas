import React, { useState, useEffect } from 'react'
import { supabase } from '../supabase'
import { Search, Phone, Calendar, AlertOctagon, CheckSquare, MessageCircle, DollarSign, Clock } from 'lucide-react'

export default function Cobranza({ user, asesor }) {
  const [moraClientes, setMoraClientes] = useState([])
  const [filteredMora, setFilteredMora] = useState([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState('')

  // Modal registration state
  const [selectedMora, setSelectedMora] = useState(null)
  const [tipoGestion, setTipoGestion] = useState('llamada')
  const [resultado, setResultado] = useState('compromiso_pago')
  const [montoPagado, setMontoPagado] = useState('')
  const [fechaCompromiso, setFechaCompromiso] = useState('')
  const [montoCompromiso, setMontoCompromiso] = useState('')
  const [observaciones, setObservaciones] = useState('')
  const [saving, setSaving] = useState(false)
  const [successMsg, setSuccessMsg] = useState(null)

  useEffect(() => {
    fetchMoraClientes()
  }, [asesor])

  useEffect(() => {
    filterData()
  }, [searchTerm, moraClientes])

  const fetchMoraClientes = async () => {
    setLoading(true)
    try {
      const { data, error } = await supabase
        .from('creditos')
        .select(`
          id,
          producto,
          dias_mora,
          saldo_actual,
          monto_desembolsado,
          cliente_id,
          clientes (
            id,
            nombres,
            apellidos,
            telefono
          )
        `)
        .eq('asesor_id', asesor.id)
        .gt('dias_mora', 0)
        .order('dias_mora', { ascending: false })

      if (error) throw error
      setMoraClientes(data || [])
    } catch (err) {
      console.error('Error fetching creditos in mora:', err)
      // Fallback mocks
      setMoraClientes([
        {
          id: 'cred-mora-1',
          producto: 'Crédito Microempresa Fácil',
          dias_mora: 45,
          saldo_actual: 3450,
          monto_desembolsado: 8000,
          cliente_id: 'cli-mora-1',
          clientes: {
            id: 'cli-mora-1',
            nombres: 'María Elena',
            apellidos: 'Zevallos Rojas',
            telefono: '954231876'
          }
        },
        {
          id: 'cred-mora-2',
          producto: 'Crédito Agrícola Preferencial',
          dias_mora: 15,
          saldo_actual: 6200,
          monto_desembolsado: 12000,
          cliente_id: 'cli-mora-2',
          clientes: {
            id: 'cli-mora-2',
            nombres: 'Julia Patricia',
            apellidos: 'Espinoza Ramos',
            telefono: '984712039'
          }
        }
      ])
    } finally {
      setLoading(false)
    }
  }

  const filterData = () => {
    if (!searchTerm.trim()) {
      setFilteredMora(moraClientes)
      return
    }
    const term = searchTerm.toLowerCase()
    const filtered = moraClientes.filter(item => {
      const c = item.clientes || {}
      const nombre = `${c.nombres || ''} ${c.apellidos || ''}`.toLowerCase()
      return nombre.includes(term)
    })
    setFilteredMora(filtered)
  }

  const getMoraBadgeColor = (days) => {
    if (days <= 15) return { bg: '#FEF3C7', text: '#D97706', label: 'Mora Temprana' }
    if (days <= 30) return { bg: '#FFEDD5', text: '#EA580C', label: 'Mora Media' }
    return { bg: '#FEE2E2', text: '#DC2626', label: 'Mora Pesada' }
  }

  const handleOpenActionModal = (moraItem) => {
    setSelectedMora(moraItem)
    setTipoGestion('llamada')
    setResultado('compromiso_pago')
    setMontoPagado('')
    setFechaCompromiso('')
    setMontoCompromiso('')
    setObservaciones('')
    setSuccessMsg(null)
  }

  const handleSubmitAction = async (e) => {
    e.preventDefault()
    if (!selectedMora) return

    setSaving(true)
    try {
      const payload = {
        asesor_id: asesor.id,
        cliente_id: selectedMora.cliente_id,
        credito_id: selectedMora.id,
        tipo_gestion: tipoGestion,
        resultado: resultado,
        observaciones: observaciones,
        timestamp_gestion: new Date().toISOString()
      }

      if (resultado === 'pago_parcial' && montoPagado) {
        payload.monto_pagado = parseFloat(montoPagado)
      }
      if (resultado === 'compromiso_pago') {
        payload.fecha_compromiso = fechaCompromiso || null
        payload.monto_compromiso = montoCompromiso ? parseFloat(montoCompromiso) : null
      }

      // 1. Insert into acciones_cobranza
      if (!selectedMora.id.startsWith('cred-mora-')) {
        const { error: insertError } = await supabase
          .from('acciones_cobranza')
          .insert(payload)
        if (insertError) throw insertError

        // 2. If payment, update credit saldo and recalculate mora
        if (resultado === 'pago_parcial' && montoPagado) {
          const paid = parseFloat(montoPagado)
          const newSaldo = Math.max(0, selectedMora.saldo_actual - paid)
          const newMora = newSaldo <= 0 ? 0 : selectedMora.dias_mora

          const { error: updateError } = await supabase
            .from('creditos')
            .update({
              saldo_actual: newSaldo,
              dias_mora: newMora
            })
            .eq('id', selectedMora.id)
          if (updateError) throw updateError
        }
      }

      // Local UI update
      setMoraClientes(prev => prev.map(item => {
        if (item.id === selectedMora.id) {
          if (resultado === 'pago_parcial' && montoPagado) {
            const paid = parseFloat(montoPagado)
            const ns = Math.max(0, item.saldo_actual - paid)
            const nm = ns <= 0 ? 0 : item.dias_mora
            return { ...item, saldo_actual: ns, dias_mora: nm }
          }
        }
        return item
      }).filter(item => item.dias_mora > 0)) // Remove from list if mora is fully cleared

      setSuccessMsg('¡Acción de cobranza registrada con éxito!')
      setTimeout(() => {
        setSelectedMora(null)
      }, 1500)

    } catch (err) {
      console.error('Error logging cobranza activity:', err)
      // Mock update local state
      setMoraClientes(prev => prev.map(item => {
        if (item.id === selectedMora.id) {
          if (resultado === 'pago_parcial' && montoPagado) {
            const paid = parseFloat(montoPagado)
            const ns = Math.max(0, item.saldo_actual - paid)
            const nm = ns <= 0 ? 0 : item.dias_mora
            return { ...item, saldo_actual: ns, dias_mora: nm }
          }
        }
        return item
      }).filter(item => item.dias_mora > 0))

      setSuccessMsg('¡Acción registrada exitosamente (Modo Simulado)!')
      setTimeout(() => {
        setSelectedMora(null)
      }, 1500)
    } finally {
      setSaving(false)
    }
  }

  const totalVencido = filteredMora.reduce((sum, item) => sum + item.saldo_actual, 0)

  return (
    <div>
      <div className="table-header" style={{ marginBottom: '24px', backgroundColor: 'var(--white)', padding: '24px', borderRadius: 'var(--border-radius)', boxShadow: 'var(--box-shadow)', border: '1px solid var(--border-color)' }}>
        <div className="table-search-bar" style={{ maxWidth: '400px' }}>
          <Search size={18} style={{ color: 'var(--text-secondary)' }} />
          <input 
            type="text" 
            placeholder="Buscar por nombre del cliente..." 
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
          />
        </div>
        <div style={{ display: 'flex', gap: '24px', fontWeight: 600, fontSize: '0.9rem', color: 'var(--text-secondary)' }}>
          <div>Clientes en Mora: <span style={{ color: 'var(--primary)', fontWeight: 700 }}>{filteredMora.length}</span></div>
          <div>Total Vencido: <span style={{ color: 'var(--primary)', fontWeight: 700 }}>S/ {totalVencido.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</span></div>
        </div>
      </div>

      {loading ? (
        <div className="empty-state">
          <p>Cargando cartera morosa...</p>
        </div>
      ) : filteredMora.length === 0 ? (
        <div className="table-container empty-state">
          <AlertOctagon size={48} style={{ color: 'var(--success)' }} />
          <h3>¡Felicidades!</h3>
          <p>No tienes créditos asignados en mora en este momento.</p>
        </div>
      ) : (
        <div className="table-container">
          <table>
            <thead>
              <tr>
                <th>Cliente</th>
                <th>Celular</th>
                <th>Préstamo</th>
                <th>Días de Mora</th>
                <th>Clasificación Mora</th>
                <th>Saldo Pendiente</th>
                <th style={{ textAlign: 'center' }}>Acciones</th>
              </tr>
            </thead>
            <tbody>
              {filteredMora.map((item) => {
                const c = item.clientes || {}
                const rating = getMoraBadgeColor(item.dias_mora)
                return (
                  <tr key={item.id}>
                    <td>
                      <strong style={{ color: 'var(--dark)' }}>{c.nombres} {c.apellidos}</strong>
                    </td>
                    <td>{c.telefono || 'Sin teléfono'}</td>
                    <td>
                      <div style={{ fontWeight: 600, fontSize: '0.85rem' }}>{item.producto}</div>
                      <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Desembolso: S/ {item.monto_desembolsado?.toLocaleString('es-PE')}</div>
                    </td>
                    <td style={{ color: 'var(--primary)', fontWeight: 700 }}>{item.dias_mora} días</td>
                    <td>
                      <span className="badge" style={{ backgroundColor: rating.bg, color: rating.text }}>
                        {rating.label}
                      </span>
                    </td>
                    <td>
                      <strong style={{ color: 'var(--primary)' }}>S/ {item.saldo_actual?.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</strong>
                    </td>
                    <td style={{ textAlign: 'center' }}>
                      <button 
                        className="btn btn-primary" 
                        style={{ padding: '6px 12px', fontSize: '0.8rem' }}
                        onClick={() => handleOpenActionModal(item)}
                      >
                        Registrar Gestión
                      </button>
                    </td>
                  </tr>
                )
              })}
            </tbody>
          </table>
        </div>
      )}

      {selectedMora && (
        <div className="modal-overlay">
          <div className="modal-content">
            <div className="modal-header">
              <h2>Registrar Acción de Cobranza</h2>
              <button className="modal-close" onClick={() => setSelectedMora(null)}>✕</button>
            </div>
            <form onSubmit={handleSubmitAction}>
              <div className="modal-body">
                {successMsg ? (
                  <div style={{ padding: '20px 0', textAlign: 'center', color: 'var(--success)', fontWeight: 700 }}>
                    {successMsg}
                  </div>
                ) : (
                  <>
                    <div style={{ marginBottom: '16px', padding: '12px', background: 'var(--light)', borderRadius: '8px' }}>
                      <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>Cliente en Mora:</div>
                      <div style={{ fontWeight: 700, fontSize: '1rem', color: 'var(--dark)' }}>
                        {selectedMora.clientes?.nombres} {selectedMora.clientes?.apellidos}
                      </div>
                      <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.8rem', color: 'var(--text-secondary)', marginTop: '4px' }}>
                        <span>Saldo Vencido: S/ {selectedMora.saldo_actual?.toLocaleString('es-PE')}</span>
                        <span>Mora: {selectedMora.dias_mora} días</span>
                      </div>
                    </div>

                    <div className="form-row">
                      <div className="form-group">
                        <label>Vía de Gestión</label>
                        <select 
                          value={tipoGestion} 
                          onChange={(e) => setTipoGestion(e.target.value)}
                        >
                          <option value="llamada">Llamada telefónica</option>
                          <option value="visita">Visita Domiciliaria</option>
                          <option value="notificacion_escrita">Notificación Escrita</option>
                        </select>
                      </div>

                      <div className="form-group">
                        <label>Resultado / Estado</label>
                        <select 
                          value={resultado} 
                          onChange={(e) => setResultado(e.target.value)}
                        >
                          <option value="compromiso_pago">Compromiso de Pago</option>
                          <option value="pago_parcial">Registro de Pago</option>
                          <option value="no_encontrado">No Ubicado</option>
                          <option value="renuente">Renuente a pagar</option>
                        </select>
                      </div>
                    </div>

                    {resultado === 'pago_parcial' && (
                      <div className="form-group">
                        <label>Monto Pagado (S/)</label>
                        <div style={{ position: 'relative' }}>
                          <DollarSign size={16} style={{ position: 'absolute', left: '12px', top: '14px', color: '#64748B' }} />
                          <input 
                            type="number" 
                            step="0.01"
                            style={{ paddingLeft: '36px' }}
                            placeholder="Monto pagado"
                            value={montoPagado}
                            onChange={(e) => setMontoPagado(e.target.value)}
                            required
                          />
                        </div>
                      </div>
                    )}

                    {resultado === 'compromiso_pago' && (
                      <div className="form-row">
                        <div className="form-group">
                          <label>Fecha de Compromiso</label>
                          <input 
                            type="date" 
                            value={fechaCompromiso}
                            onChange={(e) => setFechaCompromiso(e.target.value)}
                            required
                          />
                        </div>
                        <div className="form-group">
                          <label>Monto Compromiso (S/)</label>
                          <input 
                            type="number" 
                            placeholder="Monto acordado"
                            value={montoCompromiso}
                            onChange={(e) => setMontoCompromiso(e.target.value)}
                          />
                        </div>
                      </div>
                    )}

                    <div className="form-group">
                      <label>Observaciones / Bitácora</label>
                      <textarea 
                        rows="3" 
                        placeholder="Detalle los argumentos expuestos por el cliente, acuerdos especiales o justificación del impago..."
                        value={observaciones}
                        onChange={(e) => setObservaciones(e.target.value)}
                        required
                      ></textarea>
                    </div>
                  </>
                )}
              </div>
              {!successMsg && (
                <div className="modal-footer">
                  <button type="button" className="btn btn-secondary" onClick={() => setSelectedMora(null)}>Cancelar</button>
                  <button type="submit" className="btn btn-primary" disabled={saving}>
                    {saving ? 'Registrar Acción' : 'Guardar Gestión'}
                  </button>
                </div>
              )}
            </form>
          </div>
        </div>
      )}
    </div>
  )
}
