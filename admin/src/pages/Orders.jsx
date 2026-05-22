import { useState, useEffect } from 'react'
import { RefreshCw, ChevronDown, Search } from 'lucide-react'
import toast from 'react-hot-toast'
import { adminGetOrders, adminUpdateOrderStatus } from '../services/api'
import { Card, Btn, Modal, Badge, Spinner, Empty, PageHeader } from '../components/UI'

const fmt = (n) => new Intl.NumberFormat('vi-VN').format(n) + '₫'

const STATUS_FLOW = [
  { value: 'pending',    label: 'Chờ xử lý' },
  { value: 'preparing',  label: 'Đang nấu' },
  { value: 'delivering', label: 'Đang giao' },
  { value: 'delivered',  label: 'Đã giao' },
  { value: 'cancelled',  label: 'Đã huỷ' },
]

const FILTER_TABS = [
  { value: 'all',       label: 'Tất cả' },
  { value: 'pending',   label: 'Chờ xử lý' },
  { value: 'preparing', label: 'Đang nấu' },
  { value: 'delivering',label: 'Đang giao' },
  { value: 'delivered', label: 'Đã giao' },
  { value: 'cancelled', label: 'Đã huỷ' },
]

export default function Orders() {
  const [orders, setOrders]   = useState([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter]   = useState('all')
  const [search, setSearch]   = useState('')
  const [detail, setDetail]   = useState(null)
  const [updatingId, setUpdatingId] = useState(null)

  const load = () => {
    setLoading(true)
    adminGetOrders()
      .then(r => {
        const raw = r.data.orders || []
        setOrders(raw.sort((a, b) => b.id - a.id))
      })
      .catch(() => toast.error('Không tải được đơn hàng'))
      .finally(() => setLoading(false))
  }

  useEffect(() => { load() }, [])

  const filtered = orders.filter(o => {
    const matchStatus = filter === 'all' || o.order_status === filter
    const matchSearch = !search ||
      String(o.id).includes(search) ||
      (o.delivery_address?.contact_person_name || '').toLowerCase().includes(search.toLowerCase())
    return matchStatus && matchSearch
  })

  const handleUpdateStatus = async (orderId, status) => {
    setUpdatingId(orderId)
    try {
      await adminUpdateOrderStatus(orderId, status)
      toast.success('Cập nhật trạng thái thành công')
      setOrders(prev => prev.map(o => o.id === orderId ? { ...o, order_status: status } : o))
      if (detail?.id === orderId) setDetail(d => ({ ...d, order_status: status }))
    } catch {
      toast.error('Cập nhật thất bại')
    } finally {
      setUpdatingId(null)
    }
  }

  const counts = orders.reduce((acc, o) => {
    acc[o.order_status] = (acc[o.order_status] || 0) + 1
    return acc
  }, {})

  return (
    <div className="page-enter">
      <PageHeader
        title="Quản lý đơn hàng"
        subtitle={`${orders.length} đơn hàng · ${counts.pending || 0} chờ xử lý`}
        action={
          <Btn variant="ghost" onClick={load}>
            <RefreshCw size={13} /> Làm mới
          </Btn>
        }
      />

      {/* Filter tabs */}
      <div style={{ display: 'flex', gap: 4, marginBottom: 16, flexWrap: 'wrap' }}>
        {FILTER_TABS.map(t => (
          <button
            key={t.value}
            onClick={() => setFilter(t.value)}
            style={{
              padding: '5px 14px',
              borderRadius: 99,
              fontSize: 12, fontWeight: filter === t.value ? 600 : 400,
              background: filter === t.value ? 'var(--accent)' : 'var(--bg-card)',
              color: filter === t.value ? '#fff' : 'var(--text-muted)',
              border: filter === t.value ? 'none' : '1px solid var(--border)',
              cursor: 'pointer', transition: 'all 0.15s',
            }}
          >
            {t.label}
            {t.value !== 'all' && counts[t.value]
              ? ` (${counts[t.value]})`
              : t.value === 'all' ? ` (${orders.length})` : ''}
          </button>
        ))}
      </div>

      {/* Search */}
      <div style={{ position: 'relative', marginBottom: 16, maxWidth: 300 }}>
        <Search size={14} style={{ position: 'absolute', left: 10, top: '50%', transform: 'translateY(-50%)', color: 'var(--text-dim)' }} />
        <input
          value={search}
          onChange={e => setSearch(e.target.value)}
          placeholder="Tìm theo ID hoặc tên..."
          style={{
            width: '100%', padding: '7px 12px 7px 32px',
            background: 'var(--bg-input)', border: '1px solid var(--border)',
            borderRadius: 6, color: 'var(--text)', outline: 'none',
          }}
        />
      </div>

      {/* Table */}
      <Card>
        {loading ? <Spinner /> : filtered.length === 0 ? <Empty message="Không có đơn hàng nào" /> : (
          <table style={{ width: '100%', borderCollapse: 'collapse' }}>
            <thead>
              <tr style={{ borderBottom: '1px solid var(--border)' }}>
                {['Mã đơn', 'Khách hàng', 'Số món', 'Tổng tiền', 'Trạng thái', 'Thời gian', 'Thao tác'].map(h => (
                  <th key={h} style={{
                    padding: '11px 14px', textAlign: 'left',
                    fontSize: 11, fontWeight: 600,
                    color: 'var(--text-muted)', textTransform: 'uppercase', letterSpacing: '0.5px',
                  }}>{h}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {filtered.map((o, i) => (
                <tr
                  key={o.id}
                  style={{ borderBottom: i < filtered.length - 1 ? '1px solid var(--border)' : 'none' }}
                  onMouseEnter={e => e.currentTarget.style.background = 'var(--bg-hover)'}
                  onMouseLeave={e => e.currentTarget.style.background = 'transparent'}
                >
                  <td style={{ padding: '12px 14px' }}>
                    <span style={{ fontFamily: 'monospace', fontSize: 12, color: 'var(--text-muted)' }}>
                      #{String(o.id).slice(-6)}
                    </span>
                  </td>
                  <td style={{ padding: '12px 14px' }}>
                    <div style={{ fontSize: 13, fontWeight: 500 }}>
                      {o.delivery_address?.contact_person_name || 'Khách vãng lai'}
                    </div>
                    <div style={{ fontSize: 11, color: 'var(--text-muted)' }}>
                      {o.delivery_address?.contact_person_number || ''}
                    </div>
                  </td>
                  <td style={{ padding: '12px 14px', color: 'var(--text-muted)', fontSize: 13 }}>
                    {o.details_count || (o.cart?.length ?? 0)} món
                  </td>
                  <td style={{ padding: '12px 14px', fontWeight: 600, color: 'var(--accent)', fontSize: 13 }}>
                    {fmt(o.order_amount)}
                  </td>
                  <td style={{ padding: '12px 14px' }}>
                    <Badge status={o.order_status} />
                  </td>
                  <td style={{ padding: '12px 14px', fontSize: 11, color: 'var(--text-muted)' }}>
                    {o.created_at ? new Date(o.created_at).toLocaleString('vi-VN') : '—'}
                  </td>
                  <td style={{ padding: '12px 14px' }}>
                    <div style={{ display: 'flex', gap: 6 }}>
                      <Btn variant="ghost" size="sm" onClick={() => setDetail(o)}>
                        Chi tiết
                      </Btn>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </Card>

      {/* Detail Modal */}
      {detail && (
        <div
          onClick={() => setDetail(null)}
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
              background: 'var(--bg-card)', border: '1px solid var(--border-light)',
              borderRadius: 12, width: 520, maxWidth: '95vw',
              maxHeight: '90vh', overflow: 'auto',
              animation: 'fadeUp 0.2s ease',
            }}
          >
            {/* Header */}
            <div style={{
              display: 'flex', justifyContent: 'space-between', alignItems: 'center',
              padding: '16px 20px', borderBottom: '1px solid var(--border)',
            }}>
              <div>
                <div style={{ fontWeight: 700, fontSize: 15 }}>Đơn #{String(detail.id).slice(-6)}</div>
                <div style={{ fontSize: 11, color: 'var(--text-muted)', marginTop: 2 }}>{detail.created_at}</div>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                <Badge status={detail.order_status} />
                <button onClick={() => setDetail(null)} style={{ color: 'var(--text-muted)', fontSize: 18, cursor: 'pointer' }}>✕</button>
              </div>
            </div>

            <div style={{ padding: '18px 20px' }}>
              {/* Customer info */}
              <Section title="Thông tin giao hàng">
                <Row label="Người nhận" value={detail.delivery_address?.contact_person_name || '—'} />
                <Row label="SĐT" value={detail.delivery_address?.contact_person_number || '—'} />
                <Row label="Địa chỉ" value={detail.delivery_address?.address || '—'} />
                {detail.order_note && <Row label="Ghi chú" value={detail.order_note} />}
              </Section>

              {/* Cart items */}
              {detail.cart?.length > 0 && (
                <Section title="Món đã đặt">
                  {detail.cart.map((item, i) => (
                    <div key={i} style={{
                      display: 'flex', justifyContent: 'space-between',
                      padding: '6px 0', borderBottom: '1px solid var(--border)',
                      fontSize: 13,
                    }}>
                      <span>{item.name || item.food_name || `Món ${i + 1}`}
                        {item.quantity > 1 && <span style={{ color: 'var(--text-muted)' }}> x{item.quantity}</span>}
                      </span>
                      <span style={{ color: 'var(--accent)', fontWeight: 500 }}>
                        {item.price ? fmt(item.price * (item.quantity || 1)) : '—'}
                      </span>
                    </div>
                  ))}
                  <div style={{ display: 'flex', justifyContent: 'space-between', paddingTop: 10, fontWeight: 700, fontSize: 14 }}>
                    <span>Tổng cộng</span>
                    <span style={{ color: 'var(--accent)' }}>{fmt(detail.order_amount)}</span>
                  </div>
                </Section>
              )}

              {/* Update status */}
              <Section title="Cập nhật trạng thái">
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, marginTop: 4 }}>
                  {STATUS_FLOW.map(s => (
                    <button
                      key={s.value}
                      onClick={() => handleUpdateStatus(detail.id, s.value)}
                      disabled={updatingId === detail.id || detail.order_status === s.value}
                      style={{
                        padding: '6px 14px', borderRadius: 6, fontSize: 12, fontWeight: 500,
                        cursor: detail.order_status === s.value ? 'default' : 'pointer',
                        border: '1px solid var(--border)',
                        background: detail.order_status === s.value ? 'var(--accent)' : 'var(--bg-input)',
                        color: detail.order_status === s.value ? '#fff' : 'var(--text-muted)',
                        opacity: updatingId === detail.id ? 0.5 : 1,
                        transition: 'all 0.15s',
                      }}
                    >
                      {s.label}
                    </button>
                  ))}
                </div>
              </Section>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

function Section({ title, children }) {
  return (
    <div style={{ marginBottom: 20 }}>
      <div style={{ fontSize: 11, fontWeight: 600, color: 'var(--text-muted)', letterSpacing: '0.6px', textTransform: 'uppercase', marginBottom: 10 }}>
        {title}
      </div>
      {children}
    </div>
  )
}

function Row({ label, value }) {
  return (
    <div style={{ display: 'flex', gap: 12, padding: '5px 0', fontSize: 13 }}>
      <span style={{ color: 'var(--text-muted)', width: 100, flexShrink: 0 }}>{label}</span>
      <span style={{ color: 'var(--text)' }}>{value}</span>
    </div>
  )
}
