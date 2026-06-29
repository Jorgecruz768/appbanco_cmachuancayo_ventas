import { createClient } from '@supabase/supabase-js'

// Usar variables de entorno de Vite si existen, sino usar valores directos
const supabaseUrl = import.meta.env.VITE_SUPABASE_URL || 'https://zjshfbpwbokbzkqbaohz.supabase.co'
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY || 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inpqc2hmYnB3Ym9rYnprcWJhb2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODA1MjI1MjgsImV4cCI6MjA5NjA5ODUyOH0.aqYHQXObNdNIpekNeZjFHoBARXAnx_MSM_HuZ80qT7g'

// Validar que las credenciales estén disponibles
if (!supabaseUrl || !supabaseAnonKey) {
  console.warn('⚠️ ADVERTENCIA: Credenciales de Supabase no configuradas correctamente')
  console.warn('Por favor, configura VITE_SUPABASE_URL y VITE_SUPABASE_ANON_KEY en .env')
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey)
