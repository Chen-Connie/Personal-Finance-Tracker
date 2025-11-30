DROP TABLE IF EXISTS Report CASCADE;
DROP TABLE IF EXISTS Budget CASCADE;
DROP TABLE IF EXISTS Transaction CASCADE;
DROP TABLE IF EXISTS Category CASCADE;
DROP TABLE IF EXISTS "User" CASCADE;

DROP TRIGGER IF EXISTS trigger_update_report_on_transaction ON Transaction;
DROP TRIGGER IF EXISTS trigger_create_default_categories ON "User";
DROP TRIGGER IF EXISTS trigger_update_transaction_timestamp ON Transaction;

DROP FUNCTION IF EXISTS update_monthly_report() CASCADE;
DROP FUNCTION IF EXISTS create_default_categories() CASCADE;
DROP FUNCTION IF EXISTS update_transaction_timestamp() CASCADE;

SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
    AND table_name IN ('User', 'Category', 'Transaction', 'Budget', 'Report')
ORDER BY table_name;

SELECT routine_name 
FROM information_schema.routines 
WHERE routine_schema = 'public' 
    AND routine_name IN ('update_monthly_report', 'create_default_categories', 'update_transaction_timestamp')
ORDER BY routine_name;

SELECT trigger_name 
FROM information_schema.triggers 
WHERE trigger_schema = 'public'
    AND trigger_name LIKE '%finance%' OR trigger_name LIKE '%transaction%'
ORDER BY trigger_name;

DO $$ 
BEGIN 
    RAISE NOTICE 'Database cleanup completed';
    RAISE NOTICE 'All tables, functions, and triggers removed.';
    RAISE NOTICE 'can now run schema.sql to recreate the database.';
END $$;

