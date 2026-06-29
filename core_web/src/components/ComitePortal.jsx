import React, { useState, useEffect, useMemo } from 'react'
import { supabase } from '../supabase'
import BrandLogo from './BrandLogo'
import ComiteBandeja from './ComiteBandeja'
import ComiteRevision from './ComiteRevision'
import { ImageViewerModal } from './ComiteDocumentos'
import { modoExpedienteComite } from '../utils/comiteExpediente'
import { Clock, LogOut, ChevronDown } from 'lucide-react'

const ESTADOS_COMITE = ['recibido_comite', 'en_evaluacion', 'aprobado', 'condicionado', 'rechazado', 'desembolsado']

const ESTADO_LABELS = {
  recibido_comite: 'Recibido Comité',
  en_evaluacion: 'En Evaluación',
  aprobado: 'Aprobado',
  condicionado: 'Condicionado',
  rechazado: 'Rechazado',
  desembolsado: 'Desembolsado',
  enviado: 'Enviado',
  solicitada_cliente: 'Enviado por Cliente',
}

function calcularAmortizacion({ principal, teaPercent, meses, diaPago, fechaDesembolso }) {
  const cronograma = []
  if (principal <= 0 || teaPercent <= 0 || meses <= 0) return cronograma

  const tea = teaPercent / 100
  const tem = Math.pow(1 + tea, 1 / 12) - 1
  const cuota = principal * (tem * Math.pow(1 + tem, meses)) / (Math.pow(1 + tem, meses) - 1)

  let saldo = principal
  let fechaVencimiento = new Date(fechaDesembolso.getFullYear(), fechaDesembolso.getMonth(), diaPago)
  const minPrimeraCuota = new Date(fechaDesembolso)
  minPrimeraCuota.setDate(minPrimeraCuota.getDate() + 15)

  if (fechaVencimiento < minPrimeraCuota) {
    fechaVencimiento = new Date(fechaVencimiento.getFullYear(), fechaVencimiento.getMonth() + 1, diaPago)
  }

  for (let i = 1; i <= meses; i++) {
    const interes = saldo * tem
    let capital = cuota - interes
    if (i === meses) capital = saldo
    const cuotaTotal = capital + interes
    saldo -= capital

    cronograma.push({
      numero: i,
      fecha: fechaVencimiento.toLocaleDateString('es-PE'),
      capital,
      interes,
      cuota: cuotaTotal,
    })

    fechaVencimiento = new Date(fechaVencimiento.getFullYear(), fechaVencimiento.getMonth() + 1, diaPago)
  }

  return cronograma
}

