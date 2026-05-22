import axios from 'axios'

const BASE_URL = 'http://localhost:8000'

const api = axios.create({
  baseURL: BASE_URL,
  headers: { 'Content-Type': 'application/json' },
})

// Tự động gắn token vào mọi request nếu có
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('admin_token')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

// Tự động redirect về login nếu token hết hạn (401)
api.interceptors.response.use(
  (res) => res,
  (err) => {
    if (err.response?.status === 401) {
      localStorage.removeItem('admin_token')
      localStorage.removeItem('admin_info')
      window.location.href = '/login'
    }
    return Promise.reject(err)
  }
)

export const adminLogin  = (data) => api.post('/api/v1/admin/login', data)
export const adminLogout = ()     => api.post('/api/v1/admin/logout')
export const adminMe     = ()     => api.get('/api/v1/admin/me')

export const adminGetProducts   = ()         => api.get('/api/v1/admin/products')
export const adminCreateProduct = (data)     => api.post('/api/v1/admin/products', data)
export const adminUpdateProduct = (id, data) => api.put(`/api/v1/admin/products/${id}`, data)
export const adminDeleteProduct = (id)       => api.delete(`/api/v1/admin/products/${id}`)

export const adminGetOrders = () => api.get('/api/v1/admin/orders')
export const adminUpdateOrderStatus = (orderId, status) =>
  api.put(`/api/v1/admin/orders/${orderId}/status`, { order_status: status })

export const adminGetStats = () => api.get('/api/v1/admin/stats')

export default api
