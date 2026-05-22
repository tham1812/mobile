import { createContext, useContext, useState, useEffect } from 'react'
import { adminLogin, adminLogout, adminMe } from '../services/api'

const AuthContext = createContext(null)

export function AuthProvider({ children }) {
  const [admin, setAdmin]     = useState(null)
  const [loading, setLoading] = useState(true)  

  useEffect(() => {
    const token = localStorage.getItem('admin_token')
    if (!token) {
      setLoading(false)
      return
    }
    adminMe()
      .then(r => setAdmin(r.data))
      .catch(() => {
        localStorage.removeItem('admin_token')
        localStorage.removeItem('admin_info')
      })
      .finally(() => setLoading(false))
  }, [])

  const login = async (username, password) => {
    const res = await adminLogin({ username, password })
    const { token, admin: adminInfo } = res.data
    localStorage.setItem('admin_token', token)
    localStorage.setItem('admin_info', JSON.stringify(adminInfo))
    setAdmin(adminInfo)
    return adminInfo
  }

  const logout = async () => {
    try { await adminLogout() } catch (_) {}
    localStorage.removeItem('admin_token')
    localStorage.removeItem('admin_info')
    setAdmin(null)
  }

  return (
    <AuthContext.Provider value={{ admin, loading, login, logout }}>
      {children}
    </AuthContext.Provider>
  )
}

export const useAuth = () => useContext(AuthContext)
