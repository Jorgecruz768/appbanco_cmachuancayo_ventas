import React, { useState } from 'react'
import { supabase } from '../supabase'
import { FilePlus, User, Briefcase, DollarSign, Send, Save } from 'lucide-react'

const TIPOS_NEGOCIO = ['Comercio', 'Servicios', 'Producción', 'Gastronomía', 'Transporte', 'Otro']
const GARANTIAS = ['sin_garantia', 'prendaria', 'hipotecaria', 'personal']

function calcularCuota(monto, plazo, tea) {
  if (monto <= 0 || plazo <= 0) return 0
  const tasaMensual = Math.pow(1 + tea / 100, 1 / 12) - 1
  const factor = Math.pow(1 + tasaMensual, plazo)
  return (monto * tasaMensual * factor) / (factor - 1)
}

export default function NuevaSolicitud({ user, asesor, onCancel, onSuccess }) {
  const [saving, setSaving] = useState(false)
  const [errorMsg, setErrorMsg] = useState(null)
  const [successMsg, setSuccessMsg] = useState(null)

  const [form, setForm] = useState({
    nombres: '',
    apellidos: '',
    documento: '',
    telefono: '',
    email: '',
    direccion: '',
    nombreNegocio: '',
    tipoNegocio: TIPOS_NEGOCIO[0],
    antiguedadMeses: 12,
    ingresos: 3000,
    gastos: 1200,
    patrimonio: 5000,
    monto: 5000,
    plazo: 12,
    tea: 42,
    garantia: 'sin_garantia',
    destino: 'Capital de trabajo',
    enviarComite: false,
    prioridad: 'normal',
  })

  const update = (field, value) => setForm(prev => ({ ...prev, [field]: value }))

  const cuota = calcularCuota(form.monto, form.plazo, form.tea)

  const handleSubmit = async (e) => {
    e.preventDefault()
    if (form.documento.length !== 8) {
      setErrorMsg('El DNI debe tener 8 dígitos.')
      return
    }

    setSaving(true)
    setErrorMsg(null)
    setSuccessMsg(null)

    try {
      let clienteId = null

      const { data: clienteExistente } = await supabase
        .from('clientes')
        .select('id')
        .eq('numero_documento', form.documento)
        .maybeSingle()

      if (clienteExistente) {
        clienteId = clienteExistente.id
        await supabase.from('clientes').update({
          nombres: form.nombres,
          apellidos: form.apellidos,
          telefono: form.telefono,
          email: form.email || null,
          direccion: form.direccion,
          tipo_negocio: form.tipoNegocio,
          nombre_negocio: form.nombreNegocio,
          antiguedad_negocio_meses: form.antiguedadMeses,
          ingresos_estimados: form.ingresos,
        }).eq('id', clienteId)
      } else {
        const { data: nuevoCliente, error: clienteError } = await supabase
          .from('clientes')
          .insert({
            numero_documento: form.documento,
            tipo_documento: 'DNI',
            nombres: form.nombres,
            apellidos: form.apellidos,
            telefono: form.telefono,
            email: form.email || null,
            direccion: form.direccion,
            tipo_negocio: form.tipoNegocio,
            nombre_negocio: form.nombreNegocio,
            antiguedad_negocio_meses: form.antiguedadMeses,
            ingresos_estimados: form.ingresos,
          })
          .select('id')
          .single()

        if (clienteError) throw clienteError
        clienteId = nuevoCliente.id
      }

      const timestamp = Date.now()
      const numeroExpediente = `EXP-${timestamp.toString().slice(-8)}`

      const payload = {
        numero_expediente: numeroExpediente,
        asesor_id: asesor.id,
        agencia_id: asesor.agencia_id || 1,
        cliente_id: clienteId,
        tipo_negocio: form.tipoNegocio,
        nombre_negocio: form.nombreNegocio,
        antiguedad_negocio_meses: form.antiguedadMeses,
        ingresos_estimados: form.ingresos,
        gastos_mensuales: form.gastos,
        patrimonio_estimado: form.patrimonio,
        monto_solicitado: form.monto,
        plazo_meses: form.plazo,
        moneda: 'PEN',
        tipo_cuota: 'mensual',
        garantia: form.garantia,
        destino_credito: form.destino,
        cuota_estimada: Math.round(cuota * 100) / 100,
        tea_referencial: form.tea,
        estado: form.enviarComite ? 'recibido_comite' : 'borrador',
        prioridad_etiqueta: form.prioridad,
      }

      const { data: solicitud, error: solError } = await supabase
        .from('solicitudes_credito')
        .insert(payload)
        .select('id, numero_expediente, estado')
        .single()

      if (solError) throw solError

      setSuccessMsg(
        form.enviarComite
          ? `Solicitud ${solicitud.numero_expediente} enviada al comité correctamente.`
          : `Solicitud ${solicitud.numero_expediente} guardada como borrador.`
      )

      setTimeout(() => {
        if (onSuccess) onSuccess(solicitud)
      }, 1500)
    } catch (err) {
      console.error('Error creating solicitud:', err)
      setErrorMsg(err.message || 'No se pudo registrar la solicitud. Intente nuevamente.')
    } finally {
      setSaving(false)
    }
  }

  return (
    <div>
      <div style={{ marginBottom: '24px', display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: '12px' }}>
        <div>
          <h2 style={{ fontSize: '1.5rem', fontWeight: 800, color: 'var(--dark)', marginBottom: '6px' }}>
            Nueva solicitud de crédito
          </h2>
          <p style={{ color: 'var(--text-secondary)', maxWidth: '640px' }}>
            Registre los datos del cliente y la propuesta comercial. La solicitud quedará guardada en el sistema
            y podrá completar buró y documentos desde la app móvil o continuar su seguimiento aquí.
          </p>
        </div>
        {onCancel && (
          <button type="button" className="btn btn-secondary" onClick={onCancel}>
            Volver al inicio
          </button>
        )}
      </div>

      {errorMsg && (
        <div style={{ background: 'var(--danger-light)', color: 'var(--danger)', padding: '12px 16px', borderRadius: '8px', marginBottom: '16px', fontWeight: 600 }}>
          {errorMsg}
        </div>
      )}
      {successMsg && (
        <div style={{ background: 'var(--success-light)', color: 'var(--success)', padding: '12px 16px', borderRadius: '8px', marginBottom: '16px', fontWeight: 600 }}>
          {successMsg}
        </div>
      )}

      <form onSubmit={handleSubmit}>
        <div className="chart-box" style={{ marginBottom: '20px' }}>
          <h3 className="section-form-title">Prioridad del expediente</h3>
          <div style={{ display: 'flex', gap: '10px', flexWrap: 'wrap' }}>
            {['normal', 'media', 'alta'].map((p) => (
              <button
                key={p}
                type="button"
                className={`btn ${form.prioridad === p ? 'btn-primary' : 'btn-secondary'}`}
                onClick={() => update('prioridad', p)}
                style={{ textTransform: 'capitalize' }}
              >
                {p}
              </button>
            ))}
          </div>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))', gap: '24px' }}>
          <div className="chart-box">
            <h3 className="section-form-title"><User size={18} /> Datos del solicitante</h3>
            <div className="form-row">
              <div className="form-group">
                <label>Nombres *</label>
                <input value={form.nombres} onChange={(e) => update('nombres', e.target.value)} required />
              </div>
              <div className="form-group">
                <label>Apellidos *</label>
                <input value={form.apellidos} onChange={(e) => update('apellidos', e.target.value)} required />
              </div>
            </div>
            <div className="form-row">
              <div className="form-group">
                <label>DNI *</label>
                <input maxLength={8} value={form.documento} onChange={(e) => update('documento', e.target.value.replace(/\D/g, ''))} required />
              </div>
              <div className="form-group">
                <label>Teléfono</label>
                <input value={form.telefono} onChange={(e) => update('telefono', e.target.value)} />
              </div>
            </div>
            <div className="form-group">
              <label>Dirección</label>
              <input value={form.direccion} onChange={(e) => update('direccion', e.target.value)} />
            </div>
          </div>

          <div className="chart-box">
            <h3 className="section-form-title"><Briefcase size={18} /> Datos del negocio</h3>
            <div className="form-group">
              <label>Nombre del negocio *</label>
              <input value={form.nombreNegocio} onChange={(e) => update('nombreNegocio', e.target.value)} required />
            </div>
            <div className="form-row">
              <div className="form-group">
                <label>Tipo de negocio</label>
                <select value={form.tipoNegocio} onChange={(e) => update('tipoNegocio', e.target.value)}>
                  {TIPOS_NEGOCIO.map(t => <option key={t} value={t}>{t}</option>)}
                </select>
              </div>
              <div className="form-group">
                <label>Antigüedad (meses)</label>
                <input type="number" min={0} value={form.antiguedadMeses} onChange={(e) => update('antiguedadMeses', Number(e.target.value))} />
              </div>
            </div>
            <div className="form-row">
              <div className="form-group">
                <label>Ingresos mensuales (S/)</label>
                <input type="number" min={0} value={form.ingresos} onChange={(e) => update('ingresos', Number(e.target.value))} />
              </div>
              <div className="form-group">
                <label>Gastos mensuales (S/)</label>
                <input type="number" min={0} value={form.gastos} onChange={(e) => update('gastos', Number(e.target.value))} />
              </div>
            </div>
          </div>

          <div className="chart-box" style={{ gridColumn: '1 / -1' }}>
            <h3 className="section-form-title"><DollarSign size={18} /> Condiciones del crédito</h3>
            <div className="form-row">
              <div className="form-group">
                <label>Monto solicitado (S/) *</label>
                <input type="number" min={500} value={form.monto} onChange={(e) => update('monto', Number(e.target.value))} required />
              </div>
              <div className="form-group">
                <label>Plazo (meses)</label>
                <select value={form.plazo} onChange={(e) => update('plazo', Number(e.target.value))}>
                  {[3, 6, 12, 18, 24, 36].map(p => <option key={p} value={p}>{p} meses</option>)}
                </select>
              </div>
              <div className="form-group">
                <label>TEA referencial (%)</label>
                <input type="number" step="0.1" value={form.tea} onChange={(e) => update('tea', Number(e.target.value))} />
              </div>
            </div>
            <div className="form-row">
              <div className="form-group">
                <label>Garantía</label>
                <select value={form.garantia} onChange={(e) => update('garantia', e.target.value)}>
                  {GARANTIAS.map(g => <option key={g} value={g}>{g.replace('_', ' ')}</option>)}
                </select>
              </div>
              <div className="form-group">
                <label>Destino del crédito</label>
                <input value={form.destino} onChange={(e) => update('destino', e.target.value)} />
              </div>
              <div className="form-group">
                <label>Cuota estimada</label>
                <input readOnly value={`S/ ${cuota.toLocaleString('es-PE', { minimumFractionDigits: 2 })}`} style={{ background: 'var(--light)', fontWeight: 700 }} />
              </div>
            </div>

            <label style={{ display: 'flex', gap: '10px', alignItems: 'flex-start', marginTop: '12px', cursor: 'pointer', fontSize: '0.85rem', color: 'var(--text-secondary)' }}>
              <input
                type="checkbox"
                checked={form.enviarComite}
                onChange={(e) => update('enviarComite', e.target.checked)}
                style={{ width: 'auto', marginTop: '3px' }}
              />
              Enviar directamente al comité de revisión (si aún no completó buró y documentos, puede hacerlo después desde la app móvil).
            </label>
          </div>
        </div>

        <div style={{ display: 'flex', gap: '12px', marginTop: '24px', justifyContent: 'flex-end' }}>
          {onCancel && (
            <button type="button" className="btn btn-secondary" onClick={onCancel} disabled={saving}>
              Cancelar
            </button>
          )}
          <button type="submit" className="btn btn-primary" disabled={saving || !!successMsg} style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            {form.enviarComite ? <Send size={18} /> : <Save size={18} />}
            {saving ? 'Guardando...' : form.enviarComite ? 'Registrar y enviar al comité' : 'Guardar solicitud'}
          </button>
        </div>
      </form>
    </div>
  )
}
