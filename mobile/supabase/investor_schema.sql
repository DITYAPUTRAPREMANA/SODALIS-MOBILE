CREATE TABLE IF NOT EXISTS investor_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT,
    investor_type TEXT NOT NULL DEFAULT 'Individual',
    bank_name TEXT,
    bank_account TEXT,
    total_invested BIGINT NOT NULL DEFAULT 0,
    total_return BIGINT NOT NULL DEFAULT 0,
    is_verified BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS investments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    investor_id UUID NOT NULL REFERENCES investor_profiles(id) ON DELETE CASCADE,
    loan_id UUID NOT NULL REFERENCES loans(id) ON DELETE CASCADE,
    investment_code TEXT NOT NULL,
    amount BIGINT NOT NULL CHECK (amount > 0),
    investor_share NUMERIC(5, 4) NOT NULL DEFAULT 0.5000,
    annual_yield_rate NUMERIC(6, 4) NOT NULL DEFAULT 0.1200,
    status TEXT NOT NULL DEFAULT 'active',
    returned_amount BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS investor_returns (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    investment_id UUID NOT NULL REFERENCES investments(id) ON DELETE CASCADE,
    investor_id UUID NOT NULL REFERENCES investor_profiles(id) ON DELETE CASCADE,
    loan_id UUID NOT NULL REFERENCES loans(id) ON DELETE CASCADE,
    installment_id UUID NOT NULL REFERENCES loan_installments(id) ON DELETE CASCADE,
    installment_number INT NOT NULL,
    amount BIGINT NOT NULL,
    principal_amount BIGINT NOT NULL,
    yield_amount BIGINT NOT NULL,
    status TEXT NOT NULL DEFAULT 'settled',
    received_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (investment_id, installment_id)
);

CREATE INDEX IF NOT EXISTS idx_investments_investor_id ON investments(investor_id);
CREATE INDEX IF NOT EXISTS idx_investments_loan_id ON investments(loan_id);
CREATE INDEX IF NOT EXISTS idx_investments_status ON investments(status);
CREATE INDEX IF NOT EXISTS idx_returns_investor_id ON investor_returns(investor_id);
CREATE INDEX IF NOT EXISTS idx_returns_investment_id ON investor_returns(investment_id);

ALTER TABLE investor_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE investments ENABLE ROW LEVEL SECURITY;
ALTER TABLE investor_returns ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Investor select own profile" ON investor_profiles;
CREATE POLICY "Investor select own profile" ON investor_profiles
    FOR SELECT TO authenticated USING (user_id = auth.uid());

DROP POLICY IF EXISTS "Investor insert own profile" ON investor_profiles;

DROP POLICY IF EXISTS "Investor update own profile" ON investor_profiles;
CREATE POLICY "Investor update own profile" ON investor_profiles
    FOR UPDATE TO authenticated USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

DROP POLICY IF EXISTS "Investor select own investments" ON investments;
CREATE POLICY "Investor select own investments" ON investments
    FOR SELECT TO authenticated
    USING (investor_id IN (SELECT id FROM investor_profiles WHERE user_id = auth.uid()));

DROP POLICY IF EXISTS "Investor select own returns" ON investor_returns;
CREATE POLICY "Investor select own returns" ON investor_returns
    FOR SELECT TO authenticated
    USING (investor_id IN (SELECT id FROM investor_profiles WHERE user_id = auth.uid()));

REVOKE INSERT, UPDATE ON investor_profiles FROM authenticated;
GRANT UPDATE (full_name, phone, investor_type, bank_name, bank_account)
    ON investor_profiles TO authenticated;

CREATE OR REPLACE FUNCTION ensure_investor_profile()
RETURNS investor_profiles
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_profile investor_profiles%ROWTYPE;
    v_user RECORD;
BEGIN
    IF v_uid IS NULL THEN
        RAISE EXCEPTION 'Sesi login tidak ditemukan.';
    END IF;

    SELECT id, email, role, full_name, phone, is_verified INTO v_user FROM users WHERE id = v_uid;
    IF NOT FOUND OR v_user.role <> 'investor' THEN
        RAISE EXCEPTION 'Akun ini bukan akun investor.';
    END IF;

    SELECT * INTO v_profile FROM investor_profiles WHERE user_id = v_uid;
    IF FOUND THEN
        IF v_profile.is_verified IS DISTINCT FROM v_user.is_verified THEN
            UPDATE investor_profiles
               SET is_verified = v_user.is_verified,
                   updated_at = NOW()
             WHERE id = v_profile.id
            RETURNING * INTO v_profile;
        END IF;
        RETURN v_profile;
    END IF;

    INSERT INTO investor_profiles (user_id, full_name, email, phone, is_verified)
    VALUES (v_uid, v_user.full_name, v_user.email, v_user.phone, v_user.is_verified)
    RETURNING * INTO v_profile;

    RETURN v_profile;
END;
$$;

REVOKE ALL ON FUNCTION ensure_investor_profile() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION ensure_investor_profile() TO authenticated;

CREATE OR REPLACE FUNCTION fund_loan(p_loan_id UUID, p_amount BIGINT)
RETURNS investments
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_investor investor_profiles%ROWTYPE;
    v_verified BOOLEAN;
    v_loan loans%ROWTYPE;
    v_remaining BIGINT;
    v_new_funded BIGINT;
    v_investment investments%ROWTYPE;
    c_min_amount CONSTANT BIGINT := 100000;
    c_share CONSTANT NUMERIC := 0.5;
