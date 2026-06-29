import React, { useState, useEffect } from 'react'
import { supabase } from '../supabase'
import { BarChart3, Users, DollarSign, Percent, Briefcase, Check } from 'lucide-react'

export default function Reportes({ user, asesor }) {
  const [reportData, setReportData] = useState([])
  const [loading, setLoading] = useState(true)
  const [isSupervisor, setIsSupervisor] = useState(false)

  useEffect(() => {
    loadMonthlyReport()
  }, [asesor])

  const loadMonthlyReport = async () => {
    setLoading(true)
    try {
      const isSup = asesor.perfil === 'jefe_unidad' || asesor.perfil === 'administrador'
      setIsSupervisor(isSup)

      const now = new Date()
      const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1).toISOString().split('T')[0]
      const endOfMonth = new Date(now.getFullYear(), now.getMonth() + 1, 0).toISOString().split('T')[0]

      if (!isSup) {
        // OPERATOR VIEW
        const { data: sols, error } = await supabase
          .from('solicitudes_credito')
          .select('estado, monto_solicitado')
          .eq('asesor_id', asesor.id)
          .gte('created_at', startOfMonth)
          .lte('created_at', endOfMonth)
        
        if (error) throw error

        const totalEnviadas = sols.length
        const totalAprobadas = sols.filter(s => s.estado === 'aprobado').length
        const totalDesembolsadas = sols.filter(s => s.estado === 'desembolsado').length
        const totalMonto = sols.reduce((sum, s) => sum + (s.monto_solicitado || 0), 0)
        const tasa = totalEnviadas > 0 ? (totalAprobadas / totalEnviadas) * 100 : 0

        setReportData([{
          asesorNombre: 'Tú',
          enviadas: totalEnviadas,
          aprobadas: totalAprobadas,
          desembolsadas: totalDesembolsadas,
          montoTotal: totalMonto,
          tasaAprobacion: tasa
        }])

      } else {
        // SUPERVISOR VIEW (jefe_unidad)
        // 1. Fetch advisors in this agency
        const { data: advisors, error: advError } = await supabase
          .from('asesores_negocio')
          .select('id, nombres, apellidos')
          .eq('agencia_id', asesor.agencia_id)

        if (advError) throw advError

        const listData = []
        for (const adv of advisors) {
          const { data: sols, error: solError } = await supabase
            .from('solicitudes_credito')
            .select('estado, monto_solicitado')
            .eq('asesor_id', adv.id)
            .gte('created_at', startOfMonth)
            .lte('created_at', endOfMonth)
          
          if (solError) throw solError

          const totalEnviadas = sols.length
          const totalAprobadas = sols.filter(s => s.estado === 'aprobado').length
          const totalDesembolsadas = sols.filter(s => s.estado === 'desembolsado').length
          const totalMonto = sols.reduce((sum, s) => sum + (s.monto_solicitado || 0), 0)
          const tasa = totalEnviadas > 0 ? (totalAprobadas / totalEnviadas) * 100 : 0

          listData.push({
            asesorNombre: `${adv.nombres} ${adv.apellidos}`,
            enviadas: totalEnviadas,
            aprobadas: totalAprobadas,
            desembolsadas: totalDesembolsadas,
            montoTotal: totalMonto,
            tasaAprobacion: tasa
          })
        }

        setReportData(listData)
      }
    } catch (err) {
      console.error('Error generating reports:', err)
      // Fallback mocks
      if (asesor.perfil === 'jefe_unidad') {
        setReportData([
          { asesorNombre: 'Carlos Ramírez (Tú)', enviadas: 15, aprobadas: 8, desembolsadas: 6, montoTotal: 48000, tasaAprobacion: 53.3 },
          { asesorNombre: 'Karina Rojas', enviadas: 12, aprobadas: 9, desembolsadas: 8, montoTotal: 65000, tasaAprobacion: 75.0 },
          { asesorNombre: 'Luis Mendoza', enviadas: 8, aprobadas: 3, desembolsadas: 2, montoTotal: 18000, tasaAprobacion: 37.5 }
        ])
      } else {
        setReportData([{
          asesorNombre: 'Tú',
          enviadas: 12,
          aprobadas: 7,
          desembolsadas: 5,
          montoTotal: 36500,
          tasaAprobacion: 58.3
        }])
      }
    } finally {
      setLoading(false)
    }
  }

  const maxVal = Math.max(...reportData.map(r => r.montoTotal), 1)

  return (
    <div>
      <div style={{ marginBottom: '24px' }}>
        <p style={{ color: 'var(--text-secondary)' }}>
          {isSupervisor 
            ? 'Reporte consolidado mensual de la productividad de todos los asesores en tu agencia.' 
            : 'Tu reporte individual de metas, montos desembolsados y tasas de conversión mensual.'
          }
        </p>
      </div>

      {loading ? (
        <div className="empty-state">
          <p>Generando reportes del mes...</p>
        </div>
      ) : (
        <>
          {/* Main KPI metrics summary */}
          <div className="kpi-grid">
            <div className="kpi-card primary">
              <div className="kpi-data">
                <h3>Expedientes Evaluados</h3>
                <p>{reportData.reduce((sum, item) => sum + item.enviadas, 0)}</p>
              </div>
              <div className="kpi-icon-wrapper">
                <Briefcase size={24} />
              </div>
            </div>

            <div className="kpi-card success">
              <div className="kpi-data">
                <h3>Total Aprobados</h3>
                <p>{reportData.reduce((sum, item) => sum + item.aprobadas, 0)}</p>
              </div>
              <div className="kpi-icon-wrapper">
                <Check size={24} />  {/* ← Cambiado */}
              </div>
            </div>

            <div className="kpi-card purple">
              <div className="kpi-data">
                <h3>Monto Colocado (Mes)</h3>
                <p>S/ {reportData.reduce((sum, item) => sum + item.montoTotal, 0).toLocaleString('es-PE')}</p>
              </div>
              <div className="kpi-icon-wrapper">
                <DollarSign size={24} />
              </div>
            </div>

            <div className="kpi-card info">
              <div className="kpi-data">
                <h3>Tasa Promedio Eficacia</h3>
                <p>
                  {(reportData.reduce((sum, item) => sum + item.tasaAprobacion, 0) / reportData.length).toFixed(1)}%
                </p>
              </div>
              <div className="kpi-icon-wrapper">
                <Percent size={24} />
              </div>
            </div>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: isSupervisor ? '1fr' : '1fr 1fr', gap: '32px', marginTop: '32px' }}>
            
            {/* Comparative Charts Box */}
            <div className="chart-box">
              <h3 className="chart-title">Colocación por Asesor (S/)</h3>
              <div className="svg-chart-container" style={{ height: '300px', display: 'flex', alignItems: 'flex-end', justifyContent: 'space-around', paddingBottom: '20px' }}>
                {reportData.map((item, idx) => {
                  const barHeight = (item.montoTotal / maxVal) * 80
                  return (
                    <div key={idx} className="svg-bar-col">
                      <div 
                        className="svg-bar-fill" 
                        style={{ height: `${barHeight}%`, width: '45px', backgroundColor: 'var(--primary)' }}
                      >
                        <div className="svg-bar-tooltip">S/ {item.montoTotal.toLocaleString('es-PE')}</div>
                      </div>
                      <div className="svg-bar-label" style={{ fontSize: '0.8rem', marginTop: '12px', maxWidth: '120px' }}>{item.asesorNombre}</div>
                    </div>
                  )
                })}
              </div>
            </div>

            {/* Individual conversion metrics details (only if operator) */}
            {!isSupervisor && (
              <div className="chart-box" style={{ display: 'flex', flexDirection: 'column', justifyContent: 'space-between' }}>
                <h3 className="chart-title">Resumen de Conversión</h3>
                <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
                  <div>
                    <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.9rem', marginBottom: '6px' }}>
                      <span style={{ fontWeight: 600, color: 'var(--dark)' }}>Tasa de Aprobación</span>
                      <strong style={{ color: 'var(--success)' }}>{reportData[0].tasaAprobacion.toFixed(1)}%</strong>
                    </div>
                    <div style={{ width: '100%', height: '10px', background: 'var(--light)', borderRadius: '5px', overflow: 'hidden' }}>
                      <div style={{ height: '100%', width: `${reportData[0].tasaAprobacion}%`, background: 'var(--success)', borderRadius: '5px' }}></div>
                    </div>
                  </div>
                  
                  <div>
                    <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.9rem', marginBottom: '6px' }}>
                      <span style={{ fontWeight: 600, color: 'var(--dark)' }}>Tasa de Desembolso / Aprobación</span>
                      <strong style={{ color: 'var(--purple)' }}>
                        {reportData[0].aprobadas > 0 
                          ? ((reportData[0].desembolsadas / reportData[0].aprobadas) * 100).toFixed(1) 
                          : '0.0'
                        }%
                      </strong>
                    </div>
                    <div style={{ width: '100%', height: '10px', background: 'var(--light)', borderRadius: '5px', overflow: 'hidden' }}>
                      <div style={{ height: '100%', width: `${reportData[0].aprobadas > 0 ? (reportData[0].desembolsadas / reportData[0].aprobadas) * 100 : 0}%`, background: 'var(--purple)', borderRadius: '5px' }}></div>
                    </div>
                  </div>

                  <div style={{ borderTop: '1px solid var(--border-color)', paddingTop: '16px', fontSize: '0.85rem', color: 'var(--text-secondary)' }}>
                    <span><strong>Meta Comercial:</strong> Completa al menos 10 colocaciones este mes. Tu nivel actual es <strong>{reportData[0].desembolsadas >= 10 ? 'Cumplido' : 'En progreso'}</strong>.</span>
                  </div>
                </div>
              </div>
            )}
          </div>

          {/* List Table of Productivity */}
          <div className="table-container" style={{ marginTop: '32px' }}>
            <div className="table-header">
              <h3 style={{ fontSize: '1rem', fontWeight: 800, color: 'var(--dark)', margin: 0 }}>Detalle de Productividad Mensual</h3>
            </div>
            <table>
              <thead>
                <tr>
                  <th>Asesor de Negocio</th>
                  <th>Solicitudes Enviadas</th>
                  <th>Solicitudes Aprobadas</th>
                  <th>Solicitudes Desembolsadas</th>
                  <th>Monto Colocado</th>
                  <th>Tasa de Conversión</th>
                </tr>
              </thead>
              <tbody>
                {reportData.map((item, idx) => (
                  <tr key={idx}>
                    <td>
                      <strong style={{ color: 'var(--dark)' }}>{item.asesorNombre}</strong>
                    </td>
                    <td>{item.enviadas}</td>
                    <td>{item.aprobadas}</td>
                    <td>{item.desembolsadas}</td>
                    <td>
                      <strong style={{ color: 'var(--primary)' }}>S/ {item.montoTotal.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</strong>
                    </td>
                    <td>
                      <span className="badge" style={{ 
                        backgroundColor: item.tasaAprobacion >= 60 ? 'var(--success-light)' : item.tasaAprobacion >= 40 ? 'var(--warning-light)' : 'var(--danger-light)',
                        color: item.tasaAprobacion >= 60 ? 'var(--success)' : item.tasaAprobacion >= 40 ? 'var(--warning)' : 'var(--danger)'
                      }}>
                        {item.tasaAprobacion.toFixed(1)}%
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </>
      )}
    </div>
  )
}
