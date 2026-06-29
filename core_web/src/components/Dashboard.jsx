import React, { useState, useEffect } from 'react'
import { supabase } from '../supabase'
import { MapPin, CheckCircle, Wallet, FileCheck, ArrowRight, Briefcase, FilePlus, Shield, AlertTriangle, ClipboardList, BarChart3 } from 'lucide-react'

export default function Dashboard({ user, asesor, setActiveTab }) {
  const [stats, setStats] = useState({
    visitasPendientes: 0,
    visitasTotal: 0,
    gestionadasHoy: 0,
    montoCartera: 0,
    solicitudesAprobadas: 0,
    solicitudesMes: 0,
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchDashboardData()
  }, [asesor])

  const fetchDashboardData = async () => {
    setLoading(true)
    try {
      const isSupervisor = asesor.perfil === 'jefe_unidad' || asesor.perfil === 'administrador'
      const hoy = new Date().toISOString().substring(0, 10)

      const startOfMonth = new Date()
      startOfMonth.setDate(1)
      const startStr = startOfMonth.toISOString().substring(0, 10)

      // Cartera del día
      let carteraQuery = supabase
        .from('cartera_diaria')
        .select('estado_visita')
        .eq('fecha_asignacion', hoy)

      if (!isSupervisor) {
        carteraQuery = carteraQuery.eq('asesor_id', asesor.id)
      }

      const { data: carteraData } = await carteraQuery
      const visitasTotal = carteraData?.length || 0
      const visitasPendientes = (carteraData || []).filter(v => v.estado_visita === 'pendiente').length
      const gestionadasHoy = (carteraData || []).filter(v => v.estado_visita === 'visitado').length

      // Monto en cartera (colocación vigente)
      let creditosQuery = supabase
        .from('creditos')
        .select('monto_desembolsado')
        .eq('estado', 'vigente')

      if (!isSupervisor) {
        creditosQuery = creditosQuery.eq('asesor_id', asesor.id)
      }

      const { data: creditosData } = await creditosQuery
      const montoCartera = (creditosData || []).reduce((sum, c) => sum + (c.monto_desembolsado || 0), 0)

      // Solicitudes del mes
      let solQuery = supabase
        .from('solicitudes_credito')
        .select('estado, created_at')
        .gte('created_at', startStr)

      if (!isSupervisor) {
        solQuery = solQuery.eq('asesor_id', asesor.id)
      } else {
        solQuery = solQuery.eq('agencia_id', asesor.agencia_id)
      }

      const { data: solData } = await solQuery
      const solicitudesMes = (solData || []).filter(s => s.estado !== 'borrador').length
      const solicitudesAprobadas = (solData || []).filter(s => s.estado === 'aprobado' || s.estado === 'desembolsado').length

      setStats({
        visitasPendientes,
        visitasTotal,
        gestionadasHoy,
        montoCartera,
        solicitudesAprobadas,
        solicitudesMes,
      })
    } catch (err) {
      console.error('Error fetching dashboard stats:', err)
    } finally {
      setLoading(false)
    }
  }

  const quickActions = [
    { title: 'Cartera del día', desc: 'Clientes asignados para visitar hoy', tab: 'Cartera', icon: <Briefcase size={22} />, color: 'var(--primary)' },
    { title: 'Nueva solicitud', desc: 'Registrar una solicitud de crédito', tab: 'NuevaSolicitud', icon: <FilePlus size={22} />, color: 'var(--info)' },
    { title: 'Pre-evaluar / Buró', desc: 'Capacidad de pago y listas negras', tab: 'Evaluacion', icon: <Shield size={22} />, color: 'var(--purple)' },
    { title: 'Cobranza', desc: 'Gestión de mora del día', tab: 'Cobranza', icon: <AlertTriangle size={22} />, color: 'var(--warning)' },
    { title: 'Mis solicitudes', desc: 'Tablero de estado de expedientes', tab: 'Solicitudes', icon: <ClipboardList size={22} />, color: '#EC4899' },
    { title: 'Reportes', desc: 'Productividad del equipo', tab: 'Reportes', icon: <BarChart3 size={22} />, color: 'var(--success)' },
  ]

  const perfilLabel = asesor.perfil === 'jefe_unidad' ? 'Jefe de Unidad' : 'Operador'

  return (
    <div>
      <div style={{ marginBottom: '28px' }}>
        <h2 style={{ fontSize: '1.75rem', fontWeight: 800, color: 'var(--dark)' }}>
          Hola, {asesor.nombres}.
        </h2>
        <p style={{ color: 'var(--text-secondary)' }}>
          Este es el resumen de tu jornada en campo como {perfilLabel.toLowerCase()} de Caja Huancayo.
        </p>
      </div>

      {loading ? (
        <div className="empty-state">
          <p>Cargando resumen del día...</p>
        </div>
      ) : (
        <>
          <div className="kpi-grid kpi-grid-4">
            <div className="kpi-card primary">
              <div className="kpi-data">
                <h3>Visitas pendientes</h3>
                <p>{stats.visitasPendientes}</p>
                <span className="kpi-subtitle">de {stats.visitasTotal} en cartera</span>
              </div>
              <div className="kpi-icon-wrapper">
                <MapPin size={24} />
              </div>
            </div>

            <div className="kpi-card info">
              <div className="kpi-data">
                <h3>Gestionadas hoy</h3>
                <p>{stats.gestionadasHoy}</p>
                <span className="kpi-subtitle">{stats.gestionadasHoy === 1 ? 'visita registrada' : 'visitas registradas'}</span>
              </div>
              <div className="kpi-icon-wrapper">
                <CheckCircle size={24} />
              </div>
            </div>

            <div className="kpi-card warning">
              <div className="kpi-data">
                <h3>Monto en cartera</h3>
                <p style={{ fontSize: '1.4rem' }}>S/ {stats.montoCartera.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</p>
                <span className="kpi-subtitle">colocación gestionada</span>
              </div>
              <div className="kpi-icon-wrapper">
                <Wallet size={24} />
              </div>
            </div>

            <div className="kpi-card purple">
              <div className="kpi-data">
                <h3>Solicitudes aprobadas</h3>
                <p>{stats.solicitudesAprobadas}</p>
                <span className="kpi-subtitle">de {stats.solicitudesMes} este mes</span>
              </div>
              <div className="kpi-icon-wrapper">
                <FileCheck size={24} />
              </div>
            </div>
          </div>

          <div className="quick-actions-panel">
            <h3 className="quick-actions-title">Accesos rápidos</h3>
            <div className="quick-actions-grid quick-actions-grid-3">
              {quickActions.map((action, idx) => (
                <div
                  key={idx}
                  className="action-btn-card action-btn-card-rich"
                  onClick={() => setActiveTab(action.tab)}
                >
                  <div className="action-card-top">
                    <div className="icon-container" style={{ color: action.color, background: `${action.color}18` }}>
                      {action.icon}
                    </div>
                    <ArrowRight size={18} className="action-arrow" />
                  </div>
                  <div>
                    <span className="action-card-title">{action.title}</span>
                    <p className="action-card-desc">{action.desc}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </>
      )}
    </div>
  )
}
