import { useState, useEffect } from "react";
import { Plus, Pencil, Trash2, Search, Image } from "lucide-react";
import toast from "react-hot-toast";
import {
  adminGetProducts,
  adminCreateProduct,
  adminUpdateProduct,
  adminDeleteProduct,
} from "../services/api";
import {
  Card,
  Btn,
  Modal,
  Field,
  inputStyle,
  PageHeader,
  Badge,
  Spinner,
  Empty,
} from "../components/UI";

const BASE_URL = "http://localhost:8000";

const EMPTY_FORM = {
  name: "",
  description: "",
  price: "",
  stars: 5,
  img: "",
  location: "Hà Nội",
  type_id: 1,
};

const TYPE_OPTS = [
  { value: 1, label: "Phổ biến" },
  { value: 2, label: "Gợi ý" },
];

export default function Products() {
  const [products, setProducts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState("");
  const [modal, setModal] = useState(null); 
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState(EMPTY_FORM);
  const [saving, setSaving] = useState(false);
  const [deleteId, setDeleteId] = useState(null);

  const load = () => {
    setLoading(true);
    adminGetProducts()
      .then((r) => setProducts(r.data.products || []))
      .catch(() => toast.error("Không tải được danh sách món"))
      .finally(() => setLoading(false));
  };

  useEffect(() => {
    load();
  }, []);

  const filtered = products.filter((p) =>
    p.name.toLowerCase().includes(search.toLowerCase()),
  );

  const openAdd = () => {
    setForm(EMPTY_FORM);
    setEditing(null);
    setModal("form");
  };

  const openEdit = (p) => {
    setForm({
      name: p.name,
      description: p.description,
      price: p.price,
      stars: p.stars,
      img: p.img,
      location: p.location,
      type_id: p.type_id,
    });
    setEditing(p);
    setModal("form");
  };

  const handleSave = async () => {
    if (!form.name || !form.price)
      return toast.error("Vui lòng nhập tên và giá");
    setSaving(true);
    try {
      const payload = {
        ...form,
        price: Number(form.price),
        stars: Number(form.stars),
      };
      if (editing) {
        await adminUpdateProduct(editing.id, payload);
        toast.success("Đã cập nhật món ăn");
      } else {
        await adminCreateProduct(payload);
        toast.success("Đã thêm món ăn mới");
      }
      setModal(null);
      load();
    } catch {
      toast.error("Có lỗi xảy ra, thử lại");
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async (id) => {
    try {
      const item = products.find((p) => p.id === id);
      await adminDeleteProduct(id);
      toast.success("Đã xóa món ăn");
      setDeleteId(null);
      load();
    } catch {
      toast.error("Xóa thất bại");
    }
  };

  const f = (v) => setForm((p) => ({ ...p, ...v }));

  return (
    <div className="page-enter">
      <PageHeader
        title="Quản lý món ăn"
        subtitle={`${products.length} món ăn trong hệ thống`}
        action={
          <Btn onClick={openAdd}>
            <Plus size={14} /> Thêm món
          </Btn>
        }
      />

      {/* Search */}
      <div style={{ position: "relative", marginBottom: 18, maxWidth: 320 }}>
        <Search
          size={14}
          style={{
            position: "absolute",
            left: 10,
            top: "50%",
            transform: "translateY(-50%)",
            color: "var(--text-dim)",
          }}
        />
        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Tìm món ăn..."
          style={{ ...inputStyle, paddingLeft: 32 }}
        />
      </div>

      {/* Table */}
      <Card>
        {loading ? (
          <Spinner />
        ) : filtered.length === 0 ? (
          <Empty />
        ) : (
          <table style={{ width: "100%", borderCollapse: "collapse" }}>
            <thead>
              <tr style={{ borderBottom: "1px solid var(--border)" }}>
                {["Món ăn", "Giá", "Phân loại", "Thao tác"].map((h) => (
                  <th
                    key={h}
                    style={{
                      padding: "12px 16px",
                      textAlign: "left",
                      fontSize: 11,
                      fontWeight: 600,
                      color: "var(--text-muted)",
                      letterSpacing: "0.5px",
                      textTransform: "uppercase",
                    }}
                  >
                    {h}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {filtered.map((p, i) => (
                <tr
                  key={p.id}
                  style={{
                    borderBottom:
                      i < filtered.length - 1
                        ? "1px solid var(--border)"
                        : "none",
                    transition: "background 0.1s",
                  }}
                  onMouseEnter={(e) =>
                    (e.currentTarget.style.background = "var(--bg-hover)")
                  }
                  onMouseLeave={(e) =>
                    (e.currentTarget.style.background = "transparent")
                  }
                >
                  {/* Tên + ảnh */}
                  <td style={{ padding: "12px 16px" }}>
                    <div
                      style={{ display: "flex", alignItems: "center", gap: 12 }}
                    >
                      <div
                        style={{
                          width: 44,
                          height: 44,
                          borderRadius: 8,
                          background: "var(--bg-hover)",
                          overflow: "hidden",
                          flexShrink: 0,
                          display: "flex",
                          alignItems: "center",
                          justifyContent: "center",
                        }}
                      >
                        {p.img ? (
                          <img
                            src={`${BASE_URL}${p.img}`}
                            alt={p.name}
                            style={{
                              width: "100%",
                              height: "100%",
                              objectFit: "cover",
                            }}
                            onError={(e) => {
                              e.target.style.display = "none";
                            }}
                          />
                        ) : (
                          <Image
                            size={16}
                            style={{ color: "var(--text-dim)" }}
                          />
                        )}
                      </div>
                      <div>
                        <div style={{ fontWeight: 500, fontSize: 13 }}>
                          {p.name}
                        </div>
                        <div
                          style={{
                            fontSize: 11,
                            color: "var(--text-muted)",
                            marginTop: 1,
                            maxWidth: 290,
                            overflow: "hidden",
                            textOverflow: "ellipsis",
                            whiteSpace: "nowrap",
                          }}
                        >
                          {p.description}
                        </div>
                      </div>
                    </div>
                  </td>
                  <td
                    style={{
                      padding: "12px 16px",
                      fontWeight: 600,
                      color: "var(--accent)",
                      fontSize: 13,
                    }}
                  >
                    {new Intl.NumberFormat("vi-VN").format(p.price)}₫
                  </td>

                  <td style={{ padding: "12px 16px" }}>
                    <Badge
                      status={p.type_id === 1 ? "popular" : "recommended"}
                    />
                  </td>
                  <td style={{ padding: "12px 16px" }}>
                    <div style={{ display: "flex", gap: 6 }}>
                      <Btn
                        variant="ghost"
                        size="sm"
                        onClick={() => openEdit(p)}
                      >
                        <Pencil size={12} /> Sửa
                      </Btn>
                      <Btn
                        variant="danger"
                        size="sm"
                        onClick={() => setDeleteId(p.id)}
                      >
                        <Trash2 size={12} /> Xóa
                      </Btn>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </Card>

      {/* Add/Edit Modal */}
      <Modal
        open={modal === "form"}
        onClose={() => setModal(null)}
        title={editing ? "Chỉnh sửa món ăn" : "Thêm món ăn mới"}
      >
        <Field label="Tên món ăn *">
          <input
            value={form.name}
            onChange={(e) => f({ name: e.target.value })}
            style={inputStyle}
            placeholder="Vd: Phở bò đặc biệt"
          />
        </Field>
        <Field label="Mô tả">
          <textarea
            value={form.description}
            onChange={(e) => f({ description: e.target.value })}
            style={{ ...inputStyle, minHeight: 72, resize: "vertical" }}
            placeholder="Mô tả ngắn về món ăn..."
          />
        </Field>
        <div
          style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 12 }}
        >
          <Field label="Giá (VNĐ) *">
            <input
              type="number"
              value={form.price}
              onChange={(e) => f({ price: e.target.value })}
              style={inputStyle}
              placeholder="70000"
            />
          </Field>
          <Field label="Loại sản phẩm">
            <select
              value={form.type_id}
              onChange={(e) => f({ type_id: Number(e.target.value) })}
              style={{ ...inputStyle }}
            >
              {TYPE_OPTS.map((o) => (
                <option key={o.value} value={o.value}>
                  {o.label}
                </option>
              ))}
            </select>
          </Field>
        </div>
        <Field label="Đường dẫn ảnh">
          <input
            value={form.img}
            onChange={(e) => f({ img: e.target.value })}
            style={inputStyle}
            placeholder="/images/pho_bo.png"
          />
        </Field>
        <div
          style={{
            display: "flex",
            justifyContent: "flex-end",
            gap: 8,
            marginTop: 8,
          }}
        >
          <Btn variant="ghost" onClick={() => setModal(null)}>
            Huỷ
          </Btn>
          <Btn onClick={handleSave} disabled={saving}>
            {saving ? "Đang lưu..." : editing ? "Cập nhật" : "Thêm món"}
          </Btn>
        </div>
      </Modal>

      {/* Delete Confirm */}
      <Modal
        open={!!deleteId}
        onClose={() => setDeleteId(null)}
        title="Xác nhận xóa"
        width={380}
      >
        <p style={{ color: "var(--text-muted)", marginBottom: 20 }}>
          Bạn có chắc muốn xóa món này không? Thao tác này không thể hoàn tác.
        </p>
        <div style={{ display: "flex", justifyContent: "flex-end", gap: 8 }}>
          <Btn variant="ghost" onClick={() => setDeleteId(null)}>
            Huỷ
          </Btn>
          <Btn variant="danger" onClick={() => handleDelete(deleteId)}>
            Xóa
          </Btn>
        </div>
      </Modal>
    </div>
  );
}



// {(() => {
//           const item = products.find((p) => p.id === deleteId);
//           return (
//             <p style={{ color: "var(--text-muted)", marginBottom: 20 }}>
//               Bạn có chắc muốn xóa "{item?.name || 'món ăn'}" (id {deleteId}) không? Thao tác này không thể hoàn tác.
//             </p>
//           );
//         })()}


// const item = products.find((p) => p.id === id);
//       await adminDeleteProduct(id);
//       toast.success(`Đã xóa "${item?.name || 'món ăn'}" (id ${id})`);