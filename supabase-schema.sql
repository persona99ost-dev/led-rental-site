-- ============================================================
-- Persona Taiwan LED 租賃網站 — Supabase Schema
-- 請複製此 SQL，貼到 Supabase Dashboard > SQL Editor 執行
-- ============================================================

-- bookings 表
CREATE TABLE IF NOT EXISTS bookings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  company TEXT,
  phone TEXT NOT NULL,
  email TEXT NOT NULL,
  product_type TEXT NOT NULL CHECK (product_type IN ('single', 'triple')),
  quantity INTEGER NOT NULL,
  event_start_date DATE,
  event_end_date DATE,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  setup_option TEXT DEFAULT 'none' CHECK (setup_option IN ('none', 'half', 'full')),
  teardown_time TEXT DEFAULT 'daytime' CHECK (teardown_time IN ('daytime', 'night')),
  id_number TEXT,                 -- 身分證字號（個人）或統一編號（公司），用於契約
  delivery_address TEXT,          -- 設備交付地址
  customer_address TEXT,          -- 乙方（客戶）地址
  invoice_type TEXT DEFAULT 'personal' CHECK (invoice_type IN ('personal', 'company')),
  invoice_company TEXT,
  invoice_tax_id TEXT,
  invoice_address TEXT,
  notes TEXT,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'cancelled')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- Row Level Security (RLS)
-- ============================================================

ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;

-- 權限規則在 supabase-migration-bookings-lock.sql，建表後要接著執行那一份。
-- 不可對 bookings 開公開讀取：裡面有客戶姓名、電話、身分證字號。
-- 前台查檔期走 /api/availability。

-- ============================================================
-- 索引（加速日期查詢）
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_bookings_dates
  ON bookings (start_date, end_date);

CREATE INDEX IF NOT EXISTS idx_bookings_status
  ON bookings (status);

-- ============================================================
-- 測試資料（可選，測試完刪除）
-- ============================================================

-- INSERT INTO bookings (name, company, phone, email, product_type, quantity, start_date, end_date, setup_option, teardown_time, invoice_type, status)
-- VALUES
--   ('測試客戶A', '測試公司', '0912000001', 'test@test.com', 'single', 1, '2026-05-01', '2026-05-03', 'none', 'daytime', 'personal', 'confirmed'),
--   ('測試客戶B', NULL, '0912000002', 'test2@test.com', 'triple', 2, '2026-05-10', '2026-05-12', 'half', 'night', 'company', 'pending');

-- ============================================================
-- 現有資料庫升級（已部署者執行這幾行）
-- ============================================================
-- ALTER TABLE bookings ADD COLUMN IF NOT EXISTS id_number TEXT;
-- ALTER TABLE bookings ADD COLUMN IF NOT EXISTS delivery_address TEXT;
-- ALTER TABLE bookings ADD COLUMN IF NOT EXISTS customer_address TEXT;
