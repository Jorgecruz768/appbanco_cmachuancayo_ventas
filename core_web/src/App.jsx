import React, { useState, useEffect } from 'react'
import { supabase } from './supabase'
import Login from './components/Login'
import Dashboard from './components/Dashboard'
import Cartera from './components/Cartera'
import Clientes from './components/Clientes'
import Solicitudes from './components/Solicitudes'
import Evaluacion from './components/Evaluacion'
import Cobranza from './components/Cobranza'
import Reportes from './components/Reportes'
import NuevaSolicitud from './components/NuevaSolicitud'
import ComitePortal from './components/ComitePortal'
import BrandLogo from './components/BrandLogo'

import {
  Home,
  Briefcase,
  Users,
  FileText,
  Calculator,
  AlertTriangle,
  BarChart3,
  LogOut,
  ChevronDown,
  Clock
} from 'lucide-react'

export default function App() {
  const [user, setUser] = useState(null)
  const [asesor, setAsesor] = useState(null)
  const [activeTab, setActiveTab] = useState('Inicio')
  const [checkingSession, setCheckingSession] = useState(true)
  const [currentTime, setCurrentTime] = useState(new Date())
  const [showUserMenu, setShowUserMenu] = useState(false)

  useEffect(() => {
    const savedSession = localStorage.getItem('caja_huancayo_session')
    if (savedSession) {
      try {
        const { user: savedUser, asesor: savedAsesor } = JSON.parse(savedSession)
        setUser(savedUser)
        setAsesor(savedAsesor)
      } catch (e) {
        console.error('Error loading session from localStorage:', e)
        localStorage.removeItem('caja_huancayo_session')
      }
    }
    setCheckingSession(false)

    const { data: { subscription } } = supabase.auth.onAuthStateChange(async (event, session) => {
      if (event === 'SIGNED_IN' && session?.user) {
        if (!user) {
          try {
            const { data: aInfo } = await supabase
              .from('asesores_negocio')
              .select('*')
              .eq('user_id', session.user.id)
              .single()

            if (aInfo) {
              setUser(session.user)
              setAsesor(aInfo)
              localStorage.setItem('caja_huancayo_session', JSON.stringify({
                user: session.user,
                asesor: aInfo
              }))
            }
          } catch (e) {
            console.error('Error fetching advisor in auth change:', e)
          }
        }
      } else if (event === 'SIGNED_OUT') {
        setUser(null)
        setAsesor(null)
        localStorage.removeItem('caja_huancayo_session')
      }
    })

    return () => subscription.unsubscribe()
  }, [])

  useEffect(() => {
    const timer = setInterval(() => setCurrentTime(new Date()), 1000)
    return () => clearInterval(timer)
  }, [])

  const handleAuthSuccess = (authUser, authAsesor) => {
    setUser(authUser)
    setAsesor(authAsesor)
  }

  const handleLogout = async () => {
    await supabase.auth.signOut()
    setUser(null)
    setAsesor(null)
    localStorage.removeItem('caja_huancayo_session')
    setShowUserMenu(false)
  }

  if (checkingSession) {
    return (
      <div className="loading-screen">
        <p>Cargando portal...</p>
      </div>
    )
  }

  if (!user || !asesor) {
    return <Login onAuthSuccess={handleAuthSuccess} />
  }

  // Portal exclusivo del comité — solo administradores
  if (asesor.perfil === 'administrador') {
    return <ComitePortal user={user} asesor={asesor} onLogout={handleLogout} />
  }

  const perfilLabel = asesor.perfil === 'jefe_unidad'
    ? 'Jefe de Unidad'
    : asesor.perfil === 'administrador'
      ? 'Administrador'
      : 'Operador'

  const navItems = [
    { name: 'Inicio', icon: <Home size={17} /> },
    { name: 'Cartera', icon: <Briefcase size={17} /> },
    { name: 'Solicitudes', icon: <FileText size={17} /> },
    { name: 'Evaluacion', displayName: 'Evaluación', icon: <Calculator size={17} /> },
    { name: 'Cobranza', icon: <AlertTriangle size={17} /> },
    { name: 'Reportes', icon: <BarChart3 size={17} /> },
  ]

  const renderContent = () => {
    switch (activeTab) {
      case 'Inicio':
        return <Dashboard user={user} asesor={asesor} setActiveTab={setActiveTab} />
      case 'Cartera':
        return <Cartera user={user} asesor={asesor} />
      case 'Clientes':
        return <Clientes user={user} asesor={asesor} />
      case 'Solicitudes':
        return <Solicitudes user={user} asesor={asesor} onNuevaSolicitud={() => setActiveTab('NuevaSolicitud')} />
      case 'Evaluacion':
        return <Evaluacion user={user} asesor={asesor} />
      case 'Cobranza':
        return <Cobranza user={user} asesor={asesor} />
      case 'Reportes':
        return <Reportes user={user} asesor={asesor} />
      case 'NuevaSolicitud':
        return (
          <NuevaSolicitud
            user={user}
            asesor={asesor}
            onCancel={() => setActiveTab('Inicio')}
            onSuccess={() => setActiveTab('Solicitudes')}
          />
        )
      default:
        return <Dashboard user={user} asesor={asesor} setActiveTab={setActiveTab} />
    }
  }

  const pageTitle = activeTab === 'NuevaSolicitud'
    ? 'Nueva solicitud'
    : navItems.find(i => i.name === activeTab)?.displayName || activeTab

  const formattedTime = currentTime.toLocaleTimeString('es-PE', { hour: '2-digit', minute: '2-digit', second: '2-digit' })

  return (
    <div className="app-container app-layout-top">
      <header className="app-top-header">
        <div className="header-brand-row">
          <BrandLogo variant="full" tone="onDark" height={42} />
          <div className="brand-tagline">Core Financiero</div>
        </div>

        <div className="header-user-row">
          <div className="header-clock">
            <Clock size={15} />
            <span>{formattedTime}</span>
          </div>
          <div className="header-user-menu">
            <button className="header-user-btn" onClick={() => setShowUserMenu(v => !v)}>
              <div className="avatar-circle avatar-sm">
                {asesor.nombres.charAt(0)}{asesor.apellidos.charAt(0)}
              </div>
              <div className="header-user-text">
                <strong>{asesor.nombres} {asesor.apellidos}</strong>
                <span>{perfilLabel}</span>
              </div>
              <ChevronDown size={16} />
            </button>
            {showUserMenu && (
              <div className="header-user-dropdown">
                <button onClick={() => { setActiveTab('Clientes'); setShowUserMenu(false) }}>
                  <Users size={16} /> Ver clientes
                </button>
                <button onClick={handleLogout} className="logout-item">
                  <LogOut size={16} /> Cerrar sesión
                </button>
              </div>
            )}
          </div>
        </div>
      </header>

      <nav className="top-nav">
        {navItems.map((item) => (
          <button
            key={item.name}
            type="button"
            className={`top-nav-link ${activeTab === item.name || (activeTab === 'NuevaSolicitud' && item.name === 'Solicitudes') ? 'active' : ''}`}
            onClick={() => setActiveTab(item.name)}
          >
            {item.icon}
            <span>{item.displayName || item.name}</span>
          </button>
        ))}
      </nav>

      <main className="content-body content-body-top">
        {activeTab !== 'Inicio' && activeTab !== 'NuevaSolicitud' && (
          <div className="page-title-bar">
            <h1>{pageTitle}</h1>
            <span className="agency-badge">Agencia #{asesor.agencia_id || 'Principal'}</span>
          </div>
        )}
        {renderContent()}
      </main>
    </div>
  )
}
