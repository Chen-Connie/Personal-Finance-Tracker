INSERT INTO "User" (Name, Email, Password, Currency) VALUES
('Alice Johnson', 'alice.johnson@email.com', '$2b$10$rH8QnX8X8X8X8X8X8X8X8uKZJYzqvW8nH7X5vL9aE2mT4dN6hP8vK', 'USD'),
('Bob Smith', 'bob.smith@email.com', '$2b$10$aB9YnX8X8X8X8X8X8X8X8uLMNOPqrW8nH7X5vL9aE2mT4dN6hP8vL', 'USD'),
('Carol Martinez', 'carol.martinez@email.com', '$2b$10$cD3YnX8X8X8X8X8X8X8X8uQRSTUvW8nH7X5vL9aE2mT4dN6hP8vM', 'EUR'),
('David Lee', 'david.lee@email.com', '$2b$10$eF5YnX8X8X8X8X8X8X8X8uVWXYZabW8nH7X5vL9aE2mT4dN6hP8vN', 'USD');

INSERT INTO Category (Name, Type, UserID) VALUES
('Salary', 'Income', 1),
('Freelance', 'Income', 1),
('Groceries', 'Expense', 1),
('Rent', 'Expense', 1),
('Transportation', 'Expense', 1),
('Entertainment', 'Expense', 1),
('Utilities', 'Expense', 1),
('Healthcare', 'Expense', 1);


INSERT INTO Category (Name, Type, UserID) VALUES
('Salary', 'Income', 2),
('Investment Returns', 'Income', 2),
('Rent', 'Expense', 2),
('Groceries', 'Expense', 2),
('Dining Out', 'Expense', 2),
('Gym Membership', 'Expense', 2),
('Shopping', 'Expense', 2),
('Entertainment', 'Expense', 2);


INSERT INTO Category (Name, Type, UserID) VALUES
('Salary', 'Income', 3),
('Bonus', 'Income', 3),
('Mortgage', 'Expense', 3),
('Groceries', 'Expense', 3),
('Education', 'Expense', 3),
('Insurance', 'Expense', 3);


INSERT INTO Category (Name, Type, UserID) VALUES
('Salary', 'Income', 4),
('Side Business', 'Income', 4),
('Rent', 'Expense', 4),
('Groceries', 'Expense', 4),
('Car Payment', 'Expense', 4),
('Gas', 'Expense', 4);



CREATE OR REPLACE FUNCTION get_category_id(user_id_param INTEGER, category_name_param VARCHAR)
RETURNS INTEGER AS $$
DECLARE
    cat_id INTEGER;
BEGIN
    SELECT CategoryID INTO cat_id
    FROM Category
    WHERE UserID = user_id_param AND Name = category_name_param
    LIMIT 1;
    RETURN cat_id;
END;
$$ LANGUAGE plpgsql;

-- Alice's October Transactions
INSERT INTO Transaction (Amount, Type, Date, PaymentMethod, Merchant, Notes, CategoryID, UserID) VALUES
(4500.00, 'Income', '2025-10-01', 'Direct Deposit', 'TechCorp Inc', 'Monthly salary', get_category_id(1, 'Salary'), 1),
(850.00, 'Income', '2025-10-15', 'Bank Transfer', 'FreelanceClient', 'Website design project', get_category_id(1, 'Freelance'), 1),
(1200.00, 'Expense', '2025-10-01', 'Bank Transfer', 'City Apartments', 'October rent', get_category_id(1, 'Rent'), 1),
(156.78, 'Expense', '2025-10-05', 'Credit Card', 'Whole Foods', 'Weekly groceries', get_category_id(1, 'Groceries'), 1),
(45.30, 'Expense', '2025-10-07', 'Debit Card', 'Metro Transit', 'Monthly bus pass', get_category_id(1, 'Transportation'), 1),
(89.99, 'Expense', '2025-10-10', 'Credit Card', 'Netflix & Spotify', 'Entertainment subscriptions', get_category_id(1, 'Entertainment'), 1),
(142.50, 'Expense', '2025-10-12', 'Credit Card', 'Safeway', 'Groceries', get_category_id(1, 'Groceries'), 1),
(120.00, 'Expense', '2025-10-14', 'Debit Card', 'City Utilities', 'Electricity and water', get_category_id(1, 'Utilities'), 1),
(75.00, 'Expense', '2025-10-18', 'Credit Card', 'Cinema Plus', 'Movie tickets and dinner', get_category_id(1, 'Entertainment'), 1),
(180.25, 'Expense', '2025-10-22', 'Credit Card', 'Trader Joes', 'Groceries', get_category_id(1, 'Groceries'), 1),
(200.00, 'Expense', '2025-10-25', 'Debit Card', 'HealthFirst Clinic', 'Doctor visit copay', get_category_id(1, 'Healthcare'), 1);

