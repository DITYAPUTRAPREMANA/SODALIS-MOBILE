-- ==============================================================================
-- SODALIS MOBILE - SUPABASE BACKEND SCHEMA FOR BORROWER
-- Project ID: ceflaoetcsnmhplmsfva
-- Region: ap-northeast-1
-- ==============================================================================

-- 1. Enable UUID Extension if not enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==============================================================================
-- TABLE: borrower_profiles
-- ==============================================================================
CREATE TABLE IF NOT EXISTS borrower_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID,
    full_name TEXT NOT NULL DEFAULT 'Aditya Pratama Putra',
    email TEXT NOT NULL DEFAULT 'aditya@student.unud.ac.id',
    phone TEXT DEFAULT '+62 812-3456-7890',
    university TEXT NOT NULL DEFAULT 'Universitas Udayana',
    major TEXT NOT NULL DEFAULT 'Computer Science',
    nim TEXT NOT NULL DEFAULT '2105551001',
    semester INT NOT NULL DEFAULT 6,
    gpa NUMERIC(3, 2) NOT NULL DEFAULT 3.78,
    sks INT NOT NULL DEFAULT 21,
    attendance_rate NUMERIC(5, 2) NOT NULL DEFAULT 96.00,
    ai_trust_score INT NOT NULL DEFAULT 745,
    score_tier TEXT NOT NULL DEFAULT 'TIER 1 • LOW RISK',
    credit_limit BIGINT NOT NULL DEFAULT 25000000,
    used_limit BIGINT NOT NULL DEFAULT 5000000,
    is_verified BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- TABLE: loans
