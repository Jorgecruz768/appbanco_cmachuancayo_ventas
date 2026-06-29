import React, { useState, useEffect } from 'react'
import { supabase } from '../supabase'
import { Search, User, CreditCard, Clock, MapPin, Phone, Building, DollarSign, Activity, FileText, CheckCircle2 } from 'lucide-react'

export default function Clientes({ user, asesor }) {
  const [clientes, setClientes] = useState([])
  const [filteredClientes, setFilteredClientes] = useState([])
  const [searchTerm, setSearchTerm] = useState('')
  const [loading, setLoading] = useState(true)
  
  // Selected client for 360 view
  const [selectedClient, setSelectedClient] = useState(null)
  const [clientDetails, setClientDetails] = useState({
    credits: [],
    actions: [],
    buro: []
  })
  const [activeTab, setActiveTab] = useState('resumen')
  const [detailLoading, setDetailLoading] = useState(false)

  useEffect(() => {
    fetchAllClientes()
  }, [])

  useEffect(() => {
    filterClientes()
  }, [searchTerm, clientes])

  const fetchAllClientes = async () => {
    setLoading(true)
    try {
      const { data, error } = await supabase
        .from('clientes')
        .select('*')
        .order('apellidos', { ascending: true })

      if (error) throw error
      setClientes(data || [])
    } catch (err) {
      console.error('Error fetching clients:', err)
      // Fallback mocks
      setClientes([
        {
          id: 'cli-1',
          nombres: 'José Carlos',
          apellidos: 'Huamán Quispe',
          numero_documento: '45678912',
          tipo_documento: 'DNI',
          telefono: '964857211',
          direccion: 'Jr. Ancash 1245, Huancayo',
          tipo_negocio: 'Comercio',
          nombre_negocio: 'Bodega Don José',
          antiguedad_negocio_meses: 24,
          ingresos_estimados: 3500,
          calificacion_sbs: 'Normal',
          email: 'jose.huaman@gmail.com'
        },
        {
          id: 'cli-2',
          nombres: 'María Elena',
          apellidos: 'Zevallos Rojas',
          numero_documento: '70451299',
          tipo_documento: 'DNI',
          telefono: '954231876',
          direccion: 'Av. Giráldez 680, El Tambo',
          tipo_negocio: 'Servicios',
          nombre_negocio: 'Estética Mary',
          antiguedad_negocio_meses: 18,
          ingresos_estimados: 4800,
          calificacion_sbs: 'CPP',
          email: 'maria.zevallos@gmail.com'
        },
        {
          id: 'cli-3',
          nombres: 'Carlos Alberto',
          apellidos: 'Reyes Torres',
          numero_documento: '09876543',
          tipo_documento: 'DNI',
          telefono: '961029384',
          direccion: 'Psje. Los Rosales 115, Chilca',
          tipo_negocio: 'Producción',
          nombre_negocio: 'Panadería Reyes',
          antiguedad_negocio_meses: 36,
          ingresos_estimados: 2900,
          calificacion_sbs: 'Normal',
          email: 'carlos.reyes@gmail.com'
        },
        {
          id: 'cli-4',
          nombres: 'Julia Patricia',
          apellidos: 'Espinoza Ramos',
          numero_documento: '40382918',
          tipo_documento: 'DNI',
          telefono: '984712039',
          direccion: 'Calle Real 950, Huancayo',
          tipo_negocio: 'Comercio',
          nombre_negocio: 'Boutique Julia',
          antiguedad_negocio_meses: 12,
          ingresos_estimados: 5200,
          calificacion_sbs: 'Deficiente',
          email: 'julia.espinoza@outlook.com'
        }
      ])
    } finally {
      setLoading(false)
    }
  }

  const filterClientes = () => {
    if (!searchTerm.trim()) {
      setFilteredClientes(clientes)
      return
    }
    const term = searchTerm.toLowerCase()
    const filtered = clientes.filter(c => {
      const fullname = `${c.nombres || ''} ${c.apellidos || ''}`.toLowerCase()
      const dni = (c.numero_documento || '').toLowerCase()
      return fullname.includes(term) || dni.includes(term)
    })
    setFilteredClientes(filtered)
  }

  const handleSelectClient = async (client) => {
    setSelectedClient(client)
    setDetailLoading(true)
    setActiveTab('resumen')
    
    try {
      // 1. Fetch creditos
      const { data: credits, error: credError } = await supabase
        .from('creditos')
        .select('*')
        .eq('cliente_id', client.id)
        .order('created_at', { ascending: false })

      // 2. Fetch acciones_cobranza / visitas history
      const { data: actions, error: actError } = await supabase
        .from('acciones_cobranza')
        .select('*')
        .eq('cliente_id', client.id)
        .order('timestamp_gestion', { ascending: false })

      // 3. Fetch consultas_buro
      const { data: buro, error: burError } = await supabase
        .from('consultas_buro')
        .select('*')
        .eq('cliente_id', client.id)
        .order('created_at', { ascending: false })

      setClientDetails({
        credits: credits || [],
        actions: actions || [],
        buro: buro || []
      })
    } catch (err) {
      console.error('Error fetching client 360 details:', err)
      // Mocks for local testing when database doesn't have details
      setClientDetails({
        credits: [
          {
            id: 'cred-mock-1',
            producto: 'Crédito Microempresa Fácil',
            monto_desembolsado: 8000,
            saldo_actual: 3450,
            plazo_meses: 12,
            tea: 38.5,
            estado: 'vigente',
            cuotas_pagadas: 7,
            cuotas_total: 12,
            dias_mora: client.calificacion_sbs === 'Normal' ? 0 : 15,
            fecha_desembolso: '2025-10-15'
          }
        ],
        actions: [
          {
            id: 'act-mock-1',
            tipo_gestion: 'Visita de Cobranza',
            resultado: 'compromiso_pago',
            observaciones: 'El cliente se compromete a amortizar S/ 300 el día de mañana.',
            timestamp_gestion: '2026-06-20T10:30:00Z'
          },
          {
            id: 'act-mock-2',
            tipo_gestion: 'Llamada telefónica',
            resultado: 'contacto_efectivo',
            observaciones: 'Llamada exitosa. El cliente indica que se retrasó por problemas médicos.',
            timestamp_gestion: '2026-06-18T16:15:00Z'
          }
        ],
        buro: [
          {
            id: 'bur-mock-1',
            dni_consultado: client.numero_documento,
            calificacion_sbs: client.calificacion_sbs,
            entidades_con_deuda: 2,
            deuda_total_pen: 12000,
            mayor_deuda: 8000,
            dias_mayor_mora: client.calificacion_sbs === 'Normal' ? 0 : 15,
            created_at: '2026-05-10T11:00:00Z'
          }
        ]
      })
    } finally {
      setDetailLoading(false)
    }
  }

  const getSbsColor = (rating) => {
    switch (rating) {
      case 'Normal': return 'var(--success)';
      case 'CPP': return 'var(--warning)';
      case 'Deficiente': return '#f97316';
      case 'Dudoso': return 'var(--danger)';
      case 'Perdida': return '#475569';
      default: return 'var(--success)';
    }
  }

  return (
    <div>
      <div className="table-header" style={{ marginBottom: '24px', backgroundColor: 'var(--white)', padding: '24px', borderRadius: 'var(--border-radius)', boxShadow: 'var(--box-shadow)', border: '1px solid var(--border-color)' }}>
        <div className="table-search-bar" style={{ maxWidth: '400px' }}>
          <Search size={18} style={{ color: 'var(--text-secondary)' }} />
          <input 
            type="text" 
            placeholder="Buscar por DNI, nombres o apellidos..." 
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
          />
        </div>
        <div style={{ fontWeight: 600, fontSize: '0.9rem', color: 'var(--text-secondary)' }}>
          Clientes registrados: <span style={{ color: 'var(--primary)', fontWeight: 700 }}>{filteredClientes.length}</span>
        </div>
      </div>

      {loading ? (
        <div className="empty-state">
          <p>Cargando lista de clientes...</p>
        </div>
      ) : filteredClientes.length === 0 ? (
        <div className="table-container empty-state">
          <Search size={48} />
          <h3>No se encontraron clientes</h3>
          <p>Intenta con otros criterios de búsqueda.</p>
        </div>
      ) : (
        <div className="table-container">
          <table>
            <thead>
              <tr>
                <th>Nombres y Apellidos</th>
                <th>DNI</th>
                <th>Contacto</th>
                <th>Negocio</th>
                <th>Clasificación SBS</th>
                <th>Ingresos Estimados</th>
                <th style={{ textAlign: 'center' }}>Acciones</th>
              </tr>
            </thead>
            <tbody>
              {filteredClientes.map((c) => (
                <tr key={c.id}>
                  <td>
                    <div style={{ fontWeight: 700, color: 'var(--dark)' }}>{c.nombres} {c.apellidos}</div>
                    <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>{c.email || 'Sin correo electrónico'}</div>
                  </td>
                  <td>{c.numero_documento}</td>
                  <td>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '4px', fontSize: '0.85rem' }}>
                      <Phone size={13} style={{ color: 'var(--text-secondary)' }} />
                      <span>{c.telefono || 'Sin celular'}</span>
                    </div>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '4px', fontSize: '0.75rem', color: 'var(--text-secondary)', marginTop: '2px' }}>
                      <MapPin size={12} />
                      <span style={{ maxWidth: '160px', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{c.direccion}</span>
                    </div>
                  </td>
                  <td>
                    <div style={{ fontWeight: 600, fontSize: '0.85rem' }}>{c.nombre_negocio}</div>
                    <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>{c.tipo_negocio}</div>
                  </td>
                  <td>
                    <span className="badge" style={{ backgroundColor: getSbsColor(c.calificacion_sbs) + '18', color: getSbsColor(c.calificacion_sbs) }}>
                      {c.calificacion_sbs}
                    </span>
                  </td>
                  <td>
                    <span style={{ fontWeight: 600 }}>S/ {(c.ingresos_estimados || 0).toLocaleString('es-PE', { minimumFractionDigits: 2 })}</span>
                  </td>
                  <td style={{ textAlign: 'center' }}>
                    <button 
                      className="btn btn-secondary" 
                      style={{ padding: '6px 12px', fontSize: '0.8rem' }}
                      onClick={() => handleSelectClient(c)}
                    >
                      Ver Ficha 360°
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {selectedClient && (
        <div className="modal-overlay">
          <div className="modal-content large">
            <div className="modal-header">
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                <div style={{ background: 'var(--primary-light)', color: 'var(--primary)', padding: '10px', borderRadius: '50%' }}>
                  <User size={24} />
                </div>
                <div>
                  <h2 style={{ margin: 0 }}>Ficha 360° del Cliente</h2>
                  <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>Ficha integrada de microfinanzas</span>
                </div>
              </div>
              <button className="modal-close" onClick={() => setSelectedClient(null)}>✕</button>
            </div>

            <div className="modal-body" style={{ padding: '0' }}>
              <div className="ficha-grid" style={{ gridTemplateColumns: '280px 1fr' }}>
                
                {/* Sidebar Info */}
                <div className="ficha-sidebar" style={{ borderRadius: '0', borderLeft: 'none', borderTop: 'none', borderBottom: 'none', height: '100%' }}>
                  <div className="ficha-avatar">
                    {selectedClient.nombres.charAt(0)}{selectedClient.apellidos.charAt(0)}
                  </div>
                  <div className="ficha-fullname">{selectedClient.nombres} {selectedClient.apellidos}</div>
                  <div className="ficha-document">{selectedClient.tipo_documento}: {selectedClient.numero_documento}</div>
                  
                  <div className="ficha-details-list">
                    <div className="ficha-detail-item">
                      <span className="ficha-detail-label">SBS Score</span>
                      <span className="badge" style={{ alignSelf: 'flex-start', marginTop: '4px', backgroundColor: getSbsColor(selectedClient.calificacion_sbs) + '20', color: getSbsColor(selectedClient.calificacion_sbs) }}>
                        {selectedClient.calificacion_sbs}
                      </span>
                    </div>

                    <div className="ficha-detail-item">
                      <span className="ficha-detail-label">Teléfono</span>
                      <span className="ficha-detail-value">{selectedClient.telefono}</span>
                    </div>

                    <div className="ficha-detail-item">
                      <span className="ficha-detail-label">Dirección</span>
                      <span className="ficha-detail-value" style={{ fontSize: '0.8rem' }}>{selectedClient.direccion}</span>
                    </div>

                    <div className="ficha-detail-item">
                      <span className="ficha-detail-label">Nombre del Negocio</span>
                      <span className="ficha-detail-value">{selectedClient.nombre_negocio || 'No registrado'}</span>
                    </div>

                    <div className="ficha-detail-item">
                      <span className="ficha-detail-label">Tipo de Negocio</span>
                      <span className="ficha-detail-value">{selectedClient.tipo_negocio}</span>
                    </div>

                    <div className="ficha-detail-item">
                      <span className="ficha-detail-label">Antigüedad</span>
                      <span className="ficha-detail-value">{selectedClient.antiguedad_negocio_meses} meses</span>
                    </div>

                    <div className="ficha-detail-item">
                      <span className="ficha-detail-label">Ingresos declarados</span>
                      <span className="ficha-detail-value" style={{ color: 'var(--success)' }}>
                        S/ {selectedClient.ingresos_estimados?.toLocaleString('es-PE', { minimumFractionDigits: 2 })}
                      </span>
                    </div>
                  </div>
                </div>

                {/* Tabs Details */}
                <div style={{ padding: '24px' }}>
                  <div className="tab-nav">
                    <button 
                      className={`tab-nav-btn ${activeTab === 'resumen' ? 'active' : ''}`}
                      onClick={() => setActiveTab('resumen')}
                    >
                      Resumen Financiero
                    </button>
                    <button 
                      className={`tab-nav-btn ${activeTab === 'creditos' ? 'active' : ''}`}
                      onClick={() => setActiveTab('creditos')}
                    >
                      Créditos Activos
                    </button>
                    <button 
                      className={`tab-nav-btn ${activeTab === 'historial' ? 'active' : ''}`}
                      onClick={() => setActiveTab('historial')}
                    >
                      Gestión de Campo
                    </button>
                  </div>

                  <div style={{ marginTop: '20px' }}>
                    {detailLoading ? (
                      <div>Cargando detalles...</div>
                    ) : (
                      <>
                        {activeTab === 'resumen' && (
                          <div className="tab-pane">
                            <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '16px', color: 'var(--dark)' }}>Historial Consolidado SBS</h3>
                            
                            {clientDetails.buro.length === 0 ? (
                              <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem' }}>No hay consultas previas al buró de este cliente.</p>
                            ) : (
                              clientDetails.buro.map((b, idx) => (
                                <div key={idx} style={{ background: 'var(--light)', padding: '16px', borderRadius: '8px', marginBottom: '12px', border: '1px solid var(--border-color)' }}>
                                  <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '12px' }}>
                                    <span style={{ fontSize: '0.8rem', fontWeight: 600, color: 'var(--text-secondary)' }}>
                                      Consulta del {new Date(b.created_at || b.timestamp_gestion || Date.now()).toLocaleDateString('es-PE')}
                                    </span>
                                    <span className="badge" style={{ backgroundColor: getSbsColor(b.calificacion_sbs) + '20', color: getSbsColor(b.calificacion_sbs) }}>
                                      Calificación: {b.calificacion_sbs}
                                    </span>
                                  </div>
                                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px', fontSize: '0.9rem' }}>
                                    <div>
                                      <span style={{ display: 'block', color: 'var(--text-secondary)', fontSize: '0.75rem' }}>Entidades financieras</span>
                                      <strong style={{ color: 'var(--dark)' }}>{b.entidades_con_deuda} entidad(es)</strong>
                                    </div>
                                    <div>
                                      <span style={{ display: 'block', color: 'var(--text-secondary)', fontSize: '0.75rem' }}>Mora máxima</span>
                                      <strong style={{ color: b.dias_mayor_mora > 0 ? 'var(--danger)' : 'var(--success)' }}>{b.dias_mayor_mora} día(s)</strong>
                                    </div>
                                    <div>
                                      <span style={{ display: 'block', color: 'var(--text-secondary)', fontSize: '0.75rem' }}>Deuda Total Reportada</span>
                                      <strong style={{ color: 'var(--dark)' }}>S/ {b.deuda_total_pen?.toLocaleString('es-PE')}</strong>
                                    </div>
                                    <div>
                                      <span style={{ display: 'block', color: 'var(--text-secondary)', fontSize: '0.75rem' }}>Deuda Mayoritaria</span>
                                      <strong style={{ color: 'var(--dark)' }}>S/ {b.mayor_deuda?.toLocaleString('es-PE')}</strong>
                                    </div>
                                  </div>
                                </div>
                              ))
                            )}

                            <div style={{ marginTop: '24px', background: 'var(--primary-light)', padding: '16px', borderRadius: '8px', border: '1px solid rgba(226, 19, 43, 0.2)', display: 'flex', gap: '12px', alignItems: 'center' }}>
                              <CheckCircle2 size={24} style={{ color: 'var(--primary)' }} />
                              <div style={{ fontSize: '0.85rem', color: 'var(--dark)' }}>
                                <strong>Recomendación del Asesor:</strong> El cliente tiene un score SBS {selectedClient.calificacion_sbs === 'Normal' ? 'estable para colocación directa' : 'con advertencias, requiere aval o simulación de capacidad de pago estricta'}.
                              </div>
                            </div>
                          </div>
                        )}

                        {activeTab === 'creditos' && (
                          <div className="tab-pane">
                            <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '16px', color: 'var(--dark)' }}>Créditos y Cuentas Vigentes</h3>
                            
                            {clientDetails.credits.length === 0 ? (
                              <div className="empty-state" style={{ padding: '24px' }}>
                                <CreditCard size={32} style={{ opacity: 0.5 }} />
                                <h4>No hay créditos registrados</h4>
                                <p>Este cliente no tiene operaciones de préstamo activas.</p>
                              </div>
                            ) : (
                              clientDetails.credits.map((c) => {
                                const progress = c.cuotas_total > 0 ? (c.cuotas_pagadas / c.cuotas_total) * 100 : 0
                                return (
                                  <div key={c.id} style={{ border: '1.5px solid var(--border-color)', borderRadius: '8px', padding: '16px', marginBottom: '16px' }}>
                                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '8px' }}>
                                      <h4 style={{ fontWeight: 700, color: 'var(--dark)', fontSize: '0.95rem' }}>{c.producto}</h4>
                                      <span className={`badge badge-${c.estado}`}>{c.estado}</span>
                                    </div>
                                    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: '12px', fontSize: '0.85rem', marginBottom: '16px' }}>
                                      <div>
                                        <span style={{ display: 'block', color: 'var(--text-secondary)' }}>Monto Desembolsado:</span>
                                        <strong>S/ {c.monto_desembolsado?.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</strong>
                                      </div>
                                      <div>
                                        <span style={{ display: 'block', color: 'var(--text-secondary)' }}>Saldo de Capital Actual:</span>
                                        <strong>S/ {c.saldo_actual?.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</strong>
                                      </div>
                                      <div>
                                        <span style={{ display: 'block', color: 'var(--text-secondary)' }}>Mora en Caja:</span>
                                        <strong style={{ color: c.dias_mora > 0 ? 'var(--danger)' : 'var(--success)' }}>{c.dias_mora} día(s)</strong>
                                      </div>
                                    </div>
                                    <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', marginBottom: '4px', display: 'flex', justifyContent: 'space-between' }}>
                                      <span>Cuotas: {c.cuotas_pagadas} de {c.cuotas_total} pagadas</span>
                                      <span>{progress.toFixed(0)}%</span>
                                    </div>
                                    <div style={{ width: '100%', height: '8px', background: 'var(--light)', borderRadius: '4px', overflow: 'hidden' }}>
                                      <div style={{ height: '100%', width: `${progress}%`, background: 'var(--success)', borderRadius: '4px' }}></div>
                                    </div>
                                  </div>
                                )
                              })
                            )}
                          </div>
                        )}

                        {activeTab === 'historial' && (
                          <div className="tab-pane">
                            <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '16px', color: 'var(--dark)' }}>Historial de Acciones de Campo</h3>
                            
                            {clientDetails.actions.length === 0 ? (
                              <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem' }}>No hay acciones de campo registradas para este cliente.</p>
                            ) : (
                              <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
                                {clientDetails.actions.map((act) => (
                                  <div key={act.id} style={{ display: 'flex', gap: '12px', borderLeft: '3px solid var(--primary)', padding: '4px 0 4px 16px', position: 'relative' }}>
                                    <div style={{ position: 'absolute', left: '-7px', top: '10px', width: '11px', height: '11px', borderRadius: '50%', background: 'var(--primary)' }}></div>
                                    <div>
                                      <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
                                        <span style={{ fontWeight: 700, fontSize: '0.9rem', color: 'var(--dark)' }}>{act.tipo_gestion}</span>
                                        <span className={`badge badge-${act.resultado}`} style={{ fontSize: '0.7rem' }}>{act.resultado}</span>
                                        <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
                                          {new Date(act.timestamp_gestion).toLocaleString('es-PE')}
                                        </span>
                                      </div>
                                      <p style={{ fontSize: '0.85rem', color: 'var(--text-primary)', marginTop: '4px' }}>
                                        {act.observaciones}
                                      </p>
                                    </div>
                                  </div>
                                ))}
                              </div>
                            )}
                          </div>
                        )}
                      </>
                    )}
                  </div>
                </div>

              </div>
            </div>
            <div className="modal-footer">
              <button className="btn btn-secondary" onClick={() => setSelectedClient(null)}>Cerrar Ficha</button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}