-- Bob's October Transactions
INSERT INTO Transaction (Amount, Type, Date, PaymentMethod, Merchant, Notes, CategoryID, UserID) VALUES
(5200.00, 'Income', '2025-10-01', 'Direct Deposit', 'Finance Corp', 'October salary', get_category_id(2, 'Salary'), 2),
(450.00, 'Income', '2025-10-15', 'Investment Account', 'Vanguard', 'Dividend payment', get_category_id(2, 'Investment Returns'), 2),
(1500.00, 'Expense', '2025-10-01', 'Bank Transfer', 'Downtown Rentals', 'Monthly rent', get_category_id(2, 'Rent'), 2),
(245.67, 'Expense', '2025-10-06', 'Credit Card', 'Costco', 'Bulk groceries', get_category_id(2, 'Groceries'), 2),
(125.50, 'Expense', '2025-10-08', 'Credit Card', 'Olive Garden', 'Dinner with friends', get_category_id(2, 'Dining Out'), 2),
(89.99, 'Expense', '2025-10-10', 'Debit Card', 'FitLife Gym', 'Monthly membership', get_category_id(2, 'Gym Membership'), 2),
(320.00, 'Expense', '2025-10-13', 'Credit Card', 'Best Buy', 'New headphones', get_category_id(2, 'Shopping'), 2),
(78.90, 'Expense', '2025-10-19', 'Credit Card', 'Chipotle', 'Lunch', get_category_id(2, 'Dining Out'), 2),
(189.00, 'Expense', '2025-10-24', 'Credit Card', 'Target', 'Groceries', get_category_id(2, 'Groceries'), 2);

-- Carol's October Transactions
INSERT INTO Transaction (Amount, Type, Date, PaymentMethod, Merchant, Notes, CategoryID, UserID) VALUES
(6500.00, 'Income', '2025-10-01', 'Direct Deposit', 'University Hospital', 'Monthly salary', get_category_id(3, 'Salary'), 3),
(2000.00, 'Expense', '2025-10-01', 'Bank Transfer', 'First National Bank', 'Mortgage payment', get_category_id(3, 'Mortgage'), 3),
(298.45, 'Expense', '2025-10-04', 'Credit Card', 'Aldi', 'Groceries', get_category_id(3, 'Groceries'), 3),
(450.00, 'Expense', '2025-10-07', 'Check', 'ABC University', 'Continuing education course', get_category_id(3, 'Education'), 3),
(275.00, 'Expense', '2025-10-15', 'Bank Transfer', 'State Farm', 'Car insurance', get_category_id(3, 'Insurance'), 3),
(167.89, 'Expense', '2025-10-20', 'Credit Card', 'Kroger', 'Groceries', get_category_id(3, 'Groceries'), 3);

-- David's October Transactions
INSERT INTO Transaction (Amount, Type, Date, PaymentMethod, Merchant, Notes, CategoryID, UserID) VALUES
(3800.00, 'Income', '2025-10-01', 'Direct Deposit', 'Tech Solutions', 'Salary', get_category_id(4, 'Salary'), 4),
(600.00, 'Income', '2025-10-20', 'PayPal', 'Various Clients', 'Consulting work', get_category_id(4, 'Side Business'), 4),
(950.00, 'Expense', '2025-10-01', 'Bank Transfer', 'Riverside Apartments', 'Rent', get_category_id(4, 'Rent'), 4),
(189.34, 'Expense', '2025-10-05', 'Debit Card', 'Walmart', 'Groceries', get_category_id(4, 'Groceries'), 4),
(350.00, 'Expense', '2025-10-08', 'Bank Transfer', 'Honda Finance', 'Car payment', get_category_id(4, 'Car Payment'), 4),
(125.60, 'Expense', '2025-10-12', 'Credit Card', 'Shell Gas Station', 'Fill up tank', get_category_id(4, 'Gas'), 4),
(98.50, 'Expense', '2025-10-18', 'Debit Card', 'Safeway', 'Groceries', get_category_id(4, 'Groceries'), 4),
(87.40, 'Expense', '2025-10-25', 'Credit Card', 'Chevron', 'Gas', get_category_id(4, 'Gas'), 4);
-- November 2025 Transactions

