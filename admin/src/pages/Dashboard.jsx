import { useState, useEffect } from "react";
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  Tooltip,
  ResponsiveContainer,
  Cell,
} from "recharts";
import { ShoppingBag, Users, TrendingUp, Clock, Calendar } from "lucide-react";
import {
  adminGetStats,
  adminGetOrders,
  adminGetProducts,
} from "../services/api";
import { Card, StatCard, Badge, Spinner, PageHeader } from "../components/UI";

const fmt = (n) => new Intl.NumberFormat("vi-VN").format(n) + "₫";

export default function Dashboard() {
  const [stats, setStats] = useState(null);
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);
  const [startDate, setStartDate] = useState("");
  const [endDate, setEndDate] = useState("");

  useEffect(() => {
    Promise.all([adminGetStats(), adminGetOrders()])
      .then(([sRes, oRes]) => {
        setStats(sRes.data);
        setOrders(oRes.data.orders || []);
      })
      .catch(() => {})
      .finally(() => setLoading(false));
  }, []);

  if (loading) return <Spinner />;

  const recentOrders = [...orders].sort((a, b) => b.id - a.id).slice(0, 6);

  const parseOrderDate = (o) => {
    const d =
      o.created_at || o.createdAt || o.order_date || o.date || o.created;
    if (!d) return null;
    const dt = new Date(d);
    return isNaN(dt.getTime()) ? null : dt;
  };

  const filteredOrders = orders.filter((o) => {
    const od = parseOrderDate(o);
    if (!od) return true; // include orders without a parsable date
    if (startDate) {
      const s = new Date(startDate);
      if (od < s) return false;
    }
    if (endDate) {
      const e = new Date(endDate);
      e.setHours(23, 59, 59, 999);
      if (od > e) return false;
    }
    return true;
  });

  const statusCount = filteredOrders.reduce((acc, o) => {
    acc[o.order_status] = (acc[o.order_status] || 0) + 1;
    return acc;
  }, {});

  const chartData = [
    { name: "Chờ xử lý", value: statusCount.pending || 0, color: "#f59e0b" },
    { name: "Đang nấu", value: statusCount.preparing || 0, color: "#3b82f6" },
    { name: "Đang giao", value: statusCount.delivering || 0, color: "#a855f7" },
    { name: "Đã giao", value: statusCount.delivered || 0, color: "#22c55e" },
    { name: "Đã huỷ", value: statusCount.cancelled || 0, color: "#ef4444" },
  ];

  const totalRevenue = filteredOrders
    .filter((o) => o.order_status === "delivered")
    .reduce((sum, o) => sum + (o.order_amount || 0), 0);

  const totalOrders = filteredOrders.length;
  const pendingOrders = statusCount.pending || 0;

  return (
    <div className="page-enter">
      <PageHeader
        title="Dashboard"
        subtitle={`Cập nhật lúc ${new Date().toLocaleTimeString("vi-VN")}`}
      />

      {/* Stats */}
      <div
        style={{
          display: "grid",
          gridTemplateColumns: "repeat(4,1fr)",
          gap: 14,
          marginBottom: 24,
        }}
      >
        <StatCard
          label="Tổng đơn hàng"
          value={totalOrders}
          icon={<ShoppingBag size={18} />}
          color="var(--accent)"
        />
        <StatCard
          label="Đơn chờ xử lý"
          value={pendingOrders}
          icon={<Clock size={18} />}
          color="#f59e0b"
        />
        <StatCard
          label="Doanh thu (đã giao)"
          value={fmt(totalRevenue)}
          icon={<TrendingUp size={18} />}
          color="#22c55e"
        />
        <StatCard
          label="Tổng người dùng"
          value={stats?.total_users ?? "—"}
          icon={<Users size={18} />}
          color="#3b82f6"
        />
      </div>

      <div
        style={{ display: "grid", gridTemplateColumns: "1fr 1.5fr", gap: 16 }}
      >
        {/* Chart */}
        <Card style={{ padding: "20px" }}>
          <div style={{ fontWeight: 600, fontSize: 14, marginBottom: 18 }}>
            Phân bổ đơn hàng
          </div>
          <div
            style={{
              display: "flex",
              gap: 8,
              alignItems: "center",
              marginBottom: 12,
            }}
          >
            <Calendar size={16} />
            <input
              type="date"
              value={startDate}
              onChange={(e) => setStartDate(e.target.value)}
              style={{
                padding: 8,
                borderRadius: 6,
                border: "1px solid var(--border)",
                background: "transparent",
                color: "var(--text-muted)",
              }}
            />
            <span style={{ color: "var(--text-muted)", fontSize: 12 }}>—</span>
            <input
              type="date"
              value={endDate}
              onChange={(e) => setEndDate(e.target.value)}
              style={{
                padding: 8,
                borderRadius: 6,
                border: "1px solid var(--border)",
                background: "transparent",
                color: "var(--text-muted)",

              }}
            />
            {(startDate || endDate) && (
              <button
                onClick={() => {
                  setStartDate("");
                  setEndDate("");
                }}
                style={{
                  marginLeft: 8,
                  padding: "6px 10px",
                  borderRadius: 6,
                  border: "none",
                  background: "var(--accent)",
                  color: "white",
                  cursor: "pointer",
                }}
              >
                Xóa
              </button>
            )}
          </div>
          <ResponsiveContainer width="100%" height={200}>
            <BarChart data={chartData} barSize={28}>
              <XAxis
                dataKey="name"
                tick={{ fill: "#666", fontSize: 10 }}
                axisLine={false}
                tickLine={false}
              />
              <YAxis
                tick={{ fill: "#666", fontSize: 10 }}
                axisLine={false}
                tickLine={false}
              />
              <Tooltip
                contentStyle={{
                  background: "#1a1a1a",
                  border: "1px solid #2a2a2a",
                  borderRadius: 8,
                  fontSize: 12,
                }}
                labelStyle={{ color: "#f0f0f0" }}
                cursor={{ fill: "rgba(255,255,255,0.03)" }}
              />
              <Bar dataKey="value" radius={[4, 4, 0, 0]}>
                {chartData.map((entry, i) => (
                  <Cell key={i} fill={entry.color} fillOpacity={0.85} />
                ))}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        </Card>

        {/* Recent Orders */}
        <Card>
          <div
            style={{
              padding: "16px 18px 12px",
              fontWeight: 600,
              fontSize: 14,
              borderBottom: "1px solid var(--border)",
            }}
          >
            Đơn hàng gần đây
          </div>
          <div>
            {recentOrders.length === 0 ? (
              <div
                style={{
                  padding: "32px 0",
                  textAlign: "center",
                  color: "var(--text-muted)",
                }}
              >
                Chưa có đơn hàng nào
              </div>
            ) : (
              recentOrders.map((o) => (
                <div
                  key={o.id}
                  style={{
                    display: "flex",
                    alignItems: "center",
                    gap: 12,
                    padding: "10px 18px",
                    borderBottom: "1px solid var(--border)",
                    fontSize: 13,
                  }}
                >
                  <div style={{ flex: 1, minWidth: 0 }}>
                    <div style={{ fontWeight: 500, fontSize: 12 }}>#{o.id}</div>
                    <div
                      style={{
                        color: "var(--text-muted)",
                        fontSize: 11,
                        marginTop: 1,
                      }}
                    >
                      {o.delivery_address?.contact_person_name ||
                        "Khách vãng lai"}
                    </div>
                  </div>
                  <Badge status={o.order_status} />
                  <div
                    style={{
                      fontWeight: 600,
                      fontSize: 13,
                      color: "var(--accent)",
                      minWidth: 80,
                      textAlign: "right",
                    }}
                  >
                    {fmt(o.order_amount)}
                  </div>
                </div>
              ))
            )}
          </div>
        </Card>
      </div>
    </div>
  );
}