-- ==============================================================================
CREATE TABLE IF NOT EXISTS loans (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    borrower_id UUID REFERENCES borrower_profiles(id) ON DELETE CASCADE,
    loan_code TEXT NOT NULL,
    borrower_name TEXT NOT NULL,
    major TEXT NOT NULL,
    amount BIGINT NOT NULL,
    tenor_months INT NOT NULL,
    monthly_interest_rate NUMERIC(5, 4) NOT NULL DEFAULT 0.02,
    interest_amount BIGINT NOT NULL,
    total_amount BIGINT NOT NULL,
    monthly_installment BIGINT NOT NULL,
    purpose TEXT NOT NULL,
    home_ownership TEXT DEFAULT 'Family Owned',
    parent_job TEXT DEFAULT 'Private Corporate Employee',
    residence_type TEXT DEFAULT 'Permanent Residence (Rumah Sendiri)',
    previous_loan BOOLEAN DEFAULT false,
    working_student BOOLEAN DEFAULT true,
    payment_history_months INT DEFAULT 12,
    parental_income BIGINT DEFAULT 7500000,
    sks INT DEFAULT 21,
    attendance NUMERIC(5, 2) DEFAULT 96.00,
    gpa NUMERIC(3, 2) DEFAULT 3.78,
    dependents INT DEFAULT 2,
    ai_score INT DEFAULT 745,
    risk_tier TEXT DEFAULT 'TIER 1 • LOW RISK',
    status TEXT NOT NULL DEFAULT 'pending', -- 'pending', 'approved', 'active', 'paid', 'rejected'
    funded_amount BIGINT DEFAULT 0,
    repaid_amount BIGINT DEFAULT 0,
    repaid_installments INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- TABLE: loan_installments
-- ==============================================================================
CREATE TABLE IF NOT EXISTS loan_installments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    loan_id UUID REFERENCES loans(id) ON DELETE CASCADE,
    installment_number INT NOT NULL,
    total_installments INT NOT NULL,
    amount BIGINT NOT NULL,
    principal_amount BIGINT NOT NULL,
    service_fee BIGINT NOT NULL,
    due_date DATE NOT NULL,
    paid_date TIMESTAMPTZ,
    status TEXT NOT NULL DEFAULT 'pending', -- 'pending', 'due_soon', 'paid', 'overdue'
    note TEXT,
    tag TEXT DEFAULT 'Scheduled',
    payment_method TEXT,
    va_number TEXT DEFAULT '8808 0812 9942 819',
    transaction_id TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- INDEXES
-- ==============================================================================
CREATE INDEX IF NOT EXISTS idx_loans_borrower_id ON loans(borrower_id);
CREATE INDEX IF NOT EXISTS idx_loans_status ON loans(status);
CREATE INDEX IF NOT EXISTS idx_installments_loan_id ON loan_installments(loan_id);
CREATE INDEX IF NOT EXISTS idx_installments_status ON loan_installments(status);
CREATE INDEX IF NOT EXISTS idx_installments_due_date ON loan_installments(due_date);

-- ==============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ==============================================================================
ALTER TABLE borrower_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE loans ENABLE ROW LEVEL SECURITY;
ALTER TABLE loan_installments ENABLE ROW LEVEL SECURITY;

-- Allow public / anon read, insert, and update
DROP POLICY IF EXISTS "Public select borrower_profiles" ON borrower_profiles;
CREATE POLICY "Public select borrower_profiles" ON borrower_profiles FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public insert borrower_profiles" ON borrower_profiles;
CREATE POLICY "Public insert borrower_profiles" ON borrower_profiles FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Public update borrower_profiles" ON borrower_profiles;
CREATE POLICY "Public update borrower_profiles" ON borrower_profiles FOR UPDATE USING (true);

DROP POLICY IF EXISTS "Public select loans" ON loans;
CREATE POLICY "Public select loans" ON loans FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public insert loans" ON loans;
CREATE POLICY "Public insert loans" ON loans FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Public update loans" ON loans;
CREATE POLICY "Public update loans" ON loans FOR UPDATE USING (true);

DROP POLICY IF EXISTS "Public select loan_installments" ON loan_installments;
CREATE POLICY "Public select loan_installments" ON loan_installments FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public insert loan_installments" ON loan_installments;
CREATE POLICY "Public insert loan_installments" ON loan_installments FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Public update loan_installments" ON loan_installments;
CREATE POLICY "Public update loan_installments" ON loan_installments FOR UPDATE USING (true);

-- ==============================================================================
-- SEED DATA (INITIAL DATA FOR DEMO / IMMEDIATE USE)
-- ==============================================================================
DO $$
DECLARE
    v_profile_id UUID := '00000000-0000-0000-0000-000000000001';
    v_loan_1_id UUID := '00000000-0000-0000-0000-000000000011';
    v_loan_2_id UUID := '00000000-0000-0000-0000-000000000012';
BEGIN
    -- 1. Insert default profile
    INSERT INTO borrower_profiles (
        id, full_name, email, university, major, nim, semester, gpa, sks, attendance_rate,
        ai_trust_score, score_tier, credit_limit, used_limit, is_verified
    ) VALUES (
        v_profile_id,
        'Aditya Pratama Putra',
        'aditya@student.unud.ac.id',
        'Universitas Udayana',
        'Computer Science',
        '2105551001',
        6,
        3.78,
        21,
        96.00,
        745,
        'TIER 1 • LOW RISK',
        25000000,
        5000000,
        true
    ) ON CONFLICT (id) DO UPDATE SET
        full_name = EXCLUDED.full_name,
        ai_trust_score = EXCLUDED.ai_trust_score;

    -- 2. Insert Active Loan (Loan 1)
    INSERT INTO loans (
        id, borrower_id, loan_code, borrower_name, major, amount, tenor_months,
        monthly_interest_rate, interest_amount, total_amount, monthly_installment,
        purpose, status, funded_amount, repaid_amount, repaid_installments,
        ai_score, risk_tier
    ) VALUES (
        v_loan_1_id,
        v_profile_id,
        'LN-20240825-001',
        'Aditya Pratama Putra',
        'Computer Science',
        5000000,
        6,
        0.02,
        600000,
        5600000,
        933333,
        'Tuition Fee / UKT Semester',
        'active',
        5000000,
        2800000,
        3,
        745,
        'TIER 1 • LOW RISK'
    ) ON CONFLICT (id) DO NOTHING;

    -- 3. Insert Installments for Loan 1 (3 paid, 1 due soon, 2 pending)
    INSERT INTO loan_installments (
        loan_id, installment_number, total_installments, amount, principal_amount,
        service_fee, due_date, paid_date, status, note, tag, payment_method, va_number, transaction_id
    ) VALUES 
    (
        v_loan_1_id, 1, 6, 933333, 833333, 100000,
        CURRENT_DATE - INTERVAL '90 days', NOW() - INTERVAL '90 days', 'paid',
        'Paid via QRIS', 'On Time', 'QRIS', '8808 0812 9942 819', 'TRX-20240825-0001'
    ),
    (
        v_loan_1_id, 2, 6, 933333, 833333, 100000,
        CURRENT_DATE - INTERVAL '60 days', NOW() - INTERVAL '60 days', 'paid',
        'Paid via BCA Virtual Account', 'On Time', 'BCA Virtual Account', '8808 0812 9942 819', 'TRX-20240925-0002'
    ),
    (
        v_loan_1_id, 3, 6, 933333, 833333, 100000,
        CURRENT_DATE - INTERVAL '30 days', NOW() - INTERVAL '30 days', 'paid',
        'Paid via BCA Virtual Account', 'On Time', 'BCA Virtual Account', '8808 0812 9942 819', 'TRX-20241025-0003'
    ),
    (
        v_loan_1_id, 4, 6, 933333, 833333, 100000,
        CURRENT_DATE + INTERVAL '5 days', NULL, 'due_soon',
        'BCA Auto-debit scheduled', 'Due Soon', 'BCA Virtual Account', '8808 0812 9942 819', 'TRX-20241125-0004'
    ),
    (
        v_loan_1_id, 5, 6, 933333, 833333, 100000,
        CURRENT_DATE + INTERVAL '35 days', NULL, 'pending',
        'Auto-renewal verified', 'Scheduled', 'BCA Virtual Account', '8808 0812 9942 819', 'TRX-20241225-0005'
    ),
    (
        v_loan_1_id, 6, 6, 933335, 833335, 100000,
        CURRENT_DATE + INTERVAL '65 days', NULL, 'pending',
        'Loan Completion Final Note', 'Final Note', 'BCA Virtual Account', '8808 0812 9942 819', 'TRX-20250125-0006'
    ) ON CONFLICT (id) DO NOTHING;

    -- 4. Insert Pending Funding Loan (Loan 2)
    INSERT INTO loans (
        id, borrower_id, loan_code, borrower_name, major, amount, tenor_months,
        monthly_interest_rate, interest_amount, total_amount, monthly_installment,
        purpose, status, funded_amount, repaid_amount, repaid_installments,
        ai_score, risk_tier
    ) VALUES (
        v_loan_2_id,
        v_profile_id,
        'LN-20241110-002',
        'Aditya Pratama Putra',
        'Computer Science',
        8000000,
        12,
        0.02,
        1920000,
        9920000,
        826667,
        'Laptop / Study Hardware',
        'pending',
        0,
        0,
        0,
        745,
        'TIER 1 • LOW RISK'
    ) ON CONFLICT (id) DO NOTHING;

END $$;