-- Alice's Early November Transactions
INSERT INTO Transaction (Amount, Type, Date, PaymentMethod, Merchant, Notes, CategoryID, UserID) VALUES
(4500.00, 'Income', '2025-11-01', 'Direct Deposit', 'TechCorp Inc', 'November salary', get_category_id(1, 'Salary'), 1),
(1200.00, 'Expense', '2025-11-01', 'Bank Transfer', 'City Apartments', 'November rent', get_category_id(1, 'Rent'), 1),
(167.45, 'Expense', '2025-11-03', 'Credit Card', 'Whole Foods', 'Groceries', get_category_id(1, 'Groceries'), 1),
(55.00, 'Expense', '2025-11-05', 'Credit Card', 'AMC Theaters', 'Movie night', get_category_id(1, 'Entertainment'), 1);

-- Bob's Early November Transactions
INSERT INTO Transaction (Amount, Type, Date, PaymentMethod, Merchant, Notes, CategoryID, UserID) VALUES
(5200.00, 'Income', '2025-11-01', 'Direct Deposit', 'Finance Corp', 'November salary', get_category_id(2, 'Salary'), 2),
(1500.00, 'Expense', '2025-11-01', 'Bank Transfer', 'Downtown Rentals', 'November rent', get_category_id(2, 'Rent'), 2),
(198.90, 'Expense', '2025-11-04', 'Credit Card', 'Whole Foods', 'Groceries', get_category_id(2, 'Groceries'), 2);


-- INSERT BUDGETS

-- Alice's November Budgets
INSERT INTO Budget (Month, AmountLimit, CategoryID, UserID) VALUES
('2025-11-01', 4000.00, NULL, 1),
('2025-11-01', 400.00, get_category_id(1, 'Groceries'), 1),
('2025-11-01', 200.00, get_category_id(1, 'Entertainment'), 1),
('2025-11-01', 100.00, get_category_id(1, 'Transportation'), 1);

-- Bob's November Budgets
INSERT INTO Budget (Month, AmountLimit, CategoryID, UserID) VALUES
('2025-11-01', 3500.00, NULL, 2),
('2025-11-01', 500.00, get_category_id(2, 'Groceries'), 2),
('2025-11-01', 300.00, get_category_id(2, 'Dining Out'), 2);

-- Carol's November Budgets
INSERT INTO Budget (Month, AmountLimit, CategoryID, UserID) VALUES
('2025-11-01', 3000.00, NULL, 3),
('2025-11-01', 400.00, get_category_id(3, 'Groceries'), 3);

-- David's November Budgets
INSERT INTO Budget (Month, AmountLimit, CategoryID, UserID) VALUES
('2025-11-01', 2500.00, NULL, 4),
('2025-11-01', 300.00, get_category_id(4, 'Groceries'), 4),
('2025-11-01', 250.00, get_category_id(4, 'Gas'), 4);


DROP FUNCTION IF EXISTS get_category_id(INTEGER, VARCHAR);


DO $$ 
BEGIN 

    RAISE NOTICE 'Sample data inserted successfully!';

    RAISE NOTICE 'Users: 4 users created';
    RAISE NOTICE 'Categories: Created with proper lookups';
    RAISE NOTICE 'Transactions: All categories correctly matched';
    RAISE NOTICE 'Budgets: 12 budget entries';
    RAISE NOTICE 'Reports: Auto-generated by triggers';

    RAISE NOTICE '';
    RAISE NOTICE 'Bob Smith November transactions:';
    RAISE NOTICE '- Finance Corp -> Salary (Income)';
    RAISE NOTICE '- Downtown Rentals -> Rent (Expense)';
    RAISE NOTICE '- Whole Foods -> Groceries (Expense)';
END $$;