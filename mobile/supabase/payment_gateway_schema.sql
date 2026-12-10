ALTER TABLE borrower_profiles
    ADD COLUMN IF NOT EXISTS bank_account TEXT,
    ADD COLUMN IF NOT EXISTS bank_name TEXT;

ALTER TABLE loan_installments
    ADD COLUMN IF NOT EXISTS late_fee_amount BIGINT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS overdue_marked_at TIMESTAMPTZ;

CREATE TABLE IF NOT EXISTS payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    installment_id UUID NOT NULL REFERENCES loan_installments(id) ON DELETE CASCADE,
    loan_id UUID NOT NULL REFERENCES loans(id) ON DELETE CASCADE,
    borrower_id UUID NOT NULL REFERENCES borrower_profiles(id) ON DELETE CASCADE,
    xendit_id TEXT UNIQUE,
    external_id TEXT UNIQUE NOT NULL,
    channel TEXT NOT NULL,
    payment_method TEXT,
    va_number TEXT,
    qr_string TEXT,
    invoice_url TEXT,
    principal_and_interest_amount BIGINT NOT NULL,
    late_fee_amount BIGINT NOT NULL DEFAULT 0,
    amount BIGINT NOT NULL CHECK (amount > 0),
    status TEXT NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'PAID', 'EXPIRED', 'FAILED')),
    expires_at TIMESTAMPTZ,
    paid_at TIMESTAMPTZ,
    raw_response JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS disbursements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    loan_id UUID UNIQUE NOT NULL REFERENCES loans(id) ON DELETE CASCADE,
    borrower_id UUID NOT NULL REFERENCES borrower_profiles(id) ON DELETE CASCADE,
    xendit_id TEXT UNIQUE,
    idempotency_key TEXT UNIQUE NOT NULL,
    amount BIGINT NOT NULL CHECK (amount > 0),
    bank_code TEXT NOT NULL,
    account_number TEXT NOT NULL,
    account_name TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'REQUESTED' CHECK (status IN ('REQUESTED', 'ACCEPTED', 'SUCCEEDED', 'FAILED')),
    failure_code TEXT,
    disbursed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS payouts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    investor_id UUID NOT NULL REFERENCES investor_profiles(id) ON DELETE CASCADE,
    xendit_id TEXT UNIQUE,
    idempotency_key TEXT UNIQUE NOT NULL,
    amount BIGINT NOT NULL CHECK (amount > 0),
    bank_code TEXT NOT NULL,
    account_number TEXT NOT NULL,
    account_name TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'REQUESTED' CHECK (status IN ('REQUESTED', 'ACCEPTED', 'SUCCEEDED', 'FAILED')),
    failure_code TEXT,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ledger_entries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    investor_id UUID NOT NULL REFERENCES investor_profiles(id) ON DELETE CASCADE,
    loan_id UUID REFERENCES loans(id) ON DELETE SET NULL,
    payment_id UUID REFERENCES payments(id) ON DELETE SET NULL,
    payout_id UUID REFERENCES payouts(id) ON DELETE SET NULL,
    entry_type TEXT NOT NULL CHECK (
        entry_type IN (
            'REPAYMENT_PRINCIPAL',
            'REPAYMENT_INTEREST',
            'REPAYMENT_LATE_FEE',
            'PLATFORM_FEE',
            'WITHDRAWAL',
            'WITHDRAWAL_REVERSAL'
        )
    ),
    amount BIGINT NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS webhook_events (
    id TEXT PRIMARY KEY,
    event_type TEXT,
    payload JSONB NOT NULL,
    processed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_payments_installment_id ON payments(installment_id);
CREATE INDEX IF NOT EXISTS idx_payments_loan_id ON payments(loan_id);
CREATE INDEX IF NOT EXISTS idx_payments_borrower_id ON payments(borrower_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON payments(status);
CREATE INDEX IF NOT EXISTS idx_disbursements_borrower_id ON disbursements(borrower_id);
CREATE INDEX IF NOT EXISTS idx_disbursements_status ON disbursements(status);
CREATE INDEX IF NOT EXISTS idx_payouts_investor_id ON payouts(investor_id);
CREATE INDEX IF NOT EXISTS idx_payouts_status ON payouts(status);
CREATE INDEX IF NOT EXISTS idx_ledger_entries_investor_created ON ledger_entries(investor_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_ledger_entries_payment_id ON ledger_entries(payment_id);
CREATE INDEX IF NOT EXISTS idx_ledger_entries_payout_id ON ledger_entries(payout_id);

CREATE OR REPLACE VIEW investor_balances
WITH (security_invoker = true) AS
SELECT
    investor_id,
    COALESCE(SUM(amount), 0)::BIGINT AS available_balance
FROM ledger_entries
GROUP BY investor_id;

GRANT SELECT ON payments TO authenticated;
GRANT SELECT ON disbursements TO authenticated;
GRANT SELECT ON payouts TO authenticated;
GRANT SELECT ON ledger_entries TO authenticated;
GRANT SELECT ON investor_balances TO authenticated;

ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE disbursements ENABLE ROW LEVEL SECURITY;
ALTER TABLE payouts ENABLE ROW LEVEL SECURITY;
ALTER TABLE ledger_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE webhook_events ENABLE ROW LEVEL SECURITY;

GRANT SELECT ON loan_installments TO authenticated;
ALTER TABLE loan_installments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public select loan_installments" ON loan_installments;
DROP POLICY IF EXISTS "Borrower select own loan_installments" ON loan_installments;
CREATE POLICY "Borrower select own loan_installments" ON loan_installments
    FOR SELECT TO authenticated
    USING (
        loan_id IN (
            SELECT l.id
              FROM loans l
              JOIN borrower_profiles bp ON bp.id = l.borrower_id
             WHERE bp.user_id = (select auth.uid())
        )
    );

GRANT SELECT ON public.borrower_profiles TO authenticated;
ALTER TABLE borrower_profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public select borrower_profiles" ON borrower_profiles;
DROP POLICY IF EXISTS "Borrower select own profile" ON borrower_profiles;
CREATE POLICY "Borrower select own profile" ON borrower_profiles
    FOR SELECT TO authenticated
    USING (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "Borrower update own profile" ON borrower_profiles;
CREATE POLICY "Borrower update own profile" ON borrower_profiles
    FOR UPDATE TO authenticated
    USING (user_id = (select auth.uid()))
    WITH CHECK (user_id = (select auth.uid()));
GRANT UPDATE (phone, bank_name, bank_account)
    ON borrower_profiles TO authenticated;

DROP POLICY IF EXISTS "Public update loan_installments" ON loan_installments;
REVOKE INSERT, UPDATE, DELETE ON loan_installments FROM authenticated;

DROP POLICY IF EXISTS "Borrower select own payments" ON payments;
CREATE POLICY "Borrower select own payments" ON payments
    FOR SELECT TO authenticated
    USING (borrower_id IN (SELECT id FROM borrower_profiles WHERE user_id = (select auth.uid())));

DROP POLICY IF EXISTS "Borrower select own disbursements" ON disbursements;
CREATE POLICY "Borrower select own disbursements" ON disbursements
    FOR SELECT TO authenticated
    USING (borrower_id IN (SELECT id FROM borrower_profiles WHERE user_id = (select auth.uid())));

DROP POLICY IF EXISTS "Investor select own payouts" ON payouts;
CREATE POLICY "Investor select own payouts" ON payouts
    FOR SELECT TO authenticated
    USING (investor_id IN (SELECT id FROM investor_profiles WHERE user_id = (select auth.uid())));

DROP POLICY IF EXISTS "Investor select own ledger" ON ledger_entries;
CREATE POLICY "Investor select own ledger" ON ledger_entries
    FOR SELECT TO authenticated
    USING (investor_id IN (SELECT id FROM investor_profiles WHERE user_id = (select auth.uid())));

DROP TRIGGER IF EXISTS trg_distribute_installment ON loan_installments;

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
    IF v_loan.status NOT IN ('pending', 'under_review', 'approved', 'approved_disburse') THEN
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
           status = CASE WHEN v_new_funded >= amount THEN 'funded' ELSE status END,
           updated_at = NOW()
     WHERE id = v_loan.id;

    UPDATE investor_profiles
       SET total_invested = total_invested + p_amount,
           updated_at = NOW()
     WHERE id = v_investor.id;

    RETURN v_investment;
END;
$$;

REVOKE ALL ON FUNCTION fund_loan(UUID, BIGINT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION fund_loan(UUID, BIGINT) TO authenticated;

CREATE OR REPLACE FUNCTION ensure_installment_late_fee(p_installment_id UUID)
RETURNS loan_installments
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_inst loan_installments%ROWTYPE;
    v_base BIGINT;
    v_late BIGINT;
BEGIN
    SELECT * INTO v_inst FROM loan_installments WHERE id = p_installment_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Cicilan tidak ditemukan.';
    END IF;

    IF v_inst.status IN ('pending', 'due_soon')
       AND v_inst.due_date < CURRENT_DATE
       AND v_inst.overdue_marked_at IS NULL THEN
        v_base := v_inst.principal_amount + v_inst.service_fee;
        v_late := ROUND(v_base * 0.10);
        UPDATE loan_installments
           SET late_fee_amount = v_late,
               amount = v_base + v_late,
               status = 'overdue',
               tag = 'Overdue',
               overdue_marked_at = NOW(),
               updated_at = NOW()
         WHERE id = v_inst.id
        RETURNING * INTO v_inst;
    END IF;

    RETURN v_inst;
END;
$$;

REVOKE ALL ON FUNCTION ensure_installment_late_fee(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION ensure_installment_late_fee(UUID) TO service_role;

CREATE OR REPLACE FUNCTION mark_overdue_installments()
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_count INTEGER := 0;
BEGIN
    WITH updated AS (
        UPDATE loan_installments
           SET late_fee_amount = ROUND((principal_amount + service_fee) * 0.10),
               amount = (principal_amount + service_fee) + ROUND((principal_amount + service_fee) * 0.10),
               status = 'overdue',
               tag = 'Overdue',
               overdue_marked_at = NOW(),
               updated_at = NOW()
         WHERE status IN ('pending', 'due_soon')
           AND due_date < CURRENT_DATE
           AND overdue_marked_at IS NULL
        RETURNING id
    )
    SELECT COUNT(*)::INTEGER INTO v_count FROM updated;

    UPDATE payments
       SET status = 'EXPIRED',
           updated_at = NOW()
     WHERE status = 'PENDING'
       AND expires_at IS NOT NULL
       AND expires_at < NOW();

    RETURN v_count;
END;
$$;

REVOKE ALL ON FUNCTION mark_overdue_installments() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION mark_overdue_installments() TO service_role;

CREATE OR REPLACE FUNCTION activate_loan_on_disbursement(
    p_loan_id UUID,
    p_xendit_id TEXT,
    p_disbursed_at TIMESTAMPTZ DEFAULT NOW()
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_loan loans%ROWTYPE;
    v_existing_count INTEGER;
    v_i INTEGER;
    v_base_principal BIGINT;
    v_rem_principal BIGINT;
    v_base_fee BIGINT;
    v_rem_fee BIGINT;
    v_principal BIGINT;
    v_fee BIGINT;
BEGIN
    SELECT * INTO v_loan FROM loans WHERE id = p_loan_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pinjaman tidak ditemukan.';
    END IF;

    UPDATE disbursements
       SET status = 'SUCCEEDED',
           xendit_id = COALESCE(NULLIF(p_xendit_id, ''), xendit_id),
           disbursed_at = COALESCE(disbursed_at, p_disbursed_at),
           updated_at = NOW()
     WHERE loan_id = p_loan_id;

    IF v_loan.status IN ('pending', 'funded') THEN
        UPDATE loans
           SET status = 'active',
               updated_at = NOW()
         WHERE id = p_loan_id;

        UPDATE borrower_profiles
           SET used_limit = used_limit + v_loan.amount,
               updated_at = NOW()
         WHERE id = v_loan.borrower_id;
    END IF;

    SELECT COUNT(*)::INTEGER INTO v_existing_count
      FROM loan_installments
     WHERE loan_id = p_loan_id;

    IF v_existing_count = 0 THEN
        v_base_principal := FLOOR(v_loan.amount::NUMERIC / v_loan.tenor_months);
        v_rem_principal := v_loan.amount - (v_base_principal * v_loan.tenor_months);
        v_base_fee := FLOOR(v_loan.interest_amount::NUMERIC / v_loan.tenor_months);
        v_rem_fee := v_loan.interest_amount - (v_base_fee * v_loan.tenor_months);

        FOR v_i IN 1..v_loan.tenor_months LOOP
            v_principal := v_base_principal + CASE WHEN v_i = v_loan.tenor_months THEN v_rem_principal ELSE 0 END;
            v_fee := v_base_fee + CASE WHEN v_i = v_loan.tenor_months THEN v_rem_fee ELSE 0 END;

            INSERT INTO loan_installments (
                loan_id, installment_number, total_installments, amount,
                principal_amount, service_fee, due_date, status, tag
            ) VALUES (
                p_loan_id, v_i, v_loan.tenor_months, v_principal + v_fee,
                v_principal, v_fee, (CURRENT_DATE + (30 * v_i)),
                CASE WHEN v_i = 1 THEN 'due_soon' ELSE 'pending' END,
                CASE WHEN v_i = 1 THEN 'Due Soon' ELSE 'Scheduled' END
            );
        END LOOP;
    ELSE
        UPDATE loan_installments
           SET due_date = (CURRENT_DATE + (30 * installment_number)),
               status = CASE WHEN installment_number = 1 THEN 'due_soon' ELSE 'pending' END,
               tag = CASE WHEN installment_number = 1 THEN 'Due Soon' ELSE 'Scheduled' END,
               updated_at = NOW()
         WHERE loan_id = p_loan_id AND status <> 'paid';
    END IF;
END;
$$;

REVOKE ALL ON FUNCTION activate_loan_on_disbursement(UUID, TEXT, TIMESTAMPTZ) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION activate_loan_on_disbursement(UUID, TEXT, TIMESTAMPTZ) TO service_role;

CREATE OR REPLACE FUNCTION process_installment_payment_settlement(
    p_installment_id UUID,
    p_payment_id UUID,
    p_payment_method TEXT,
    p_transaction_id TEXT,
    p_paid_at TIMESTAMPTZ DEFAULT NOW(),
    p_platform_fee_rate NUMERIC DEFAULT 0.02
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_inst loan_installments%ROWTYPE;
    v_loan loans%ROWTYPE;
    v_loan_funded BIGINT;
    v_total_paid BIGINT;
    v_platform_fee BIGINT;
    v_net_distributable BIGINT;
    v_principal_pool BIGINT;
    v_yield_pool BIGINT;
    v_remaining_principal BIGINT;
    v_remaining_yield BIGINT;
    v_inv_count INTEGER;
    v_idx INTEGER := 0;
    v_inv_principal BIGINT;
    v_inv_yield BIGINT;
    v_inv_total BIGINT;
    v_unpaid_count INTEGER;
    r RECORD;
BEGIN
    SELECT * INTO v_inst FROM loan_installments WHERE id = p_installment_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Cicilan tidak ditemukan.';
    END IF;

    IF p_payment_id IS NOT NULL THEN
        UPDATE payments
           SET status = 'PAID',
               payment_method = COALESCE(NULLIF(p_payment_method, ''), payment_method),
               paid_at = COALESCE(paid_at, p_paid_at),
               updated_at = NOW()
         WHERE id = p_payment_id AND status <> 'PAID';
    END IF;

    IF v_inst.status = 'paid' THEN
        RETURN;
    END IF;

    UPDATE loan_installments
       SET status = 'paid',
           paid_date = COALESCE(p_paid_at, NOW()),
           payment_method = COALESCE(NULLIF(p_payment_method, ''), payment_method),
           transaction_id = COALESCE(NULLIF(p_transaction_id, ''), transaction_id),
           note = 'Paid via ' || COALESCE(NULLIF(p_payment_method, ''), 'Xendit'),
           tag = CASE WHEN COALESCE(v_inst.late_fee_amount, 0) > 0 THEN 'Paid Late' ELSE 'On Time' END,
           updated_at = NOW()
     WHERE id = v_inst.id;

    SELECT * INTO v_loan FROM loans WHERE id = v_inst.loan_id FOR UPDATE;

    SELECT COUNT(*)::INTEGER INTO v_unpaid_count
      FROM loan_installments
     WHERE loan_id = v_inst.loan_id AND status <> 'paid';

    UPDATE loans
       SET repaid_amount = COALESCE(repaid_amount, 0) + v_inst.amount,
           repaid_installments = COALESCE(repaid_installments, 0) + 1,
           status = CASE WHEN v_unpaid_count = 0 THEN 'paid' ELSE status END,
           updated_at = NOW()
     WHERE id = v_inst.loan_id;

    IF v_unpaid_count = 0 THEN
        UPDATE investments
           SET status = 'completed',
               updated_at = NOW()
         WHERE loan_id = v_inst.loan_id AND status = 'active';
    END IF;

    v_loan_funded := COALESCE(v_loan.funded_amount, 0);
    IF v_loan_funded <= 0 THEN
        RETURN;
    END IF;

    v_total_paid := v_inst.amount;
    v_platform_fee := ROUND(v_total_paid * COALESCE(p_platform_fee_rate, 0.02));
    v_net_distributable := GREATEST(v_total_paid - v_platform_fee, 0);

    v_principal_pool := LEAST(v_inst.principal_amount, v_net_distributable);
    v_yield_pool := GREATEST(v_net_distributable - v_principal_pool, 0);
    v_remaining_principal := v_principal_pool;
    v_remaining_yield := v_yield_pool;

    SELECT COUNT(*)::INTEGER INTO v_inv_count
      FROM investments
     WHERE loan_id = v_inst.loan_id AND status IN ('active', 'completed');

    FOR r IN
        SELECT id, investor_id, amount
          FROM investments
         WHERE loan_id = v_inst.loan_id AND status IN ('active', 'completed')
         ORDER BY amount DESC, created_at ASC
    LOOP
        v_idx := v_idx + 1;
        IF v_idx = v_inv_count THEN
            v_inv_principal := v_remaining_principal;
            v_inv_yield := v_remaining_yield;
        ELSE
            v_inv_principal := FLOOR(v_principal_pool::NUMERIC * r.amount / v_loan_funded);
            v_inv_yield := FLOOR(v_yield_pool::NUMERIC * r.amount / v_loan_funded);
            v_remaining_principal := v_remaining_principal - v_inv_principal;
            v_remaining_yield := v_remaining_yield - v_inv_yield;
        END IF;

        v_inv_total := v_inv_principal + v_inv_yield;

        INSERT INTO investor_returns (
            investment_id, investor_id, loan_id, installment_id, installment_number,
            amount, principal_amount, yield_amount, status, received_at
        ) VALUES (
            r.id, r.investor_id, v_inst.loan_id, v_inst.id, v_inst.installment_number,
            v_inv_total, v_inv_principal, v_inv_yield, 'settled', COALESCE(p_paid_at, NOW())
        ) ON CONFLICT (investment_id, installment_id) DO NOTHING;

        IF FOUND THEN
            UPDATE investments
               SET returned_amount = returned_amount + v_inv_total,
                   updated_at = NOW()
             WHERE id = r.id;

            UPDATE investor_profiles
               SET total_return = total_return + v_inv_total,
                   updated_at = NOW()
             WHERE id = r.investor_id;

            IF v_inv_principal > 0 THEN
                INSERT INTO ledger_entries (
                    investor_id, loan_id, payment_id, entry_type, amount, description
                ) VALUES (
                    r.investor_id, v_inst.loan_id, p_payment_id, 'REPAYMENT_PRINCIPAL',
                    v_inv_principal,
                    'Pokok cicilan #' || v_inst.installment_number || ' (' || v_loan.loan_code || ')'
                );
            END IF;

            IF v_inv_yield > 0 THEN
                INSERT INTO ledger_entries (
                    investor_id, loan_id, payment_id, entry_type, amount, description
                ) VALUES (
                    r.investor_id, v_inst.loan_id, p_payment_id, 'REPAYMENT_INTEREST',
                    v_inv_yield,
                    'Imbal hasil cicilan #' || v_inst.installment_number || ' (' || v_loan.loan_code || ')'
                );
            END IF;
        END IF;
    END LOOP;
END;
$$;

REVOKE ALL ON FUNCTION process_installment_payment_settlement(UUID, UUID, TEXT, TEXT, TIMESTAMPTZ, NUMERIC) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION process_installment_payment_settlement(UUID, UUID, TEXT, TEXT, TIMESTAMPTZ, NUMERIC) TO service_role;

CREATE OR REPLACE FUNCTION request_investor_payout_debit(
    p_investor_id UUID,
    p_amount BIGINT,
    p_idempotency_key TEXT,
    p_bank_code TEXT,
    p_account_number TEXT,
    p_account_name TEXT
)
RETURNS payouts
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_balance BIGINT;
    v_payout payouts%ROWTYPE;
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Nominal penarikan harus lebih dari 0.';
    END IF;

    PERFORM 1 FROM investor_profiles WHERE id = p_investor_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Profil investor tidak ditemukan.';
    END IF;

    SELECT * INTO v_payout FROM payouts WHERE idempotency_key = p_idempotency_key;
    IF FOUND THEN
        RETURN v_payout;
    END IF;

    SELECT COALESCE(SUM(amount), 0)::BIGINT INTO v_balance
      FROM ledger_entries
     WHERE investor_id = p_investor_id;

    IF v_balance < p_amount THEN
        RAISE EXCEPTION 'Saldo tersedia (%) tidak mencukupi untuk penarikan (%).', v_balance, p_amount;
    END IF;

    INSERT INTO payouts (
        investor_id, idempotency_key, amount, bank_code, account_number, account_name, status
    ) VALUES (
        p_investor_id, p_idempotency_key, p_amount, p_bank_code, p_account_number, p_account_name, 'REQUESTED'
    ) RETURNING * INTO v_payout;

    INSERT INTO ledger_entries (
        investor_id, payout_id, entry_type, amount, description
    ) VALUES (
        p_investor_id, v_payout.id, 'WITHDRAWAL', -p_amount,
        'Penarikan dana ke ' || p_bank_code || ' ' || p_account_number
    );

    RETURN v_payout;
END;
$$;

REVOKE ALL ON FUNCTION request_investor_payout_debit(UUID, BIGINT, TEXT, TEXT, TEXT, TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION request_investor_payout_debit(UUID, BIGINT, TEXT, TEXT, TEXT, TEXT) TO service_role;

CREATE OR REPLACE FUNCTION finalize_payout_webhook(
    p_payout_id UUID,
    p_xendit_id TEXT,
    p_status TEXT,
    p_failure_code TEXT DEFAULT NULL
)
RETURNS payouts
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_payout payouts%ROWTYPE;
BEGIN
    SELECT * INTO v_payout FROM payouts WHERE id = p_payout_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Payout tidak ditemukan.';
    END IF;

    IF v_payout.status IN ('SUCCEEDED', 'FAILED') THEN
        RETURN v_payout;
    END IF;

    UPDATE payouts
       SET status = p_status,
           xendit_id = COALESCE(NULLIF(p_xendit_id, ''), xendit_id),
           failure_code = COALESCE(NULLIF(p_failure_code, ''), failure_code),
           completed_at = CASE WHEN p_status IN ('SUCCEEDED', 'FAILED') THEN NOW() ELSE completed_at END,
           updated_at = NOW()
     WHERE id = v_payout.id
    RETURNING * INTO v_payout;

    IF p_status = 'FAILED' THEN
        INSERT INTO ledger_entries (
            investor_id, payout_id, entry_type, amount, description
        ) VALUES (
            v_payout.investor_id, v_payout.id, 'WITHDRAWAL_REVERSAL', v_payout.amount,
            'Pengembalian dana gagal cair (' || COALESCE(NULLIF(p_failure_code, ''), 'FAILED') || ')'
        );
    END IF;

    RETURN v_payout;
END;
$$;

REVOKE ALL ON FUNCTION finalize_payout_webhook(UUID, TEXT, TEXT, TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION finalize_payout_webhook(UUID, TEXT, TEXT, TEXT) TO service_role;
