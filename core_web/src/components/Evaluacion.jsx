import React, { useState } from 'react'
import { supabase } from '../supabase'
import { simularBuroPorDni } from '../utils/simulacionBuro'
import { Calculator, Search, ShieldCheck, ShieldAlert, BadgeInfo, Play, ArrowRight, UserCheck } from 'lucide-react'

export default function Evaluacion({ user, asesor }) {
  // Simulator state
  const [ingresos, setIngresos] = useState(3000)
  const [gastos, setGastos] = useState(1200)
  const [monto, setMonto] = useState(5000)
  const [plazo, setPlazo] = useState(12)
  const [tea, setTea] = useState(42.0)

  // Bureau check state
  const [dni, setDni] = useState('')
  const [searching, setSearching] = useState(false)
  const [buroResult, setBuroResult] = useState(null)
  const [consentimiento, setConsentimiento] = useState(false)

  // French formula calculation
  const getCuota = () => {
    if (monto <= 0 || plazo <= 0) return 0
    const tasaMensual = Math.pow(1 + tea / 100, 1 / 12) - 1
    const factor = Math.pow(1 + tasaMensual, plazo)
    const cuota = (monto * tasaMensual * factor) / (factor - 1)
    return cuota
  }

  const cuota = getCuota()
  const excedent = ingresos - gastos
  const ratio = excedent > 0 ? (cuota / excedent) * 100 : 100

  const getCapacityResult = () => {
    if (excedent <= 0) return { label: 'NO APTO', color: 'var(--danger)', desc: 'Gastos superan o igualan a los ingresos declarados.' }
    if (ratio <= 35) return { label: 'APTO', color: 'var(--success)', desc: 'Excelente capacidad de pago. La cuota no excede el 35% del excedente neto.' }
    if (ratio <= 45) return { label: 'REVISAR CON PRECAUCIÓN', color: 'var(--warning)', desc: 'Capacidad de pago moderada. La cuota representa entre el 35% y 45% del excedente.' }
    return { label: 'NO APTO (Sobreendeudamiento)', color: 'var(--danger)', desc: 'Alto riesgo de impago. La cuota excede el 45% de la capacidad neta del solicitante.' }
  }

  const capacity = getCapacityResult()

  // Bureau simulation
  const handleConsultarBuro = async (e) => {
    e.preventDefault()
    if (dni.length !== 8) {
      alert('El DNI debe tener 8 dígitos.')
      return
    }
    if (!consentimiento) {
      alert('Se requiere marcar la casilla de consentimiento firmado por el cliente.')
      return
    }

    setSearching(true)
    setBuroResult(null)

    try {
      await new Promise(r => setTimeout(r, 1500))

      const sim = simularBuroPorDni(dni)
      const result = {
        calificacionSbs: sim.calificacionSbs,
        entidadesConDeuda: sim.entidadesConDeuda,
        deudaTotalPen: sim.deudaTotalPen,
        mayorDeuda: sim.mayorDeuda,
        diasMayorMora: sim.diasMayorMora,
        enListaNegra: sim.enListaNegra,
        bloqueaFlujo: sim.bloqueaFlujo,
        motivoBloqueo: sim.motivoBloqueo,
        interpretacion: sim.interpretacion,
        aptoBuro: sim.aptoBuro,
      }

      setBuroResult(result)

      const { error } = await supabase.from('consultas_buro').insert({
        asesor_id: asesor.id,
        dni_consultado: dni,
        calificacion_sbs: sim.calificacionSbs,
        entidades_con_deuda: sim.entidadesConDeuda,
        deuda_total_pen: sim.deudaTotalPen,
        mayor_deuda: sim.mayorDeuda,
        dias_mayor_mora: sim.diasMayorMora,
        firma_consentimiento_base64: 'FIRMA_DIGITAL_WEB_CONSENTIMIENTO',
        resultado_json: {
          calificacion: sim.calificacionSbs,
          entidades: sim.entidadesConDeuda,
          deuda_total: sim.deudaTotalPen,
          en_lista_negra: sim.enListaNegra,
          bloquea_flujo: sim.bloqueaFlujo,
          motivo_bloqueo: sim.motivoBloqueo,
          fuente: 'simulado',
        }
      })

      if (error) throw error

    } catch (err) {
      console.error('Error saving bureau query:', err)
    } finally {
      setSearching(false)
    }
  }

  return (
    <div>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(360px, 1fr))', gap: '32px' }}>
        
        {/* Simulator Panel */}
        <div className="chart-box" style={{ minHeight: '520px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '24px' }}>
            <div style={{ background: 'var(--primary-light)', color: 'var(--primary)', padding: '10px', borderRadius: '50%' }}>
              <Calculator size={20} />
            </div>
            <h3 style={{ margin: 0, fontSize: '1.2rem', fontWeight: 800 }}>Simulador de Capacidad de Pago</h3>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
            <div className="form-row">
              <div className="form-group">
                <label>Ingreso Neto Mensual</label>
                <input 
                  type="number" 
                  value={ingresos} 
                  onChange={(e) => setIngresos(Number(e.target.value))}
                />
              </div>
              <div className="form-group">
                <label>Gasto Fijo Mensual</label>
                <input 
                  type="number" 
                  value={gastos} 
                  onChange={(e) => setGastos(Number(e.target.value))}
                />
              </div>
            </div>

            <div className="form-row">
              <div className="form-group">
                <label>Monto Solicitado (S/)</label>
                <input 
                  type="number" 
                  value={monto} 
                  onChange={(e) => setMonto(Number(e.target.value))}
                />
              </div>
              <div className="form-group">
                <label>Plazo (Meses)</label>
                <select 
                  value={plazo} 
                  onChange={(e) => setPlazo(Number(e.target.value))}
                >
                  <option value={3}>3 meses</option>
                  <option value={6}>6 meses</option>
                  <option value={12}>12 meses</option>
                  <option value={18}>18 meses</option>
                  <option value={24}>24 meses</option>
                  <option value={36}>36 meses</option>
                </select>
              </div>
            </div>

            <div className="form-group">
              <label>Tasa Efectiva Anual (TEA %)</label>
              <input 
                type="number" 
                step="0.1" 
                value={tea} 
                onChange={(e) => setTea(Number(e.target.value))}
              />
            </div>

            <div className="simulator-result-box" style={{ background: '#F8FAFC', borderRadius: '10px', padding: '20px', border: '1px solid var(--border-color)', marginTop: '12px' }}>
              <div className="result-metric">
                <span className="metric-label">Cuota Estimada ({plazo} meses)</span>
                <span className="metric-val highlight">S/ {cuota.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</span>
              </div>
              
              <div className="result-metric">
                <span className="metric-label">Excedente Neto</span>
                <span className="metric-val" style={{ color: 'var(--success)' }}>S/ {excedent.toLocaleString('es-PE', { minimumFractionDigits: 2 })}</span>
              </div>

              <div className="result-metric">
                <span className="metric-label">Ratio de Endeudamiento</span>
                <span className="metric-val" style={{ color: ratio > 45 ? 'var(--danger)' : 'var(--dark)' }}>{ratio.toFixed(1)}%</span>
              </div>

              <div style={{ marginTop: '16px', borderTop: '1px solid var(--border-color)', paddingTop: '16px' }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '6px' }}>
                  <span className="badge" style={{ backgroundColor: capacity.color + '20', color: capacity.color, fontWeight: 700 }}>
                    {capacity.label}
                  </span>
                </div>
                <p style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>{capacity.desc}</p>
              </div>
            </div>
          </div>
        </div>

        {/* Bureau check panel */}
        <div className="chart-box" style={{ minHeight: '520px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '24px' }}>
            <div style={{ background: 'var(--primary-light)', color: 'var(--primary)', padding: '10px', borderRadius: '50%' }}>
              <Search size={20} />
            </div>
            <h3 style={{ margin: 0, fontSize: '1.2rem', fontWeight: 800 }}>Consulta Simulada de Buró</h3>
          </div>

          <form onSubmit={handleConsultarBuro} style={{ display: 'flex', flexDirection: 'column', gap: '16px', marginBottom: '20px' }}>
            <div className="form-group">
              <label>DNI del Cliente</label>
              <input 
                type="text" 
                maxLength="8" 
                placeholder="Ej: 45678912"
                value={dni}
                onChange={(e) => setDni(e.target.value.replace(/\D/g, ''))}
                required
                disabled={searching}
              />
            </div>

            <div style={{ display: 'flex', gap: '10px', alignItems: 'flex-start', background: 'var(--light)', padding: '12px', borderRadius: '8px' }}>
              <input 
                id="consent-check"
                type="checkbox" 
                style={{ width: 'auto', marginTop: '4px', cursor: 'pointer' }}
                checked={consentimiento}
                onChange={(e) => setConsentimiento(e.target.checked)}
                disabled={searching}
              />
              <label htmlFor="consent-check" style={{ fontSize: '0.775rem', fontWeight: 500, color: 'var(--text-secondary)', cursor: 'pointer' }}>
                Confirmo que el cliente ha firmado digitalmente el formulario de consentimiento para consulta SBS y Centrales de Riesgo.
              </label>
            </div>

            <button 
              type="submit" 
              className="btn btn-primary"
              style={{ width: '100%' }}
              disabled={searching}
            >
              {searching ? 'Consultando buró...' : 'Ejecutar Consulta SBS'}
            </button>
          </form>

          {buroResult ? (
            <div style={{ border: '1.5px solid var(--border-color)', borderRadius: '10px', overflow: 'hidden' }}>
              <div style={{ padding: '16px', background: buroResult.aptoBuro === 'apto' ? 'var(--success-light)' : buroResult.aptoBuro === 'observado' ? 'var(--warning-light)' : 'var(--danger-light)', display: 'flex', alignItems: 'center', gap: '12px' }}>
                {buroResult.aptoBuro === 'apto' ? (
                  <ShieldCheck size={28} style={{ color: 'var(--success)' }} />
                ) : (
                  <ShieldAlert size={28} style={{ color: buroResult.aptoBuro === 'observado' ? 'var(--warning)' : 'var(--danger)' }} />
                )}
                <div>
                  <h4 style={{ margin: 0, fontWeight: 700, textTransform: 'uppercase', color: 'var(--dark)' }}>
                    Resultado: {buroResult.aptoBuro === 'apto' ? 'APTO' : buroResult.aptoBuro === 'observado' ? 'APTO CON CONDICIÓN' : buroResult.aptoBuro === 'bloqueado' ? 'BLOQUEADO' : 'NO APTO'}
                  </h4>
                  <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', fontWeight: 600 }}>Clasificación SBS: {buroResult.calificacionSbs}</span>
                </div>
              </div>
              
              <div style={{ padding: '16px', fontSize: '0.85rem', display: 'flex', flexDirection: 'column', gap: '8px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--text-secondary)' }}>Deuda Total SBS:</span>
                  <strong style={{ color: 'var(--dark)' }}>S/ {buroResult.deudaTotalPen.toLocaleString('es-PE')}</strong>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--text-secondary)' }}>Mayor Deuda Bancaria:</span>
                  <strong style={{ color: 'var(--dark)' }}>S/ {buroResult.mayorDeuda.toLocaleString('es-PE')}</strong>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--text-secondary)' }}>Entidades Deudoras:</span>
                  <strong style={{ color: 'var(--dark)' }}>{buroResult.entidadesConDeuda} banco(s)</strong>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--text-secondary)' }}>Días de Mora Máximo:</span>
                  <strong style={{ color: buroResult.diasMayorMora > 0 ? 'var(--danger)' : 'var(--success)' }}>{buroResult.diasMayorMora} días</strong>
                </div>
                
                {buroResult.enListaNegra && (
                  <div style={{ marginTop: '10px' }}>
                    <p style={{ color: '#FF5252', fontWeight: 700, fontSize: '0.85rem', marginBottom: '4px' }}>
                      LISTA NEGRA — RESTRICCIÓN SBS
                    </p>
                    <p style={{ color: '#FFAB40', fontWeight: 600, fontSize: '0.8rem', lineHeight: 1.45 }}>
                      {buroResult.motivoBloqueo}. {buroResult.bloqueaFlujo ? 'La solicitud queda bloqueada y no puede continuar.' : 'Evaluar con comité.'}
                    </p>
                  </div>
                )}

                <div style={{ borderTop: '1px solid var(--border-color)', paddingTop: '10px', marginTop: '6px', fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
                  <strong>Interpretación:</strong> {buroResult.interpretacion}
                </div>
              </div>
            </div>
          ) : (
            !searching && (
              <div className="empty-state" style={{ padding: '40px 0', border: '1px dashed var(--border-color)', borderRadius: '10px' }}>
                <BadgeInfo size={32} style={{ opacity: 0.4 }} />
                <h4>Esperando Consulta</h4>
                <p>Escribe el DNI y presiona Ejecutar Consulta para simular la verificación SBS.</p>
              </div>
            )
          )}
        </div>

      </div>
    </div>
  )
}
