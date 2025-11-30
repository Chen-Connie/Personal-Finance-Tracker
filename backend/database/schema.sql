CREATE TABLE "User" (
    UserID SERIAL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(255) UNIQUE NOT NULL,
    Password VARCHAR(255) NOT NULL,
    Currency CHAR(3) DEFAULT 'USD',
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT email_format CHECK (Email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

COMMENT ON TABLE "User" IS 'Stores user account information for authentication and preferences';
COMMENT ON COLUMN "User".UserID IS 'Primary key, auto-incrementing user identifier';
COMMENT ON COLUMN "User".Password IS 'Hashed password using bcrypt';
COMMENT ON COLUMN "User".Currency IS 'ISO 4217 currency code (e.g., USD, EUR, JPY)';


CREATE TABLE Category (
    CategoryID SERIAL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Type VARCHAR(10) NOT NULL CHECK (Type IN ('Income', 'Expense')),
    UserID INTEGER NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_category_user FOREIGN KEY (UserID) 
        REFERENCES "User"(UserID) ON DELETE CASCADE,
    CONSTRAINT unique_category_per_user UNIQUE (UserID, Name)
);

COMMENT ON TABLE Category IS 'User-defined categories for organizing income and expense transactions';
COMMENT ON COLUMN Category.Type IS 'Must be either Income or Expense';


CREATE TABLE Transaction (
    TransactionID SERIAL PRIMARY KEY,
    Amount NUMERIC(12, 2) NOT NULL CHECK (Amount > 0),
    Type VARCHAR(10) NOT NULL CHECK (Type IN ('Income', 'Expense')),
    Date DATE NOT NULL,
    PaymentMethod VARCHAR(50),
    Merchant VARCHAR(100),
    Notes TEXT,
    CategoryID INTEGER NOT NULL,
    UserID INTEGER NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_transaction_category FOREIGN KEY (CategoryID) 
        REFERENCES Category(CategoryID) ON DELETE RESTRICT,
    CONSTRAINT fk_transaction_user FOREIGN KEY (UserID) 
        REFERENCES "User"(UserID) ON DELETE CASCADE
);

COMMENT ON TABLE Transaction IS 'Records all financial transactions with details';
COMMENT ON COLUMN Transaction.Amount IS 'Transaction amount in user currency, must be positive. Using NUMERIC for exact decimal precision.';
COMMENT ON COLUMN Transaction.Type IS 'Must match the category type (Income or Expense)';


CREATE TABLE Budget (
    BudgetID SERIAL PRIMARY KEY,
    Month DATE NOT NULL,
    AmountLimit NUMERIC(12, 2) NOT NULL CHECK (AmountLimit > 0),
    CategoryID INTEGER,
    UserID INTEGER NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_budget_category FOREIGN KEY (CategoryID) 
        REFERENCES Category(CategoryID) ON DELETE CASCADE,
    CONSTRAINT fk_budget_user FOREIGN KEY (UserID) 
        REFERENCES "User"(UserID) ON DELETE CASCADE,
    CONSTRAINT unique_budget_per_month UNIQUE (UserID, Month, CategoryID)
);

COMMENT ON TABLE Budget IS 'Monthly budget limits set by users for spending control';
COMMENT ON COLUMN Budget.Month IS 'Stored as first day of month (e.g., 2025-11-01)';
COMMENT ON COLUMN Budget.CategoryID IS 'NULL indicates overall monthly budget, otherwise category-specific';


CREATE TABLE Report (
    ReportID SERIAL PRIMARY KEY,
    UserID INTEGER NOT NULL,
    Month DATE NOT NULL,
    TotalIncome NUMERIC(12, 2) DEFAULT 0,
    TotalExpense NUMERIC(12, 2) DEFAULT 0,
    Savings NUMERIC(12, 2) DEFAULT 0,
    LastUpdated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_report_user FOREIGN KEY (UserID) 
        REFERENCES "User"(UserID) ON DELETE CASCADE,
    CONSTRAINT unique_report_per_month UNIQUE (UserID, Month),
    CONSTRAINT savings_calculation CHECK (Savings = TotalIncome - TotalExpense)
);

COMMENT ON TABLE Report IS 'Automatically generated monthly financial summary reports';
COMMENT ON COLUMN Report.Savings IS 'Calculated as TotalIncome - TotalExpense, enforced by CHECK constraint';




CREATE INDEX idx_transaction_date ON Transaction(Date);


CREATE INDEX idx_transaction_user_category ON Transaction(UserID, CategoryID);


CREATE INDEX idx_transaction_type ON Transaction(Type);


CREATE INDEX idx_budget_month ON Budget(Month);


CREATE INDEX idx_report_month ON Report(UserID, Month);


CREATE INDEX idx_category_user ON Category(UserID);


CREATE OR REPLACE FUNCTION update_monthly_report()
RETURNS TRIGGER AS $$
DECLARE
    report_month DATE;
    user_id_val INTEGER;
    total_inc NUMERIC(12, 2);
    total_exp NUMERIC(12, 2);
    savings_val NUMERIC(12, 2);
BEGIN
    
    IF TG_OP = 'DELETE' THEN
        user_id_val := OLD.UserID;
        report_month := DATE_TRUNC('month', OLD.Date);
    ELSE
        user_id_val := NEW.UserID;
        report_month := DATE_TRUNC('month', NEW.Date);
    END IF;
    

    SELECT 
        COALESCE(SUM(CASE WHEN Type = 'Income' THEN Amount ELSE 0 END), 0),
        COALESCE(SUM(CASE WHEN Type = 'Expense' THEN Amount ELSE 0 END), 0)
    INTO total_inc, total_exp
    FROM Transaction
    WHERE UserID = user_id_val 
        AND DATE_TRUNC('month', Date) = report_month;
    
    savings_val := total_inc - total_exp;
    
    INSERT INTO Report (UserID, Month, TotalIncome, TotalExpense, Savings, LastUpdated)
    VALUES (user_id_val, report_month, total_inc, total_exp, savings_val, CURRENT_TIMESTAMP)
    ON CONFLICT (UserID, Month) 
    DO UPDATE SET 
        TotalIncome = EXCLUDED.TotalIncome,
        TotalExpense = EXCLUDED.TotalExpense,
        Savings = EXCLUDED.Savings,
        LastUpdated = CURRENT_TIMESTAMP;
    
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION update_monthly_report() IS 'Automatically updates monthly report when transactions are added, modified, or deleted';

CREATE TRIGGER trigger_update_report_on_transaction
AFTER INSERT OR UPDATE OR DELETE ON Transaction
FOR EACH ROW
EXECUTE FUNCTION update_monthly_report();


CREATE OR REPLACE FUNCTION create_default_categories()
RETURNS TRIGGER AS $$
BEGIN
 
    INSERT INTO Category (Name, Type, UserID)
    VALUES ('Uncategorized', 'Expense', NEW.UserID);
    
  
    INSERT INTO Category (Name, Type, UserID)
    VALUES ('Other Income', 'Income', NEW.UserID);
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION create_default_categories() IS 'Creates default categories when a new user is registered';

CREATE TRIGGER trigger_create_default_categories
AFTER INSERT ON "User"
FOR EACH ROW
EXECUTE FUNCTION create_default_categories();


CREATE OR REPLACE FUNCTION update_transaction_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.UpdatedAt = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trigger_update_transaction_timestamp
BEFORE UPDATE ON Transaction
FOR EACH ROW
EXECUTE FUNCTION update_transaction_timestamp();

DO $$ 
BEGIN 
    RAISE NOTICE 'Personal Finance Tracker schema created successfully!';
    RAISE NOTICE 'Tables: User, Category, Transaction, Budget, Report';
    RAISE NOTICE 'Indexes: 6 performance indexes created';
    RAISE NOTICE 'Triggers: 3 automatic triggers activated';
END $$;
