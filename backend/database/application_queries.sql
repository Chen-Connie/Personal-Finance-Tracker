SELECT 
    u.Name AS UserName,
    r.Month,
    r.TotalIncome,
    r.TotalExpense,
    r.Savings,
    ROUND((r.Savings / NULLIF(r.TotalIncome, 0)) * 100, 2) AS SavingsRate,
    r.LastUpdated
FROM Report r
JOIN "User" u ON r.UserID = u.UserID
WHERE u.UserID = 1 
    AND r.Month = '2025-10-01'
ORDER BY r.Month DESC;

SELECT 
    c.Name AS CategoryName,
    c.Type,
    COUNT(t.TransactionID) AS TransactionCount,
    SUM(t.Amount) AS TotalAmount,
    AVG(t.Amount) AS AvgAmount,
    MIN(t.Amount) AS MinAmount,
    MAX(t.Amount) AS MaxAmount
FROM Transaction t
JOIN Category c ON t.CategoryID = c.CategoryID
WHERE t.UserID = 1 
    AND DATE_TRUNC('month', t.Date) = '2025-10-01'
GROUP BY c.CategoryID, c.Name, c.Type
ORDER BY TotalAmount DESC;


SELECT 
    u.Name AS UserName,
    b.Month,
    COALESCE(c.Name, 'Overall Budget') AS BudgetCategory,
    b.AmountLimit AS BudgetLimit,
    COALESCE(spent.TotalSpent, 0) AS AmountSpent,
    b.AmountLimit - COALESCE(spent.TotalSpent, 0) AS Remaining,
    ROUND((COALESCE(spent.TotalSpent, 0) / b.AmountLimit) * 100, 2) AS PercentageUsed,
    CASE 
        WHEN COALESCE(spent.TotalSpent, 0) > b.AmountLimit THEN 'Over Budget'
        WHEN COALESCE(spent.TotalSpent, 0) > (b.AmountLimit * 0.9) THEN 'Warning: 90% Used'
        WHEN COALESCE(spent.TotalSpent, 0) > (b.AmountLimit * 0.75) THEN 'Caution: 75% Used'
        ELSE 'On Track'
    END AS BudgetStatus
FROM Budget b
JOIN "User" u ON b.UserID = u.UserID
LEFT JOIN Category c ON b.CategoryID = c.CategoryID
LEFT JOIN (
    SELECT 
        UserID,
        CategoryID,
        DATE_TRUNC('month', Date) AS Month,
        SUM(Amount) AS TotalSpent
    FROM Transaction
    WHERE Type = 'Expense'
    GROUP BY UserID, CategoryID, DATE_TRUNC('month', Date)
) spent ON b.UserID = spent.UserID 
    AND (b.CategoryID = spent.CategoryID OR b.CategoryID IS NULL)
    AND b.Month = spent.Month
WHERE b.UserID = 1 
    AND b.Month = '2025-11-01'
ORDER BY PercentageUsed DESC;

SELECT 
    UserID, 
    Month, 
    TotalExpense, 
    Savings 
FROM Report 
WHERE UserID = 1 AND Month = '2025-11-01';

INSERT INTO Transaction (Amount, Type, Date, PaymentMethod, Merchant, Notes, CategoryID, UserID)
VALUES (
    215.75,                          
    'Expense',                       
    '2025-11-06',                  
    'Credit Card',                  
    'Trader Joes',                  
    'Weekly grocery shopping',      
    5,                               
    1                               
);

SELECT 
    TransactionID,
    Amount,
    Type,
    Date,
    Merchant,
    Notes
FROM Transaction
WHERE UserID = 1 
    AND Date = '2025-11-06'
ORDER BY CreatedAt DESC
LIMIT 1;

SELECT 
    UserID, 
    Month, 
    TotalExpense, 
    Savings,
    LastUpdated
FROM Report 
WHERE UserID = 1 AND Month = '2025-11-01';

SELECT 
    TransactionID,
    Amount,
    Merchant,
    Notes,
    UpdatedAt
FROM Transaction
WHERE TransactionID = 1;

UPDATE Transaction
SET 
    Amount = 4750.00,                   
    Notes = 'Monthly salary + performance bonus',
    UpdatedAt = CURRENT_TIMESTAMP
WHERE TransactionID = 1;

SELECT 
    TransactionID,
    Amount,
    Merchant,
    Notes,
    UpdatedAt
FROM Transaction
WHERE TransactionID = 1;

SELECT 
    Month,
    TotalIncome,
    Savings,
    LastUpdated
FROM Report
WHERE UserID = 1 AND Month = '2025-10-01';

SELECT 
    TransactionID,
    Amount,
    Type,
    Date,
    Merchant,
    Notes
FROM Transaction
WHERE UserID = 2 
    AND Date >= '2025-11-01'
ORDER BY Date DESC;

SELECT 
    Month,
    TotalIncome,
    TotalExpense,
    Savings
FROM Report
WHERE UserID = 2 AND Month = '2025-11-01';

DELETE FROM Transaction
WHERE TransactionID = 43
    AND UserID = 2;  

SELECT 
    TransactionID,
    Amount,
    Type,
    Date,
    Merchant
FROM Transaction
WHERE TransactionID = 43;

SELECT 
    Month,
    TotalIncome,
    TotalExpense,
    Savings,
    LastUpdated
FROM Report
WHERE UserID = 2 AND Month = '2025-11-01';

SELECT 
    t.TransactionID,
    u.Name AS UserName,
    t.Amount,
    t.Type,
    t.Date,
    c.Name AS Category,
    t.PaymentMethod,
    t.Merchant,
    t.Notes,
    t.CreatedAt
FROM Transaction t
JOIN "User" u ON t.UserID = u.UserID
JOIN Category c ON t.CategoryID = c.CategoryID
WHERE t.UserID = 1
ORDER BY t.Date DESC, t.CreatedAt DESC
LIMIT 10;
