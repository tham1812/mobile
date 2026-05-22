export function Card({ children, style = {} }) {
  return (
    <div style={{
      background: 'var(--bg-card)',
      border: '1px solid var(--border)',
      borderRadius: 'var(--radius)',
      ...style,
    }}>
      {children}
    </div>
  )
}

const BADGE_COLORS = {
  pending:    { bg: 'rgba(245,158,11,0.15)', color: '#f59e0b' },
  preparing:  { bg: 'rgba(59,130,246,0.15)', color: '#3b82f6' },
  delivering: { bg: 'rgba(168,85,247,0.15)', color: '#a855f7' },
  delivered:  { bg: 'rgba(34,197,94,0.15)',  color: '#22c55e' },
  cancelled:  { bg: 'rgba(239,68,68,0.15)',  color: '#ef4444' },
  popular:    { bg: 'rgba(255,78,0,0.15)',   color: '#ff4e00' },
  recommended:{ bg: 'rgba(59,130,246,0.15)', color: '#3b82f6' },
  default:    { bg: 'rgba(136,136,136,0.15)',color: '#888888' },
}

const BADGE_LABELS = {
  pending:    'Chờ xử lý',
  preparing:  'Đang nấu',
  delivering: 'Đang giao',
  delivered:  'Đã giao',
  cancelled:  'Đã huỷ',
  popular:    'Phổ biến',
  recommended:'Gợi ý',
}

export function Badge({ status }) {
  const key = status?.toLowerCase() || 'default'
  const { bg, color } = BADGE_COLORS[key] || BADGE_COLORS.default
  return (
    <span style={{
      background: bg, color,
      fontSize: 11, fontWeight: 600,
      padding: '3px 9px',
      borderRadius: 99,
      display: 'inline-block',
      letterSpacing: '0.2px',
    }}>
      {BADGE_LABELS[key] || status}
    </span>
  )
}

export function Btn({ children, onClick, variant = 'primary', size = 'md', disabled, style = {}, type = 'button' }) {
  const base = {
    display: 'inline-flex', alignItems: 'center', justifyContent: 'center',
    gap: 6, fontWeight: 500, borderRadius: 'var(--radius-sm)',
    transition: 'all 0.15s', cursor: disabled ? 'not-allowed' : 'pointer',
    opacity: disabled ? 0.5 : 1,
    fontSize: size === 'sm' ? 12 : 13,
    padding: size === 'sm' ? '5px 12px' : '8px 18px',
  }
  const variants = {
    primary: { background: 'var(--accent)', color: '#fff', border: 'none' },
    ghost:   { background: 'transparent', color: 'var(--text-muted)', border: '1px solid var(--border)' },
    danger:  { background: 'rgba(239,68,68,0.1)', color: '#ef4444', border: '1px solid rgba(239,68,68,0.25)' },
  }
  return (
    <button type={type} onClick={onClick} disabled={disabled} style={{ ...base, ...variants[variant], ...style }}>
      {children}
    </button>
  )
}

export function Modal({ open, onClose, title, children, width = 480 }) {
  if (!open) return null
  return (
    <div
      onClick={onClose}
      style={{
        position: 'fixed', inset: 0, zIndex: 999,
        background: 'rgba(0,0,0,0.7)',
        display: 'flex', alignItems: 'center', justifyContent: 'center',
        backdropFilter: 'blur(3px)',
      }}
    >
      <div
        onClick={e => e.stopPropagation()}
        style={{
          background: 'var(--bg-card)',
          border: '1px solid var(--border-light)',
          borderRadius: 'var(--radius)',
          width, maxWidth: '95vw',
          maxHeight: '90vh', overflow: 'auto',
          animation: 'fadeUp 0.2s ease',
        }}
      >
        <div style={{
          display: 'flex', alignItems: 'center', justifyContent: 'space-between',
          padding: '18px 22px 14px',
          borderBottom: '1px solid var(--border)',
        }}>
          <span style={{ fontWeight: 600, fontSize: 15 }}>{title}</span>
          <button onClick={onClose} style={{ color: 'var(--text-muted)', fontSize: 18, cursor: 'pointer', lineHeight: 1 }}>✕</button>
        </div>
        <div style={{ padding: '20px 22px' }}>{children}</div>
      </div>
    </div>
  )
}

export function Field({ label, children, error }) {
  return (
    <div style={{ marginBottom: 14 }}>
      <label style={{ display: 'block', fontSize: 12, color: 'var(--text-muted)', marginBottom: 5, fontWeight: 500 }}>
        {label}
      </label>
      {children}
      {error && <div style={{ color: 'var(--danger)', fontSize: 11, marginTop: 3 }}>{error}</div>}
    </div>
  )
}

export const inputStyle = {
  width: '100%', padding: '8px 12px',
  background: 'var(--bg-input)', border: '1px solid var(--border)',
  borderRadius: 'var(--radius-sm)', color: 'var(--text)',
  outline: 'none', transition: 'border-color 0.15s',
}

export function PageHeader({ title, subtitle, action }) {
  return (
    <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', marginBottom: 24 }}>
      <div>
        <h1 style={{ fontSize: 20, fontWeight: 700, letterSpacing: '-0.3px', marginBottom: 2 }}>{title}</h1>
        {subtitle && <p style={{ fontSize: 13, color: 'var(--text-muted)' }}>{subtitle}</p>}
      </div>
      {action && <div>{action}</div>}
    </div>
  )
}

export function StatCard({ label, value, icon, trend, color = 'var(--accent)' }) {
  return (
    <Card style={{ padding: '18px 20px' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
        <div>
          <div style={{ fontSize: 12, color: 'var(--text-muted)', marginBottom: 6, fontWeight: 500 }}>{label}</div>
          <div style={{ fontSize: 24, fontWeight: 700, letterSpacing: '-0.5px' }}>{value}</div>
          {trend && <div style={{ fontSize: 11, color: 'var(--success)', marginTop: 4 }}>{trend}</div>}
        </div>
        <div style={{
          width: 36, height: 36, borderRadius: 8,
          background: `${color}1a`,
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          color,
        }}>
          {icon}
        </div>
      </div>
    </Card>
  )
}

export function Empty({ message = 'Không có dữ liệu' }) {
  return (
    <div style={{ textAlign: 'center', padding: '48px 0', color: 'var(--text-muted)' }}>
      <div style={{ fontSize: 32, marginBottom: 8 }}>🍽️</div>
      <div>{message}</div>
    </div>
  )
}

export function Spinner() {
  return (
    <div style={{ display: 'flex', justifyContent: 'center', padding: '48px 0' }}>
      <div style={{
        width: 28, height: 28,
        border: '2px solid var(--border)',
        borderTopColor: 'var(--accent)',
        borderRadius: '50%',
        animation: 'spin 0.7s linear infinite',
      }} />
      <style>{`@keyframes spin { to { transform: rotate(360deg) } }`}</style>
    </div>
  )
}
