-- =============================================
-- 颐养知行 Supabase 数据库初始化脚本
-- 在 Supabase SQL Editor 中运行此脚本
-- =============================================

-- 1. 健康记录表
CREATE TABLE IF NOT EXISTS health_records (
    id BIGSERIAL PRIMARY KEY,
    blood_pressure TEXT NOT NULL,
    heart_rate INTEGER NOT NULL,
    timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. 用药提醒表
CREATE TABLE IF NOT EXISTS medicine_reminders (
    id BIGSERIAL PRIMARY KEY,
    medicine_name TEXT NOT NULL,
    hour INTEGER NOT NULL CHECK (hour >= 0 AND hour <= 23),
    minute INTEGER NOT NULL CHECK (minute >= 0 AND minute <= 59),
    is_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. 紧急联系人表
CREATE TABLE IF NOT EXISTS emergency_contacts (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    phone_number TEXT NOT NULL UNIQUE,
    relationship TEXT NOT NULL DEFAULT '其他',
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. 家庭地址表
CREATE TABLE IF NOT EXISTS home_locations (
    id BIGSERIAL PRIMARY KEY,
    address TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    update_time TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. 家庭绑定表
CREATE TABLE IF NOT EXISTS family_bindings (
    id BIGSERIAL PRIMARY KEY,
    binding_code TEXT NOT NULL UNIQUE,
    elder_name TEXT NOT NULL,
    child_name TEXT,
    is_bound BOOLEAN NOT NULL DEFAULT FALSE,
    bind_time TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. 老人位置表
CREATE TABLE IF NOT EXISTS elder_locations (
    id BIGSERIAL PRIMARY KEY,
    binding_code TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    address TEXT,
    timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. 服药记录表
CREATE TABLE IF NOT EXISTS medicine_intake_records (
    id BIGSERIAL PRIMARY KEY,
    medicine_name TEXT NOT NULL,
    scheduled_time TIMESTAMPTZ NOT NULL,
    intake_time TIMESTAMPTZ,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'taken', 'skipped', 'missed')),
    note TEXT,
    dosage TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================
-- Row Level Security (RLS) 策略
-- 开发阶段启用所有访问，生产环境请根据需要调整
-- =============================================

-- 为所有表启用 RLS
ALTER TABLE health_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE medicine_reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE emergency_contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE home_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE family_bindings ENABLE ROW LEVEL SECURITY;
ALTER TABLE elder_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE medicine_intake_records ENABLE ROW LEVEL SECURITY;

-- 允许匿名访问所有操作（开发阶段）
-- 生产环境请替换为认证用户的策略
CREATE POLICY "Allow all for anon" ON health_records FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON medicine_reminders FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON emergency_contacts FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON home_locations FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON family_bindings FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON elder_locations FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON medicine_intake_records FOR ALL USING (true);

-- =============================================
-- 索引
-- =============================================
CREATE INDEX IF NOT EXISTS idx_health_records_timestamp ON health_records(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_medicine_reminders_hour ON medicine_reminders(hour);
CREATE INDEX IF NOT EXISTS idx_emergency_contacts_phone ON emergency_contacts(phone_number);
CREATE INDEX IF NOT EXISTS idx_family_bindings_code ON family_bindings(binding_code);
CREATE INDEX IF NOT EXISTS idx_elder_locations_code_time ON elder_locations(binding_code, timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_intake_records_time ON medicine_intake_records(scheduled_time DESC);
CREATE INDEX IF NOT EXISTS idx_intake_records_status ON medicine_intake_records(status);
