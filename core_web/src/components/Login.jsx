import React, { useState } from 'react'
import { supabase } from '../supabase'
import { Lock, Mail, ShieldAlert } from 'lucide-react'
import BrandLogo from './BrandLogo'

export default function Login({ onAuthSuccess }) {
  const [username, setUsername] = useState('')
  const [password, setPassword] = useState('')
  const [isLoading, setIsLoading] = useState(false)
  const [errorMsg, setErrorMsg] = useState(null)

  const handleSubmit = async (e) => {
    e.preventDefault()
    if (!username.trim() || !password.trim()) {
      setErrorMsg('Por favor ingresa tu código de asesor y contraseña.')
      return
    }

    setIsLoading(true)
    setErrorMsg(null)

    try {
      let email = username.trim()
      if (!email.includes('@')) {
        const codigoLimpio = email.toUpperCase()
        if (codigoLimpio === 'AD-2024-001') {
          email = 'admin@cajahuancayo.com.pe'
        } else {
          const cleanCode = email.toLowerCase().replace(/^oc/, '')
          email = `oc${cleanCode}@cajahuancayo.com.pe`
        }
      }

      const { data, error } = await supabase.auth.signInWithPassword({
        email,
        password,
      })

      if (error) {
        throw error
      }

      if (data?.user) {
        // Fetch advisor info to confirm roles
        const { data: asesor, error: advisorError } = await supabase
          .from('asesores_negocio')
          .select('*')
          .eq('user_id', data.user.id)
          .single()

        if (advisorError) {
          throw new Error('No se encontró información de asesor para esta cuenta.')
        }

        // Save session in localStorage
        localStorage.setItem('caja_huancayo_session', JSON.stringify({
          user: data.user,
          asesor
        }))

        onAuthSuccess(data.user, asesor)
      }
    } catch (error) {
      console.error('Login error:', error)
      setErrorMsg(error.message || 'Error al iniciar sesión. Verifique sus credenciales.')
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className="login-container">
      <div className="login-card">
        <div className="login-header">
          <BrandLogo variant="full" tone="onRed" height={58} />
          <div className="brand-subtitle" style={{ color: '#FFFFFF', opacity: 0.9 }}>Portal Web Caja Huancayo</div>
        </div>

        <div className="login-body">
          <p className="login-title-lead">Operador: código OC · Administrador (Comité): AD-2024-001</p>

          {errorMsg && (
            <div className="login-error">
              <ShieldAlert size={18} style={{ marginRight: '8px', verticalAlign: 'middle', display: 'inline' }} />
              <span>{errorMsg}</span>
            </div>
          )}

          <form onSubmit={handleSubmit}>
            <div className="form-group">
              <label htmlFor="username">Código de Empleado / Email</label>
              <div style={{ position: 'relative' }}>
                <Mail size={18} style={{ position: 'absolute', left: '16px', top: '16px', color: '#64748B' }} />
                <input
                  id="username"
                  type="text"
                  placeholder="Ej: 20240081"
                  style={{ paddingLeft: '48px' }}
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  disabled={isLoading}
                />
              </div>
              <span className="help-text">Operador → oc[código]@… · Comité → admin@cajahuancayo.com.pe</span>
            </div>

            <div className="form-group" style={{ marginBottom: '32px' }}>
              <label htmlFor="password">Contraseña</label>
              <div style={{ position: 'relative' }}>
                <Lock size={18} style={{ position: 'absolute', left: '16px', top: '16px', color: '#64748B' }} />
                <input
                  id="password"
                  type="password"
                  placeholder="••••••••"
                  style={{ paddingLeft: '48px' }}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  disabled={isLoading}
                />
              </div>
            </div>

            <button
              type="submit"
              className="btn btn-primary"
              style={{ width: '100%', padding: '14px' }}
              disabled={isLoading}
            >
              {isLoading ? 'Iniciando sesión...' : 'Ingresar al Portal'}
            </button>
          </form>
        </div>
      </div>
    </div>
  )
}
