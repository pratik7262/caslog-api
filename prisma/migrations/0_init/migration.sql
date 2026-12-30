-- 1. Schema creation
CREATE SCHEMA IF NOT EXISTS "pgcashlog";
SET search_path TO "pgcashlog";

-- 2. Table creation
CREATE TABLE "pgcashlog"."accounts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "bank_name" VARCHAR(100) NOT NULL,
    "account_last4" CHAR(4) NOT NULL,
    "account_name" VARCHAR(100) NOT NULL,
    "opening_balance" BIGINT NOT NULL,
    "balance" BIGINT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "closed_at" TIMESTAMPTZ(6)
);

CREATE TABLE "pgcashlog"."budgets" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "category_id" UUID NOT NULL,
    "amount" BIGINT NOT NULL,
    "month" SMALLINT NOT NULL,
    "year" SMALLINT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE "pgcashlog"."categories" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID,
    "name" VARCHAR(100) NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE "pgcashlog"."expenses" (
    "transaction_id" UUID NOT NULL,
    "amount" BIGINT NOT NULL,
    "category_id" UUID NOT NULL,
    "description" VARCHAR(255),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE "pgcashlog"."incomes" (
    "transaction_id" UUID NOT NULL,
    "amount" BIGINT NOT NULL,
    "category_id" UUID,
    "description" VARCHAR(255),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE "pgcashlog"."transactions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "account_id" UUID NOT NULL,
    "type" VARCHAR(10) NOT NULL,
    "transaction_date" TIMESTAMPTZ(6) NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE "pgcashlog"."users" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "full_name" VARCHAR(150) NOT NULL,
    "email" VARCHAR(255) NOT NULL,
    "password_hash" VARCHAR(255) NOT NULL,
    "email_verified_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMPTZ(6)
);

-- 3. Primary keys and indexes
ALTER TABLE "pgcashlog"."accounts" ADD CONSTRAINT "accounts_pkey" PRIMARY KEY ("id");
ALTER TABLE "pgcashlog"."budgets" ADD CONSTRAINT "budgets_pkey" PRIMARY KEY ("id");
ALTER TABLE "pgcashlog"."categories" ADD CONSTRAINT "categories_pkey" PRIMARY KEY ("id");
ALTER TABLE "pgcashlog"."expenses" ADD CONSTRAINT "expenses_pkey" PRIMARY KEY ("transaction_id");
ALTER TABLE "pgcashlog"."incomes" ADD CONSTRAINT "incomes_pkey" PRIMARY KEY ("transaction_id");
ALTER TABLE "pgcashlog"."transactions" ADD CONSTRAINT "transactions_pkey" PRIMARY KEY ("id");
ALTER TABLE "pgcashlog"."users" ADD CONSTRAINT "users_pkey" PRIMARY KEY ("id");

CREATE INDEX "idx_accounts_user_id" ON "pgcashlog"."accounts"("user_id");
CREATE INDEX "idx_budgets_category_id" ON "pgcashlog"."budgets"("category_id");
CREATE INDEX "idx_budgets_user_year_month" ON "pgcashlog"."budgets"("user_id", "year", "month");
CREATE UNIQUE INDEX "uq_user_category_month_year" ON "pgcashlog"."budgets"("user_id", "category_id", "month", "year");
CREATE INDEX "idx_expenses_category_id" ON "pgcashlog"."expenses"("category_id");
CREATE INDEX "idx_incomes_category_id" ON "pgcashlog"."incomes"("category_id");
CREATE INDEX "idx_transactions_account_date" ON "pgcashlog"."transactions"("account_id", "transaction_date");

-- 4. Foreign keys
ALTER TABLE "pgcashlog"."accounts" ADD CONSTRAINT "accounts_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "pgcashlog"."users"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "pgcashlog"."budgets" ADD CONSTRAINT "budgets_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "pgcashlog"."categories"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "pgcashlog"."budgets" ADD CONSTRAINT "budgets_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "pgcashlog"."users"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "pgcashlog"."categories" ADD CONSTRAINT "categories_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "pgcashlog"."users"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "pgcashlog"."expenses" ADD CONSTRAINT "expenses_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "pgcashlog"."categories"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "pgcashlog"."expenses" ADD CONSTRAINT "expenses_transaction_id_fkey" FOREIGN KEY ("transaction_id") REFERENCES "pgcashlog"."transactions"("id") ON DELETE CASCADE ON UPDATE NO ACTION;
ALTER TABLE "pgcashlog"."incomes" ADD CONSTRAINT "incomes_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "pgcashlog"."categories"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
ALTER TABLE "pgcashlog"."incomes" ADD CONSTRAINT "incomes_transaction_id_fkey" FOREIGN KEY ("transaction_id") REFERENCES "pgcashlog"."transactions"("id") ON DELETE CASCADE ON UPDATE NO ACTION;
ALTER TABLE "pgcashlog"."transactions" ADD CONSTRAINT "transactions_account_id_fkey" FOREIGN KEY ("account_id") REFERENCES "pgcashlog"."accounts"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- 5. CHECK constraints
ALTER TABLE "pgcashlog"."accounts" ADD CONSTRAINT "chk_accounts_balance" CHECK ("balance" >= 0);
ALTER TABLE "pgcashlog"."accounts" ADD CONSTRAINT "chk_accounts_last4" CHECK ("account_last4" ~ '^[0-9]{4}$');
ALTER TABLE "pgcashlog"."accounts" ADD CONSTRAINT "chk_accounts_opening_balance" CHECK ("opening_balance" >= 0);
ALTER TABLE "pgcashlog"."accounts" ADD CONSTRAINT "chk_closed_account_zero_balance" CHECK ("closed_at" IS NULL OR "balance" = 0);
ALTER TABLE "pgcashlog"."transactions" ADD CONSTRAINT "chk_transactions_type" CHECK ("type" IN ('INCOME', 'EXPENSE'));
ALTER TABLE "pgcashlog"."budgets" ADD CONSTRAINT "chk_budgets_amount" CHECK ("amount" > 0);
ALTER TABLE "pgcashlog"."budgets" ADD CONSTRAINT "chk_budgets_month" CHECK ("month" >= 1 AND "month" <= 12);
ALTER TABLE "pgcashlog"."budgets" ADD CONSTRAINT "chk_budgets_year" CHECK ("year" >= 2000 AND "year" <= 2100);
ALTER TABLE "pgcashlog"."expenses" ADD CONSTRAINT "chk_expenses_amount" CHECK ("amount" > 0);
ALTER TABLE "pgcashlog"."incomes" ADD CONSTRAINT "chk_incomes_amount" CHECK ("amount" > 0);

-- 6. Partial and expression indexes
CREATE UNIQUE INDEX "uq_users_email_lower" ON "pgcashlog"."users" (LOWER("email"));
CREATE UNIQUE INDEX "uq_accounts_active_bank" ON "pgcashlog"."accounts" ("user_id", LOWER("bank_name"), "account_last4") WHERE "closed_at" IS NULL;
CREATE UNIQUE INDEX "uq_common_categories_name" ON "pgcashlog"."categories" (LOWER("name")) WHERE "user_id" IS NULL;
CREATE UNIQUE INDEX "uq_user_categories_name" ON "pgcashlog"."categories" ("user_id", LOWER("name")) WHERE "user_id" IS NOT NULL;

-- 7. updated_at trigger function and triggers
CREATE OR REPLACE FUNCTION pgcashlog.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$function$;

CREATE TRIGGER "trg_users_updated_at" BEFORE UPDATE ON "pgcashlog"."users"
FOR EACH ROW EXECUTE FUNCTION pgcashlog.set_updated_at();
CREATE TRIGGER "trg_accounts_updated_at" BEFORE UPDATE ON "pgcashlog"."accounts"
FOR EACH ROW EXECUTE FUNCTION pgcashlog.set_updated_at();
CREATE TRIGGER "trg_categories_updated_at" BEFORE UPDATE ON "pgcashlog"."categories"
FOR EACH ROW EXECUTE FUNCTION pgcashlog.set_updated_at();
CREATE TRIGGER "trg_transactions_updated_at" BEFORE UPDATE ON "pgcashlog"."transactions"
FOR EACH ROW EXECUTE FUNCTION pgcashlog.set_updated_at();
CREATE TRIGGER "trg_budgets_updated_at" BEFORE UPDATE ON "pgcashlog"."budgets"
FOR EACH ROW EXECUTE FUNCTION pgcashlog.set_updated_at();
CREATE TRIGGER "trg_expenses_updated_at" BEFORE UPDATE ON "pgcashlog"."expenses"
FOR EACH ROW EXECUTE FUNCTION pgcashlog.set_updated_at();
CREATE TRIGGER "trg_incomes_updated_at" BEFORE UPDATE ON "pgcashlog"."incomes"
FOR EACH ROW EXECUTE FUNCTION pgcashlog.set_updated_at();

-- 8. Category name conflict function and trigger
CREATE OR REPLACE FUNCTION pgcashlog.prevent_category_name_conflict()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    PERFORM pg_advisory_xact_lock(74021, 1);

    IF EXISTS (
        SELECT 1
        FROM pgcashlog.categories c
        WHERE LOWER(c.name) = LOWER(NEW.name)
          AND c.id <> NEW.id
          AND (
              (NEW.user_id IS NULL AND c.user_id IS NOT NULL)
              OR
              (NEW.user_id IS NOT NULL AND c.user_id IS NULL)
          )
    ) THEN
        RAISE EXCEPTION
            'Category name conflicts with an existing common or custom category: %',
            NEW.name;
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER "trg_category_name_conflict"
BEFORE INSERT OR UPDATE OF "name", "user_id" ON "pgcashlog"."categories"
FOR EACH ROW EXECUTE FUNCTION pgcashlog.prevent_category_name_conflict();

-- 9. Transaction/detail consistency functions and triggers
CREATE OR REPLACE FUNCTION pgcashlog.prevent_transaction_id_change()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
    RAISE EXCEPTION 'Transaction IDs cannot be changed';
END;
$function$;

CREATE OR REPLACE FUNCTION pgcashlog.check_transaction_detail_consistency()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
DECLARE
    v_transaction_ids UUID[];
    v_transaction_id UUID;
    v_type VARCHAR(10);
    v_expense_count INTEGER;
    v_income_count INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'transactions' THEN
        IF TG_OP = 'DELETE' THEN
            v_transaction_ids := ARRAY[OLD.id];
        ELSE
            v_transaction_ids := ARRAY[NEW.id];
        END IF;
    ELSE
        IF TG_OP = 'INSERT' THEN
            v_transaction_ids := ARRAY[NEW.transaction_id];
        ELSIF TG_OP = 'DELETE' THEN
            v_transaction_ids := ARRAY[OLD.transaction_id];
        ELSE
            v_transaction_ids := ARRAY[OLD.transaction_id, NEW.transaction_id];
        END IF;
    END IF;

    FOREACH v_transaction_id IN ARRAY v_transaction_ids
    LOOP
        SELECT type
        INTO v_type
        FROM pgcashlog.transactions
        WHERE id = v_transaction_id;

        IF NOT FOUND THEN
            CONTINUE;
        END IF;

        SELECT COUNT(*)
        INTO v_expense_count
        FROM pgcashlog.expenses
        WHERE transaction_id = v_transaction_id;

        SELECT COUNT(*)
        INTO v_income_count
        FROM pgcashlog.incomes
        WHERE transaction_id = v_transaction_id;

        IF v_type = 'EXPENSE' THEN
            IF v_expense_count <> 1 OR v_income_count <> 0 THEN
                RAISE EXCEPTION
                    'Transaction % must have exactly one expense detail and no income detail',
                    v_transaction_id;
            END IF;
        ELSIF v_type = 'INCOME' THEN
            IF v_income_count <> 1 OR v_expense_count <> 0 THEN
                RAISE EXCEPTION
                    'Transaction % must have exactly one income detail and no expense detail',
                    v_transaction_id;
            END IF;
        END IF;
    END LOOP;

    RETURN NULL;
END;
$function$;

CREATE TRIGGER "trg_transactions_immutable_id"
BEFORE UPDATE OF "id" ON "pgcashlog"."transactions"
FOR EACH ROW WHEN (OLD.id IS DISTINCT FROM NEW.id)
EXECUTE FUNCTION pgcashlog.prevent_transaction_id_change();
CREATE TRIGGER "trg_expenses_immutable_transaction_id"
BEFORE UPDATE OF "transaction_id" ON "pgcashlog"."expenses"
FOR EACH ROW WHEN (OLD.transaction_id IS DISTINCT FROM NEW.transaction_id)
EXECUTE FUNCTION pgcashlog.prevent_transaction_id_change();
CREATE TRIGGER "trg_incomes_immutable_transaction_id"
BEFORE UPDATE OF "transaction_id" ON "pgcashlog"."incomes"
FOR EACH ROW WHEN (OLD.transaction_id IS DISTINCT FROM NEW.transaction_id)
EXECUTE FUNCTION pgcashlog.prevent_transaction_id_change();

CREATE CONSTRAINT TRIGGER "trg_transaction_detail_consistency"
AFTER INSERT OR UPDATE OR DELETE ON "pgcashlog"."transactions"
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION pgcashlog.check_transaction_detail_consistency();
CREATE CONSTRAINT TRIGGER "trg_expense_detail_consistency"
AFTER INSERT OR UPDATE OR DELETE ON "pgcashlog"."expenses"
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION pgcashlog.check_transaction_detail_consistency();
CREATE CONSTRAINT TRIGGER "trg_income_detail_consistency"
AFTER INSERT OR UPDATE OR DELETE ON "pgcashlog"."incomes"
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION pgcashlog.check_transaction_detail_consistency();