export default function ComitePortal({ asesor, onLogout }) {
  const [vista, setVista] = useState('bandeja')
  const [solicitudes, setSolicitudes] = useState([])
  const [loading, setLoading] = useState(true)
  const [query, setQuery] = useState('')
  const [filtroEstado, setFiltroEstado] = useState('todos')
  const [selected, setSelected] = useState(null)
  const [detalle, setDetalle] = useState(null)
  const [loadingDetalle, setLoadingDetalle] = useState(false)
  const [currentTime, setCurrentTime] = useState(new Date())
  const [showUserMenu, setShowUserMenu] = useState(false)
  const [msg, setMsg] = useState(null)
  const [saving, setSaving] = useState(false)

  const [showAprobar, setShowAprobar] = useState(false)
  const [showRechazar, setShowRechazar] = useState(false)
  const [formAprobar, setFormAprobar] = useState({ monto: '', diaPago: 15, fechaDes: '', comentario: '' })
  const [motivoRechazo, setMotivoRechazo] = useState('')
  const [imageViewer, setImageViewer] = useState(null)

  const openImageViewer = (title, src) => setImageViewer({ title, src })

  useEffect(() => {
    const t = setInterval(() => setCurrentTime(new Date()), 1000)
    return () => clearInterval(t)
  }, [])

  useEffect(() => {
    fetchSolicitudes()
  }, [])

  const fetchSolicitudes = async () => {
    setLoading(true)
    try {
      const { data, error } = await supabase
        .from('solicitudes_credito')
        .select(`
          id, numero_expediente, tipo_negocio, nombre_negocio,
          ingresos_estimados, gastos_mensuales, monto_solicitado, plazo_meses,
          cuota_estimada, tea_referencial, destino_credito, estado,
          created_at, updated_at, monto_aprobado, cuota_definitiva, motivo_rechazo,
          dia_pago, fecha_desembolso, comentario_comite,
          prioridad_etiqueta, direccion_visita, latitud, longitud,
          visita_confirmada, motivo_cierre_visita,
          clientes ( nombres, apellidos, numero_documento, calificacion_sbs, fecha_nacimiento ),
          asesores_negocio ( nombres, apellidos )
        `)
        .in('estado', ESTADOS_COMITE)
        .order('created_at', { ascending: false })

      if (error) throw error
      setSolicitudes(data || [])

      if (selected) {
        const refreshed = (data || []).find((s) => s.id === selected.id)
        if (refreshed) setSelected(refreshed)
      }
    } catch (err) {
      console.error(err)
      setMsg(`Error al cargar solicitudes: ${err.message}`)
    } finally {
      setLoading(false)
    }
  }

  const fetchDetalle = async (sol) => {
    setLoadingDetalle(true)
    setDetalle(null)
    try {
      const [solRes, docsRes, buroRes] = await Promise.all([
        supabase
          .from('solicitudes_credito')
          .select(`
            firma_digital_url, monto_aprobado, cuota_definitiva, motivo_rechazo,
            comentario_comite, dia_pago, fecha_desembolso, producto_solicitado
          `)
          .eq('id', sol.id)
          .single(),
        supabase
          .from('solicitudes_documentos')
          .select('id, tipo_documento, storage_url, tamanio_kb')
          .eq('solicitud_id', sol.id),
        supabase
          .from('consultas_buro')
          .select('calificacion_sbs, deuda_total_pen, mayor_deuda, dias_mayor_mora, resultado_json')
          .eq('solicitud_id', sol.id)
          .maybeSingle(),
      ])

      if (solRes.error) throw solRes.error
      if (docsRes.error) throw docsRes.error
      if (buroRes.error && buroRes.error.code !== 'PGRST116') throw buroRes.error

      if (solRes.data) {
        setSelected((prev) => (prev?.id === sol.id ? { ...prev, ...solRes.data } : prev))
      }

      setDetalle({ documentos: docsRes.data || [], buro: buroRes.data ?? null })
    } catch (err) {
      console.error(err)
      setDetalle({ documentos: [], buro: null })
      setMsg(`No se pudo cargar el expediente: ${err.message}`)
    } finally {
      setLoadingDetalle(false)
    }
  }

  const handleVolver = () => {
    setVista('bandeja')
    setSelected(null)
    setDetalle(null)
    setShowAprobar(false)
    setShowRechazar(false)
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  const handleAbrirRevision = async (sol) => {
    setSelected(sol)
    setDetalle(null)
    setVista('revision')
    setShowAprobar(false)
    setShowRechazar(false)
    setMsg(null)
    window.scrollTo({ top: 0, behavior: 'auto' })
    await fetchDetalle(sol)
  }

  const filtradas = useMemo(() => {
    return solicitudes.filter((s) => {
      const c = s.clientes || {}
      const nombre = `${c.nombres || ''} ${c.apellidos || ''}`.toLowerCase()
      const dni = c.numero_documento || ''
      const exp = (s.numero_expediente || '').toLowerCase()
      const q = query.toLowerCase()
      const matchQuery = !q || nombre.includes(q) || dni.includes(q) || exp.includes(q)
      const matchEstado = filtroEstado === 'todos' || s.estado === filtroEstado
      return matchQuery && matchEstado
    })
  }, [solicitudes, query, filtroEstado])

  const kpis = useMemo(() => {
    const pendientes = solicitudes.filter((s) => ['recibido_comite', 'en_evaluacion', 'enviado', 'solicitada_cliente'].includes(s.estado)).length
    const aprobadas = solicitudes.filter((s) => s.estado === 'aprobado' || s.estado === 'desembolsado').length
    const rechazadas = solicitudes.filter((s) => s.estado === 'rechazado').length
    const montoAprobado = solicitudes
      .filter((s) => s.estado === 'aprobado' || s.estado === 'desembolsado')
      .reduce((sum, s) => sum + (s.monto_aprobado || s.monto_solicitado || 0), 0)
    return { total: solicitudes.length, pendientes, aprobadas, rechazadas, montoAprobado }
  }, [solicitudes])

  const abrirAprobar = () => {
    if (!selected || !['recibido_comite', 'en_evaluacion'].includes(selected.estado)) return
    setFormAprobar({
      monto: String(Math.round(selected.monto_solicitado || 0)),
      diaPago: 15,
      fechaDes: new Date().toISOString().substring(0, 10),
      comentario: '',
    })
    setShowAprobar(true)
  }

  const handleAprobar = async () => {
    if (!selected) return
    const monto = parseFloat(formAprobar.monto)
    if (!monto || monto <= 0 || monto > selected.monto_solicitado) {
      setMsg('El monto aprobado debe ser mayor a 0 y no superar el monto solicitado.')
      return
    }
    setSaving(true)
    try {
      const fechaDes = new Date(formAprobar.fechaDes + 'T12:00:00')
      const cuotas = calcularAmortizacion({
        principal: monto,
        teaPercent: selected.tea_referencial,
        meses: selected.plazo_meses,
        diaPago: formAprobar.diaPago,
        fechaDesembolso: fechaDes,
      })
      const cuotaDef = cuotas[0]?.cuota || selected.cuota_estimada

      const { error } = await supabase
        .from('solicitudes_credito')
        .update({
          estado: 'aprobado',
          monto_aprobado: monto,
          comentario_comite: formAprobar.comentario || 'Aprobado por comité',
          dia_pago: formAprobar.diaPago,
          fecha_desembolso: formAprobar.fechaDes,
          cuota_definitiva: cuotaDef,
          updated_at: new Date().toISOString(),
        })
        .eq('id', selected.id)

      if (error) throw error
      setShowAprobar(false)
      setMsg('Solicitud aprobada correctamente.')
      await fetchSolicitudes()
      handleVolver()
    } catch (err) {
      setMsg(`Error al aprobar: ${err.message}`)
    } finally {
      setSaving(false)
    }
  }

  const handleRechazar = async () => {
    if (!selected || !motivoRechazo.trim()) {
      setMsg('Indique el motivo de rechazo.')
      return
    }
    setSaving(true)
    try {
      const { error } = await supabase
        .from('solicitudes_credito')
        .update({
          estado: 'rechazado',
          motivo_rechazo: motivoRechazo.trim(),
          updated_at: new Date().toISOString(),
        })
        .eq('id', selected.id)

      if (error) throw error
      setShowRechazar(false)
      setMotivoRechazo('')
      setMsg('Solicitud rechazada.')
      await fetchSolicitudes()
      handleVolver()
    } catch (err) {
      setMsg(`Error al rechazar: ${err.message}`)
    } finally {
      setSaving(false)
    }
  }

  const handleEnEvaluacion = async () => {
    if (!selected || selected.estado !== 'recibido_comite') return
    setSaving(true)
    try {
      const { error } = await supabase
        .from('solicitudes_credito')
        .update({ estado: 'en_evaluacion', updated_at: new Date().toISOString() })
        .eq('id', selected.id)
      if (error) throw error
      setMsg('Expediente puesto en evaluación.')
      await fetchSolicitudes()
      setSelected((prev) => (prev ? { ...prev, estado: 'en_evaluacion' } : prev))
    } catch (err) {
      setMsg(err.message)
    } finally {
      setSaving(false)
    }
  }

  const previewCuotas = useMemo(() => {
    if (!showAprobar || !selected) return []
    const monto = parseFloat(formAprobar.monto)
    if (!monto) return []
    return calcularAmortizacion({
      principal: monto,
      teaPercent: selected.tea_referencial,
      meses: selected.plazo_meses,
      diaPago: formAprobar.diaPago,
      fechaDesembolso: new Date((formAprobar.fechaDes || new Date().toISOString().substring(0, 10)) + 'T12:00:00'),
    })
  }, [showAprobar, selected, formAprobar])

  const formattedTime = currentTime.toLocaleTimeString('es-PE', { hour: '2-digit', minute: '2-digit', second: '2-digit' })

  return (
    <div className={`app-container app-layout-top comite-portal ${vista === 'revision' ? 'comite-portal-revision' : ''}`}>
      <header className="app-top-header">
        <div className="header-brand-row">
          <BrandLogo variant="full" tone="onDark" height={42} />
          <div className="brand-tagline">Comité de Crédito</div>
        </div>
        <div className="header-user-row">
          <div className="header-clock">
            <Clock size={15} />
            <span>{formattedTime}</span>
          </div>
          <div className="header-user-menu">
            <button type="button" className="header-user-btn" onClick={() => setShowUserMenu((v) => !v)}>
              <div className="avatar-circle avatar-sm">
                {asesor.nombres.charAt(0)}{asesor.apellidos.charAt(0)}
              </div>
              <div className="header-user-text">
                <strong>{asesor.nombres} {asesor.apellidos}</strong>
                <span>Administrador — Comité</span>
              </div>
              <ChevronDown size={16} />
            </button>
            {showUserMenu && (
              <div className="header-user-dropdown">
                <button type="button" onClick={onLogout} className="logout-item">
                  <LogOut size={16} /> Cerrar sesión
                </button>
              </div>
            )}
          </div>
        </div>
      </header>

      <main className={`content-body content-body-top ${vista === 'revision' ? 'comite-revision-body' : ''}`}>
        {msg && (
          <div className="comite-alert" onClick={() => setMsg(null)} role="status">
            {msg}
          </div>
        )}

        {vista === 'bandeja' ? (
          <ComiteBandeja
            loading={loading}
            query={query}
            setQuery={setQuery}
            filtroEstado={filtroEstado}
            setFiltroEstado={setFiltroEstado}
            filtradas={filtradas}
            kpis={kpis}
            estadoLabels={ESTADO_LABELS}
            onRefresh={fetchSolicitudes}
            onRevisar={handleAbrirRevision}
          />
        ) : selected ? (
          <ComiteRevision
            solicitud={selected}
            detalle={detalle}
            loadingDetalle={loadingDetalle}
            modoRevision={modoExpedienteComite(selected.estado)}
            estadoLabels={ESTADO_LABELS}
            saving={saving}
            onVolver={handleVolver}
            onEnEvaluacion={handleEnEvaluacion}
            onAprobar={abrirAprobar}
            onRechazar={() => setShowRechazar(true)}
            onViewImage={openImageViewer}
          />
        ) : (
          <div className="empty-state">
            <p>No se pudo abrir el expediente.</p>
            <button type="button" className="btn btn-secondary" onClick={handleVolver}>
              Volver a la bandeja
            </button>
          </div>
        )}
      </main>

      {showAprobar && selected && (
        <div className="modal-overlay">
          <div className="modal-content large">
            <div className="modal-header">
              <h2>Aprobar crédito — {selected.numero_expediente}</h2>
              <button type="button" className="modal-close" onClick={() => setShowAprobar(false)}>✕</button>
            </div>
            <div className="modal-body">
              <div className="comite-approve-grid">
                <div>
                  <label className="form-label">Monto aprobado (S/)</label>
                  <input
                    type="number"
                    className="comite-input"
                    value={formAprobar.monto}
                    onChange={(e) => setFormAprobar({ ...formAprobar, monto: e.target.value })}
                    max={selected.monto_solicitado}
                  />
                  <label className="form-label">Día de pago mensual</label>
                  <select
                    className="comite-input"
                    value={formAprobar.diaPago}
                    onChange={(e) => setFormAprobar({ ...formAprobar, diaPago: parseInt(e.target.value, 10) })}
                  >
                    {Array.from({ length: 28 }, (_, i) => i + 1).map((d) => (
                      <option key={d} value={d}>Día {d} de cada mes</option>
                    ))}
                  </select>
                  <label className="form-label">Fecha de desembolso</label>
                  <input
                    type="date"
                    className="comite-input"
                    value={formAprobar.fechaDes}
                    onChange={(e) => setFormAprobar({ ...formAprobar, fechaDes: e.target.value })}
                  />
                  <label className="form-label">Comentario del comité</label>
                  <textarea
                    className="comite-input"
                    rows={3}
                    value={formAprobar.comentario}
                    onChange={(e) => setFormAprobar({ ...formAprobar, comentario: e.target.value })}
                    placeholder="Justificación de la decisión..."
                  />
                </div>
                <div>
                  <h4 style={{ marginBottom: '12px' }}>Vista previa del cronograma</h4>
                  {previewCuotas.length > 0 ? (
                    <div className="comite-cronograma-wrap">
                      <table className="comite-cronograma">
                        <thead>
                          <tr><th>N°</th><th>Venc.</th><th>Capital</th><th>Interés</th><th>Cuota</th></tr>
                        </thead>
                        <tbody>
                          {previewCuotas.slice(0, 6).map((c) => (
                            <tr key={c.numero}>
                              <td>{c.numero}</td>
                              <td>{c.fecha}</td>
                              <td>S/ {c.capital.toFixed(2)}</td>
                              <td>S/ {c.interes.toFixed(2)}</td>
                              <td>S/ {c.cuota.toFixed(2)}</td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                      {previewCuotas.length > 6 && <p className="comite-muted">+ {previewCuotas.length - 6} cuotas más</p>}
                    </div>
                  ) : (
                    <p className="comite-muted">Ingrese un monto válido para ver el cronograma.</p>
                  )}
                </div>
              </div>
            </div>
            <div className="modal-footer">
              <button type="button" className="btn btn-secondary" onClick={() => setShowAprobar(false)}>Cancelar</button>
              <button type="button" className="btn btn-primary" onClick={handleAprobar} disabled={saving}>
                {saving ? 'Guardando...' : 'Confirmar aprobación'}
              </button>
            </div>
          </div>
        </div>
      )}

      {imageViewer && (
        <ImageViewerModal
          title={imageViewer.title}
          src={imageViewer.src}
          onClose={() => setImageViewer(null)}
        />
      )}

      {showRechazar && (
        <div className="modal-overlay">
          <div className="modal-content">
            <div className="modal-header">
              <h2>Rechazar solicitud</h2>
              <button type="button" className="modal-close" onClick={() => setShowRechazar(false)}>✕</button>
            </div>
            <div className="modal-body">
              <label className="form-label">Motivo de rechazo</label>
              <textarea
                className="comite-input"
                rows={4}
                value={motivoRechazo}
                onChange={(e) => setMotivoRechazo(e.target.value)}
                placeholder="Describa el motivo para el operador y el cliente..."
              />
            </div>
            <div className="modal-footer">
              <button type="button" className="btn btn-secondary" onClick={() => setShowRechazar(false)}>Cancelar</button>
              <button type="button" className="btn btn-primary" onClick={handleRechazar} disabled={saving}>
                {saving ? 'Guardando...' : 'Confirmar rechazo'}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}
