-- ================================================================
-- 🗄️ DOKAN POS PRO - COMPLETE DATABASE SCHEMA
-- ================================================================
-- Version: 6.1.0
-- Database: PostgreSQL (Supabase)
-- Total Tables: 23
-- Last Updated: 2025
-- ================================================================
-- 
-- 📋 এই ফাইলে সব SQL Table আছে। নতুন Supabase প্রজেক্টে 
-- এই SQL রান করলে সব টেবিল তৈরি হয়ে যাবে।
--
-- ================================================================

-- ================================================================
-- 1. 👥 APP USERS (ব্যবহারকারী)
-- ================================================================
CREATE TABLE IF NOT EXISTS app_users (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    username VARCHAR(100) UNIQUE,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(50),
    password VARCHAR(255),
    role VARCHAR(50) DEFAULT 'Staff',
    permissions JSONB DEFAULT '{}',
    is_active BOOLEAN DEFAULT true,
    avatar VARCHAR(500),
    branch_id UUID,
    last_login TIMESTAMP WITH TIME ZONE,
    
    -- Security fields
    failed_login_attempts INTEGER DEFAULT 0,
    last_failed_login_at TIMESTAMP WITH TIME ZONE,
    locked_until TIMESTAMP WITH TIME ZONE,
    must_change_password BOOLEAN DEFAULT false,
    password_reset_token VARCHAR(255),
    password_reset_expires TIMESTAMP WITH TIME ZONE,
    password_changed_at TIMESTAMP WITH TIME ZONE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index for faster lookups
CREATE INDEX IF NOT EXISTS idx_app_users_username ON app_users(username);
CREATE INDEX IF NOT EXISTS idx_app_users_email ON app_users(email);
CREATE INDEX IF NOT EXISTS idx_app_users_role ON app_users(role);
CREATE INDEX IF NOT EXISTS idx_app_users_is_active ON app_users(is_active);

-- ================================================================
-- 2. 🔐 USER SESSIONS (সেশন ম্যানেজমেন্ট)
-- ================================================================
CREATE TABLE IF NOT EXISTS user_sessions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES app_users(id) ON DELETE CASCADE,
    session_token TEXT NOT NULL,
    device_info JSONB DEFAULT '{}',
    ip_address VARCHAR(50),
    user_agent TEXT,
    is_active BOOLEAN DEFAULT true,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    last_activity_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_user_sessions_user ON user_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_user_sessions_token ON user_sessions(session_token);
CREATE INDEX IF NOT EXISTS idx_user_sessions_active ON user_sessions(is_active);

-- ================================================================
-- 3. 📝 LOGIN HISTORY (লগইন ইতিহাস)
-- ================================================================
CREATE TABLE IF NOT EXISTS login_history (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES app_users(id) ON DELETE SET NULL,
    login_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    ip_address VARCHAR(50),
    user_agent TEXT,
    device_info JSONB DEFAULT '{}',
    status VARCHAR(20) DEFAULT 'success', -- success, failed
    failure_reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_login_history_user ON login_history(user_id);
CREATE INDEX IF NOT EXISTS idx_login_history_status ON login_history(status);
CREATE INDEX IF NOT EXISTS idx_login_history_date ON login_history(login_at);

-- ================================================================
-- 4. 📦 PRODUCTS (পণ্য)
-- ================================================================
CREATE TABLE IF NOT EXISTS products (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    sku VARCHAR(100),
    barcode VARCHAR(100),
    category VARCHAR(100),
    unit VARCHAR(50) DEFAULT 'pcs',
    purchase_price DECIMAL(15,2) DEFAULT 0,
    sale_price DECIMAL(15,2) DEFAULT 0,
    stock DECIMAL(15,2) DEFAULT 0,
    min_stock DECIMAL(15,2) DEFAULT 5,
    batch_number VARCHAR(100),
    expiry_date DATE,
    image_url TEXT,
    description TEXT,
    branch_id UUID,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_products_sku ON products(sku);
CREATE INDEX IF NOT EXISTS idx_products_barcode ON products(barcode);
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_products_name ON products(name);

-- ================================================================
-- 5. 🏷️ CATEGORIES (ক্যাটাগরি)
-- ================================================================
CREATE TABLE IF NOT EXISTS categories (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    parent_id UUID REFERENCES categories(id),
    image_url TEXT,
    is_active BOOLEAN DEFAULT true,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ================================================================
-- 6. 👤 CUSTOMERS (কাস্টমার)
-- ================================================================
CREATE TABLE IF NOT EXISTS customers (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    email VARCHAR(255),
    address TEXT,
    due DECIMAL(15,2) DEFAULT 0,
    total_purchases DECIMAL(15,2) DEFAULT 0,
    total_paid DECIMAL(15,2) DEFAULT 0,
    notes TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_customers_phone ON customers(phone);
CREATE INDEX IF NOT EXISTS idx_customers_name ON customers(name);

-- ================================================================
-- 7. 🚚 SUPPLIERS (সাপ্লায়ার)
-- ================================================================
CREATE TABLE IF NOT EXISTS suppliers (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    contact VARCHAR(100),
    phone VARCHAR(50),
    email VARCHAR(255),
    address TEXT,
    balance DECIMAL(15,2) DEFAULT 0,
    total_purchases DECIMAL(15,2) DEFAULT 0,
    total_paid DECIMAL(15,2) DEFAULT 0,
    notes TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ================================================================
-- 8. 💰 SALES (বিক্রয়)
-- ================================================================
CREATE TABLE IF NOT EXISTS sales (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    invoice_number VARCHAR(100) UNIQUE,
    date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    customer_id UUID REFERENCES customers(id),
    customer_name VARCHAR(255) DEFAULT 'Walk-in Customer',
    items JSONB DEFAULT '[]',
    subtotal DECIMAL(15,2) DEFAULT 0,
    item_discount DECIMAL(15,2) DEFAULT 0,
    cart_discount DECIMAL(15,2) DEFAULT 0,
    tax_amount DECIMAL(15,2) DEFAULT 0,
    shipping_cost DECIMAL(15,2) DEFAULT 0,
    total DECIMAL(15,2) DEFAULT 0,
    paid DECIMAL(15,2) DEFAULT 0,
    due DECIMAL(15,2) DEFAULT 0,
    change_amount DECIMAL(15,2) DEFAULT 0,
    payment_method VARCHAR(50) DEFAULT 'Cash',
    payment_status VARCHAR(50) DEFAULT 'Pending',
    status VARCHAR(50) DEFAULT 'Completed',
    payments JSONB DEFAULT '[]',
    history JSONB DEFAULT '[]',
    notes TEXT,
    created_by UUID REFERENCES app_users(id),
    created_by_name VARCHAR(255),
    salesman_id UUID,
    salesman_name VARCHAR(255),
    branch_id UUID,
    void_reason TEXT,
    voided_at TIMESTAMP WITH TIME ZONE,
    voided_by UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_sales_invoice ON sales(invoice_number);
CREATE INDEX IF NOT EXISTS idx_sales_date ON sales(date);
CREATE INDEX IF NOT EXISTS idx_sales_customer ON sales(customer_id);
CREATE INDEX IF NOT EXISTS idx_sales_status ON sales(status);
CREATE INDEX IF NOT EXISTS idx_sales_payment_status ON sales(payment_status);

-- ================================================================
-- 9. 🛒 PURCHASES (ক্রয়)
-- ================================================================
CREATE TABLE IF NOT EXISTS purchases (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    purchase_number VARCHAR(100) UNIQUE,
    date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    supplier_id UUID REFERENCES suppliers(id),
    supplier_name VARCHAR(255),
    items JSONB DEFAULT '[]',
    subtotal DECIMAL(15,2) DEFAULT 0,
    discount DECIMAL(15,2) DEFAULT 0,
    tax_amount DECIMAL(15,2) DEFAULT 0,
    shipping_cost DECIMAL(15,2) DEFAULT 0,
    total DECIMAL(15,2) DEFAULT 0,
    paid DECIMAL(15,2) DEFAULT 0,
    balance DECIMAL(15,2) DEFAULT 0,
    payment_status VARCHAR(50) DEFAULT 'Pending',
    status VARCHAR(50) DEFAULT 'Pending',
    payments JSONB DEFAULT '[]',
    notes TEXT,
    created_by UUID REFERENCES app_users(id),
    branch_id UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_purchases_date ON purchases(date);
CREATE INDEX IF NOT EXISTS idx_purchases_supplier ON purchases(supplier_id);
CREATE INDEX IF NOT EXISTS idx_purchases_status ON purchases(status);

-- ================================================================
-- 10. 💸 EXPENSES (খরচ)
-- ================================================================
CREATE TABLE IF NOT EXISTS expenses (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    category VARCHAR(100),
    description TEXT,
    amount DECIMAL(15,2) DEFAULT 0,
    payment_method VARCHAR(50) DEFAULT 'Cash',
    reference VARCHAR(255),
    receipt_url TEXT,
    created_by UUID REFERENCES app_users(id),
    branch_id UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_expenses_date ON expenses(date);
CREATE INDEX IF NOT EXISTS idx_expenses_category ON expenses(category);

-- ================================================================
-- 11. ⚙️ APP SETTINGS (সেটিংস)
-- ================================================================
CREATE TABLE IF NOT EXISTS app_settings (
    id VARCHAR(100) PRIMARY KEY DEFAULT 'default-settings',
    language VARCHAR(10) DEFAULT 'en',
    shop_name VARCHAR(255) DEFAULT 'Dokan',
    shop_logo TEXT,
    shop_banner_image TEXT,
    shop_address TEXT,
    shop_contact VARCHAR(100),
    shop_email VARCHAR(255),
    shop_bio TEXT,
    shop_services TEXT,
    scanner_width INTEGER DEFAULT 300,
    scanner_height INTEGER DEFAULT 300,
    tax_id VARCHAR(100),
    registration_no VARCHAR(100),
    opening_hours VARCHAR(255),
    currency VARCHAR(10) DEFAULT 'BDT',
    currency_symbol VARCHAR(10) DEFAULT '৳',
    tax_rate DECIMAL(5,2) DEFAULT 0,
    tax_enabled BOOLEAN DEFAULT false,
    receipt_footer TEXT,
    invoice_note TEXT,
    facebook VARCHAR(255),
    instagram VARCHAR(255),
    whatsapp VARCHAR(100),
    youtube_url VARCHAR(255),
    website VARCHAR(255),
    bank_name VARCHAR(255),
    bank_account_name VARCHAR(255),
    bank_account_number VARCHAR(100),
    bank_branch VARCHAR(255),
    allow_walk_in_customer BOOLEAN DEFAULT true,
    
    -- Auto backup settings
    auto_backup_enabled BOOLEAN DEFAULT false,
    backup_frequency VARCHAR(50) DEFAULT 'weekly',
    daily_backup_time VARCHAR(10) DEFAULT '03:00',
    monthly_backup_day INTEGER DEFAULT 1,
    auto_backup_destination VARCHAR(50) DEFAULT 'cloud',
    last_backup_at TIMESTAMP WITH TIME ZONE,
    last_daily_backup TIMESTAMP WITH TIME ZONE,
    last_monthly_backup TIMESTAMP WITH TIME ZONE,
    
    -- Google Drive integration
    google_access_token TEXT,
    google_refresh_token TEXT,
    google_token_expires_at TIMESTAMP WITH TIME ZONE,
    
    -- Loading screen settings
    loading_text VARCHAR(255) DEFAULT 'Loading...',
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ================================================================
-- 12. 🔧 APP CONFIG (কনফিগারেশন - Dynamic Settings)
-- ================================================================
CREATE TABLE IF NOT EXISTS app_config (
    key VARCHAR(100) PRIMARY KEY,
    value TEXT,
    category VARCHAR(50) DEFAULT 'general',
    description TEXT,
    is_secret BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default configurations
INSERT INTO app_config (key, value, category, description, is_secret) VALUES
('supabase_url', 'YOUR_SUPABASE_URL', 'database', 'Supabase Project URL', false),
('supabase_anon_key', 'YOUR_SUPABASE_ANON_KEY', 'database', 'Supabase Anonymous Key', true),
('google_client_id', 'YOUR_GOOGLE_CLIENT_ID', 'google', 'Google OAuth Client ID', false),
('google_client_secret', 'YOUR_GOOGLE_CLIENT_SECRET', 'google', 'Google OAuth Client Secret', true),
('google_redirect_uri', 'YOUR_REDIRECT_URI', 'google', 'Google OAuth Redirect URI', false),
('app_name', 'Dokan POS Pro', 'general', 'Application Name', false),
('app_version', 'v6.1.0', 'general', 'Application Version', false),
('production_domain', 'https://your-domain.com', 'general', 'Production Domain URL', false),
('release_year', '2024', 'general', 'Release Year', false),
-- Support settings stored as JSON
('support_tutorials', '[]', 'support', 'Video tutorials (JSON)', false),
('support_faqs', '[]', 'support', 'FAQs (JSON)', false),
-- Footer settings
('footer_links', '[]', 'footer', 'Footer links (JSON)', false),
('footer_social', '[]', 'footer', 'Social media links (JSON)', false),
('footer_contact', '{}', 'footer', 'Contact info (JSON)', false)
ON CONFLICT (key) DO NOTHING;

-- ================================================================
-- 13. 🌐 GOOGLE TOKENS (Google OAuth)
-- ================================================================
CREATE TABLE IF NOT EXISTS google_tokens (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id VARCHAR(100) UNIQUE NOT NULL,
    access_token TEXT NOT NULL,
    refresh_token TEXT NOT NULL,
    expires_at BIGINT NOT NULL,
    token_type VARCHAR(50) DEFAULT 'Bearer',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ================================================================
-- 14. 💾 BACKUP HISTORY (ব্যাকআপ ইতিহাস)
-- ================================================================
CREATE TABLE IF NOT EXISTS backup_history (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id VARCHAR(100),
    file_name VARCHAR(255),
    file_size BIGINT,
    backup_type VARCHAR(50) DEFAULT 'local',
    tables_included TEXT[],
    status VARCHAR(50) DEFAULT 'completed',
    cloud_file_id VARCHAR(255),
    cloud_provider VARCHAR(50),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_backup_history_date ON backup_history(created_at);
CREATE INDEX IF NOT EXISTS idx_backup_history_type ON backup_history(backup_type);

-- ================================================================
-- 15. 🔑 BACKUP API TOKENS (API টোকেন)
-- ================================================================
CREATE TABLE IF NOT EXISTS backup_api_tokens (
    id VARCHAR(100) PRIMARY KEY DEFAULT gen_random_uuid()::text,
    name VARCHAR(255) NOT NULL,
    token VARCHAR(255) UNIQUE NOT NULL,
    backup_type VARCHAR(20) NOT NULL CHECK (backup_type IN ('daily', 'monthly', 'full', 'all')),
    validity_days INTEGER,
    expires_at TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT true,
    created_by VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    last_used_at TIMESTAMP WITH TIME ZONE
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_backup_tokens_token ON backup_api_tokens(token);
CREATE INDEX IF NOT EXISTS idx_backup_tokens_active ON backup_api_tokens(is_active);
CREATE INDEX IF NOT EXISTS idx_backup_tokens_type ON backup_api_tokens(backup_type);

-- ================================================================
-- 16. 📝 AUDIT LOGS (এক্টিভিটি লগ)
-- ================================================================
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    entity_type VARCHAR(50) NOT NULL,
    entity_id VARCHAR(100) NOT NULL,
    action VARCHAR(50) NOT NULL,
    old_data JSONB,
    new_data JSONB,
    changes JSONB,
    version_number INTEGER DEFAULT 1,
    user_id UUID REFERENCES app_users(id),
    user_name VARCHAR(255),
    user_role VARCHAR(50),
    ip_address VARCHAR(50),
    user_agent TEXT,
    description TEXT,
    notes TEXT,
    restored_from_id UUID REFERENCES audit_logs(id),
    restored_by_id UUID,
    restored_by_name VARCHAR(255),
    restored_at TIMESTAMP WITH TIME ZONE,
    branch_id UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_action ON audit_logs(action);
CREATE INDEX IF NOT EXISTS idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_date ON audit_logs(created_at);

-- ================================================================
-- 17. 📊 STOCK ADJUSTMENTS (স্টক এডজাস্টমেন্ট)
-- ================================================================
CREATE TABLE IF NOT EXISTS stock_adjustments (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    product_id UUID REFERENCES products(id) NOT NULL,
    product_name VARCHAR(255),
    previous_stock DECIMAL(15,2) DEFAULT 0,
    adjusted_stock DECIMAL(15,2) DEFAULT 0,
    quantity_change DECIMAL(15,2) DEFAULT 0,
    adjustment_type VARCHAR(50) DEFAULT 'manual',
    reason TEXT,
    reference VARCHAR(255),
    created_by UUID REFERENCES app_users(id),
    created_by_name VARCHAR(255),
    branch_id UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_stock_adjustments_product ON stock_adjustments(product_id);
CREATE INDEX IF NOT EXISTS idx_stock_adjustments_date ON stock_adjustments(created_at);
CREATE INDEX IF NOT EXISTS idx_stock_adjustments_type ON stock_adjustments(adjustment_type);

-- ================================================================
-- 18. 💵 CASH REGISTERS (ক্যাশ রেজিস্টার)
-- ================================================================
CREATE TABLE IF NOT EXISTS cash_registers (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    branch_id UUID,
    is_active BOOLEAN DEFAULT true,
    current_balance DECIMAL(15,2) DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ================================================================
-- 19. 💳 CASH REGISTER TRANSACTIONS (ক্যাশ ট্রানজেকশন)
-- ================================================================
CREATE TABLE IF NOT EXISTS cash_register_transactions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    cash_register_id UUID REFERENCES cash_registers(id),
    type VARCHAR(50) NOT NULL,
    amount DECIMAL(15,2) DEFAULT 0,
    reference VARCHAR(255),
    description TEXT,
    user_id UUID REFERENCES app_users(id),
    user_name VARCHAR(255),
    branch_id UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_cash_trans_register ON cash_register_transactions(cash_register_id);
CREATE INDEX IF NOT EXISTS idx_cash_trans_date ON cash_register_transactions(created_at);
CREATE INDEX IF NOT EXISTS idx_cash_trans_type ON cash_register_transactions(type);

-- ================================================================
-- 20. ⏰ CASH SHIFTS (ক্যাশ শিফট)
-- ================================================================
CREATE TABLE IF NOT EXISTS cash_shifts (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    cash_register_id UUID REFERENCES cash_registers(id),
    user_id UUID REFERENCES app_users(id),
    user_name VARCHAR(255),
    branch_id UUID,
    opening_balance DECIMAL(15,2) DEFAULT 0,
    closing_balance DECIMAL(15,2),
    cash_sales DECIMAL(15,2) DEFAULT 0,
    card_sales DECIMAL(15,2) DEFAULT 0,
    other_sales DECIMAL(15,2) DEFAULT 0,
    refunds DECIMAL(15,2) DEFAULT 0,
    cash_in DECIMAL(15,2) DEFAULT 0,
    cash_out DECIMAL(15,2) DEFAULT 0,
    expected_balance DECIMAL(15,2) DEFAULT 0,
    difference DECIMAL(15,2) DEFAULT 0,
    status VARCHAR(50) DEFAULT 'open',
    notes TEXT,
    opened_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    closed_at TIMESTAMP WITH TIME ZONE
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_cash_shifts_register ON cash_shifts(cash_register_id);
CREATE INDEX IF NOT EXISTS idx_cash_shifts_user ON cash_shifts(user_id);
CREATE INDEX IF NOT EXISTS idx_cash_shifts_status ON cash_shifts(status);

-- ================================================================
-- 21. 🏢 BRANCHES (শাখা)
-- ================================================================
CREATE TABLE IF NOT EXISTS branches (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50) UNIQUE,
    address TEXT,
    phone VARCHAR(50),
    email VARCHAR(255),
    manager_id UUID REFERENCES app_users(id),
    is_active BOOLEAN DEFAULT true,
    is_head_office BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ================================================================
-- 22. 🖨️ PRINT TEMPLATES (প্রিন্ট টেমপ্লেট)
-- ================================================================
CREATE TABLE IF NOT EXISTS print_templates (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(50) DEFAULT 'receipt',
    paper_size VARCHAR(50) DEFAULT 'thermal-80',
    elements JSONB DEFAULT '[]',
    is_default BOOLEAN DEFAULT false,
    is_system BOOLEAN DEFAULT false,
    created_by UUID REFERENCES app_users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default print template
INSERT INTO print_templates (id, name, type, paper_size, elements, is_default, is_system) VALUES
(DEFAULT, 'Default Receipt', 'receipt', 'thermal-80', 
'[{"id":"1","type":"header","content":"{{shop_name}}","style":{"textAlign":"center","fontSize":"16px","fontWeight":"bold"}},
{"id":"2","type":"text","content":"{{shop_address}}","style":{"textAlign":"center","fontSize":"12px"}},
{"id":"3","type":"divider"},
{"id":"4","type":"text","content":"Invoice: {{invoice_number}}","style":{"fontSize":"12px"}},
{"id":"5","type":"text","content":"Date: {{date}}","style":{"fontSize":"12px"}},
{"id":"6","type":"text","content":"Customer: {{customer_name}}","style":{"fontSize":"12px"}},
{"id":"7","type":"divider"},
{"id":"8","type":"table","content":"{{items_table}}"},
{"id":"9","type":"divider"},
{"id":"10","type":"text","content":"Total: {{total}}","style":{"textAlign":"right","fontSize":"14px","fontWeight":"bold"}},
{"id":"11","type":"spacer","style":{"height":"10px"}},
{"id":"12","type":"text","content":"Thank you for shopping!","style":{"textAlign":"center","fontSize":"12px"}}]',
true, true)
ON CONFLICT DO NOTHING;

-- ================================================================
-- 23. ⚙️ SETTINGS (ব্যাকআপ সেটিংস)
-- ================================================================
CREATE TABLE IF NOT EXISTS settings (
    id VARCHAR(100) PRIMARY KEY DEFAULT '1',
    auto_backup_enabled BOOLEAN DEFAULT false,
    backup_frequency VARCHAR(50) DEFAULT 'weekly',
    daily_backup_time VARCHAR(10) DEFAULT '03:00',
    monthly_backup_day INTEGER DEFAULT 1,
    auto_backup_destination VARCHAR(50) DEFAULT 'cloud',
    last_backup_at TIMESTAMP WITH TIME ZONE,
    last_daily_backup TIMESTAMP WITH TIME ZONE,
    last_monthly_backup TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default settings
INSERT INTO settings (id, auto_backup_enabled, backup_frequency)
VALUES ('1', false, 'weekly')
ON CONFLICT (id) DO NOTHING;

-- ================================================================
-- 🔒 ENABLE ROW LEVEL SECURITY (RLS)
-- ================================================================
-- Supabase-এ RLS enable করতে চাইলে নিচের lines uncomment করুন

-- ALTER TABLE app_users ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE user_sessions ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE login_history ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE products ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE suppliers ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE sales ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE purchases ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE expenses ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE backup_api_tokens ENABLE ROW LEVEL SECURITY;

-- ================================================================
-- 📊 VIEWS (রিপোর্টের জন্য)
-- ================================================================

-- Daily Sales Summary View
CREATE OR REPLACE VIEW daily_sales_summary AS
SELECT 
    DATE(created_at) as sale_date,
    COUNT(*) as total_sales,
    SUM(total) as total_amount,
    SUM(paid) as total_paid,
    SUM(due) as total_due,
    COUNT(CASE WHEN payment_status = 'Paid' THEN 1 END) as paid_count,
    COUNT(CASE WHEN payment_status = 'Partial' THEN 1 END) as partial_count,
    COUNT(CASE WHEN payment_status = 'Pending' THEN 1 END) as pending_count
FROM sales
GROUP BY DATE(created_at)
ORDER BY sale_date DESC;

-- Product Sales View
CREATE OR REPLACE VIEW product_sales_summary AS
SELECT 
    p.id as product_id,
    p.name as product_name,
    p.category,
    SUM((s.items::jsonb)->>'quantity')::int as total_sold,
    SUM(((s.items::jsonb)->>'quantity')::int * ((s.items::jsonb)->>'salePrice')::decimal) as total_revenue
FROM products p
LEFT JOIN sales s ON s.items::text LIKE '%' || p.id || '%'
GROUP BY p.id, p.name, p.category
ORDER BY total_sold DESC;

-- Active Sessions View
CREATE OR REPLACE VIEW active_sessions_view AS
SELECT 
    us.id,
    us.user_id,
    au.name as user_name,
    au.username,
    au.role,
    us.ip_address,
    us.device_info,
    us.last_activity_at,
    us.expires_at
FROM user_sessions us
JOIN app_users au ON us.user_id = au.id
WHERE us.is_active = true 
AND us.expires_at > NOW()
ORDER BY us.last_activity_at DESC;

-- ================================================================
-- 🔄 FUNCTIONS & TRIGGERS
-- ================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger to tables that need updated_at
CREATE TRIGGER update_app_users_updated_at BEFORE UPDATE ON app_users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_suppliers_updated_at BEFORE UPDATE ON suppliers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sales_updated_at BEFORE UPDATE ON sales
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_purchases_updated_at BEFORE UPDATE ON purchases
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_app_settings_updated_at BEFORE UPDATE ON app_settings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_app_config_updated_at BEFORE UPDATE ON app_config
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_google_tokens_updated_at BEFORE UPDATE ON google_tokens
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ================================================================
-- ✅ COMPLETION MESSAGE
-- ================================================================
-- সব টেবিল তৈরি হয়ে গেছে!
-- 
-- 📋 Total Tables: 23
-- 1. app_users - ব্যবহারকারী
-- 2. user_sessions - সেশন ম্যানেজমেন্ট
-- 3. login_history - লগইন ইতিহাস
-- 4. products - পণ্য
-- 5. categories - ক্যাটাগরি
-- 6. customers - কাস্টমার
-- 7. suppliers - সাপ্লায়ার
-- 8. sales - বিক্রয়
-- 9. purchases - ক্রয়
-- 10. expenses - খরচ
-- 11. app_settings - সেটিংস
-- 12. app_config - কনফিগারেশন
-- 13. google_tokens - Google OAuth
-- 14. backup_history - ব্যাকআপ ইতিহাস
-- 15. backup_api_tokens - API টোকেন
-- 16. audit_logs - এক্টিভিটি লগ
-- 17. stock_adjustments - স্টক এডজাস্টমেন্ট
-- 18. cash_registers - ক্যাশ রেজিস্টার
-- 19. cash_register_transactions - ক্যাশ ট্রানজেকশন
-- 20. cash_shifts - ক্যাশ শিফট
-- 21. branches - শাখা
-- 22. print_templates - প্রিন্ট টেমপ্লেট
-- 23. settings - ব্যাকআপ সেটিংস
--
-- 📊 Views: 3
-- - daily_sales_summary
-- - product_sales_summary
-- - active_sessions_view
--
-- ⚡ Triggers: 10 (auto-update updated_at)
-- ================================================================