BEGIN
    IF v_uid IS NULL THEN
        RAISE EXCEPTION 'Sesi login tidak ditemukan.';
    END IF;

    SELECT * INTO v_investor FROM investor_profiles WHERE user_id = v_uid;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Profil investor tidak ditemukan.';
    END IF;
    SELECT is_verified INTO v_verified FROM users WHERE id = v_uid;
    IF NOT COALESCE(v_verified, false) THEN
        RAISE EXCEPTION 'Akun investor belum diverifikasi admin.';
    END IF;

    SELECT * INTO v_loan FROM loans WHERE id = p_loan_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pinjaman tidak ditemukan.';
    END IF;
    IF v_loan.status <> 'pending' THEN
        RAISE EXCEPTION 'Pinjaman ini sudah tidak membuka pendanaan.';
    END IF;

    v_remaining := v_loan.amount - COALESCE(v_loan.funded_amount, 0);
    IF v_remaining <= 0 THEN
        RAISE EXCEPTION 'Pinjaman ini sudah terpenuhi.';
    END IF;
    IF p_amount > v_remaining THEN
        RAISE EXCEPTION 'Nominal melebihi sisa kebutuhan pinjaman (maks %).', v_remaining;
    END IF;
    IF p_amount < LEAST(c_min_amount, v_remaining) THEN
        RAISE EXCEPTION 'Minimal pendanaan adalah %.', LEAST(c_min_amount, v_remaining);
    END IF;

    INSERT INTO investments (
        investor_id, loan_id, investment_code, amount, investor_share, annual_yield_rate
    ) VALUES (
        v_investor.id, v_loan.id,
        'INV-' || to_char(NOW(), 'YYYYMMDD') || '-' || substr(replace(gen_random_uuid()::text, '-', ''), 1, 6),
        p_amount, c_share, ROUND(v_loan.monthly_interest_rate * 12 * c_share, 4)
    ) RETURNING * INTO v_investment;

    v_new_funded := COALESCE(v_loan.funded_amount, 0) + p_amount;

    UPDATE loans
       SET funded_amount = v_new_funded,
           status = CASE WHEN v_new_funded >= amount THEN 'active' ELSE status END,
           updated_at = NOW()
     WHERE id = v_loan.id;

    IF v_new_funded >= v_loan.amount THEN
        UPDATE loan_installments
           SET due_date = (CURRENT_DATE + (30 * installment_number)),
               status = CASE WHEN installment_number = 1 THEN 'due_soon' ELSE 'pending' END,
               tag = CASE WHEN installment_number = 1 THEN 'Due Soon' ELSE 'Scheduled' END,
               updated_at = NOW()
         WHERE loan_id = v_loan.id AND status <> 'paid';
    END IF;

    UPDATE investor_profiles
       SET total_invested = total_invested + p_amount,
           updated_at = NOW()
     WHERE id = v_investor.id;

    RETURN v_investment;
END;
$$;

REVOKE ALL ON FUNCTION fund_loan(UUID, BIGINT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION fund_loan(UUID, BIGINT) TO authenticated;

CREATE OR REPLACE FUNCTION distribute_installment_to_investors()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_loan_funded BIGINT;
    r RECORD;
    v_principal BIGINT;
    v_yield BIGINT;
BEGIN
    SELECT COALESCE(funded_amount, 0) INTO v_loan_funded FROM loans WHERE id = NEW.loan_id;
    IF v_loan_funded <= 0 THEN
        RETURN NEW;
    END IF;

    FOR r IN
        SELECT id, investor_id, amount, investor_share
          FROM investments
         WHERE loan_id = NEW.loan_id AND status IN ('active', 'completed')
    LOOP
        v_principal := FLOOR(NEW.principal_amount::NUMERIC * r.amount / v_loan_funded);
        v_yield := FLOOR(NEW.service_fee::NUMERIC * r.investor_share * r.amount / v_loan_funded);

        INSERT INTO investor_returns (
            investment_id, investor_id, loan_id, installment_id, installment_number,
            amount, principal_amount, yield_amount
        ) VALUES (
            r.id, r.investor_id, NEW.loan_id, NEW.id, NEW.installment_number,
            v_principal + v_yield, v_principal, v_yield
        ) ON CONFLICT (investment_id, installment_id) DO NOTHING;

        IF FOUND THEN
            UPDATE investments
               SET returned_amount = returned_amount + v_principal + v_yield,
                   updated_at = NOW()
             WHERE id = r.id;

            UPDATE investor_profiles
               SET total_return = total_return + v_principal + v_yield,
                   updated_at = NOW()
             WHERE id = r.investor_id;
        END IF;
    END LOOP;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_distribute_installment ON loan_installments;
CREATE TRIGGER trg_distribute_installment
    AFTER UPDATE OF status ON loan_installments
    FOR EACH ROW
    WHEN (NEW.status = 'paid' AND OLD.status IS DISTINCT FROM 'paid')
    EXECUTE FUNCTION distribute_installment_to_investors();

CREATE OR REPLACE FUNCTION complete_investments_on_loan_paid()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    UPDATE investments
       SET status = 'completed', updated_at = NOW()
     WHERE loan_id = NEW.id AND status = 'active';
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_complete_investments ON loans;
CREATE TRIGGER trg_complete_investments
    AFTER UPDATE OF status ON loans
    FOR EACH ROW
    WHEN (NEW.status = 'paid' AND OLD.status IS DISTINCT FROM 'paid')
    EXECUTE FUNCTION complete_investments_on_loan_paid();
