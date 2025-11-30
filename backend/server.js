const express = require('express');
const cors = require('cors');
const { Pool } = require('pg');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;


app.use(cors());
app.use(express.json());
app.use(express.static('../frontend'));


const pool = new Pool({
    user: process.env.DB_USER || 'conniechen',
    host: process.env.DB_HOST || 'localhost',
    database: process.env.DB_NAME || 'finance_tracker',
    password: process.env.DB_PASSWORD || 'your_password',
    port: process.env.DB_PORT || 5432,
});


pool.connect((err, client, release) => {
    if (err) {
        console.error('Error connecting to the database:', err.stack);
    } else {
        console.log('Successfully connected to PostgreSQL database');
        release();
    }
});




app.get('/', (req, res) => {
    res.send('Personal Finance Tracker API is running!');
});


app.get('/api/health', (req, res) => {
    res.json({ status: 'OK', timestamp: new Date().toISOString() });
});




app.get('/api/users', async (req, res) => {
    try {
        const result = await pool.query('SELECT UserID, Name, Email, Currency FROM "User" ORDER BY UserID');
        res.json(result.rows);
    } catch (error) {
        console.error('Error fetching users:', error);
        res.status(500).json({ error: 'Failed to fetch users' });
    }
});

app.get('/api/users/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const result = await pool.query(
            'SELECT UserID, Name, Email, Currency, CreatedAt FROM "User" WHERE UserID = $1',
            [id]
        );
        if (result.rows.length === 0) {
            return res.status(404).json({ error: 'User not found' });
        }
        res.json(result.rows[0]);
    } catch (error) {
        console.error('Error fetching user:', error);
        res.status(500).json({ error: 'Failed to fetch user' });
    }
});




app.get('/api/users/:userId/categories', async (req, res) => {
    try {
        const { userId } = req.params;
        const result = await pool.query(
            'SELECT * FROM Category WHERE UserID = $1 ORDER BY Type, Name',
            [userId]
        );
        res.json(result.rows);
    } catch (error) {
        console.error('Error fetching categories:', error);
        res.status(500).json({ error: 'Failed to fetch categories' });
    }
});





app.get('/api/users/:userId/transactions', async (req, res) => {
    try {
        const { userId } = req.params;
        const { month, type, categoryId } = req.query;
        
        let query = `
            SELECT 
                t.TransactionID,
                t.Amount,
                t.Type,
                t.Date,
                t.PaymentMethod,
                t.Merchant,
                t.Notes,
                c.Name AS CategoryName,
                c.CategoryID
            FROM Transaction t
            JOIN Category c ON t.CategoryID = c.CategoryID
            WHERE t.UserID = $1
        `;
        
        const params = [userId];
        let paramCount = 1;
        
        if (month) {
            paramCount++;
            query += ` AND DATE_TRUNC('month', t.Date) = $${paramCount}`;
            params.push(month);
        }
        
        if (type) {
            paramCount++;
            query += ` AND t.Type = $${paramCount}`;
            params.push(type);
        }
        
        if (categoryId) {
            paramCount++;
            query += ` AND t.CategoryID = $${paramCount}`;
            params.push(categoryId);
        }
        
        query += ' ORDER BY t.Date DESC, t.CreatedAt DESC LIMIT 100';
        
        const result = await pool.query(query, params);
        res.json(result.rows);
    } catch (error) {
        console.error('Error fetching transactions:', error);
        res.status(500).json({ error: 'Failed to fetch transactions' });
    }
});


app.post('/api/users/:userId/transactions', async (req, res) => {
    try {
        const { userId } = req.params;
        const { amount, type, date, paymentMethod, merchant, notes, categoryId } = req.body;
        
        const result = await pool.query(
            `INSERT INTO Transaction (Amount, Type, Date, PaymentMethod, Merchant, Notes, CategoryID, UserID)
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
             RETURNING *`,
            [amount, type, date, paymentMethod, merchant, notes, categoryId, userId]
        );
        
        res.status(201).json(result.rows[0]);
    } catch (error) {
        console.error('Error creating transaction:', error);
        res.status(500).json({ error: 'Failed to create transaction' });
    }
});


app.put('/api/transactions/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const { amount, type, date, paymentMethod, merchant, notes, categoryId } = req.body;
        
        const result = await pool.query(
            `UPDATE Transaction 
             SET Amount = $1, Type = $2, Date = $3, PaymentMethod = $4, 
                 Merchant = $5, Notes = $6, CategoryID = $7, UpdatedAt = CURRENT_TIMESTAMP
             WHERE TransactionID = $8
             RETURNING *`,
            [amount, type, date, paymentMethod, merchant, notes, categoryId, id]
        );
        
        if (result.rows.length === 0) {
            return res.status(404).json({ error: 'Transaction not found' });
        }
        
        res.json(result.rows[0]);
    } catch (error) {
        console.error('Error updating transaction:', error);
        res.status(500).json({ error: 'Failed to update transaction' });
    }
});

app.delete('/api/transactions/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const result = await pool.query(
            'DELETE FROM Transaction WHERE TransactionID = $1 RETURNING TransactionID',
            [id]
        );
        
        if (result.rows.length === 0) {
            return res.status(404).json({ error: 'Transaction not found' });
        }
        
        res.json({ message: 'Transaction deleted successfully', transactionId: id });
    } catch (error) {
        console.error('Error deleting transaction:', error);
        res.status(500).json({ error: 'Failed to delete transaction' });
    }
});




app.get('/api/users/:userId/budgets', async (req, res) => {
    try {
        const { userId } = req.params;
        const { month } = req.query;

        const result = await pool.query(
            `
            WITH monthly_expense AS (
                SELECT 
                    UserID,
                    CategoryID,
                    DATE_TRUNC('month', Date) AS Month,
                    SUM(Amount) AS TotalSpent
                FROM Transaction
                WHERE Type = 'Expense'
                GROUP BY UserID, CategoryID, DATE_TRUNC('month', Date)
            ),
            overall_expense AS (
                SELECT 
                    UserID,
                    DATE_TRUNC('month', Date) AS Month,
                    SUM(Amount) AS TotalSpent
                FROM Transaction
                WHERE Type = 'Expense'
                GROUP BY UserID, DATE_TRUNC('month', Date)
            )
            SELECT 
                b.BudgetID,
                b.Month,
                b.AmountLimit,
                b.CategoryID,
                COALESCE(c.Name, 'Overall Budget') AS CategoryName,
                
                CASE 
                    WHEN b.CategoryID IS NULL THEN COALESCE(oe.TotalSpent, 0)
                    ELSE COALESCE(me.TotalSpent, 0)
                END AS AmountSpent,

                b.AmountLimit - 
                CASE 
                    WHEN b.CategoryID IS NULL THEN COALESCE(oe.TotalSpent, 0)
                    ELSE COALESCE(me.TotalSpent, 0)
                END AS Remaining,

                ROUND(
                    (CASE 
                        WHEN b.CategoryID IS NULL THEN COALESCE(oe.TotalSpent, 0)
                        ELSE COALESCE(me.TotalSpent, 0)
                    END / b.AmountLimit) * 100, 
                    2
                ) AS PercentageUsed

            FROM Budget b
            LEFT JOIN Category c ON b.CategoryID = c.CategoryID
            LEFT JOIN monthly_expense me 
                ON b.UserID = me.UserID 
                AND b.CategoryID = me.CategoryID 
                AND b.Month = me.Month
            LEFT JOIN overall_expense oe
                ON b.UserID = oe.UserID 
                AND b.Month = oe.Month
            WHERE b.UserID = $1
            ${month ? 'AND b.Month = $2' : ''}
            ORDER BY b.Month DESC, b.CategoryID NULLS FIRST, CategoryName;
            `,
            month ? [userId, month] : [userId]
        );

        res.json(result.rows);
    } catch (error) {
        console.error('Error fetching budgets:', error);
        res.status(500).json({ error: 'Failed to fetch budgets' });
    }
});



app.get('/api/users/:userId/reports', async (req, res) => {
    try {
        const { userId } = req.params;
        const { month } = req.query;
        
        let query = `
            SELECT 
                ReportID,
                UserID,
                Month,
                TotalIncome,
                TotalExpense,
                Savings,
                ROUND((Savings / NULLIF(TotalIncome, 0)) * 100, 2) AS SavingsRate,
                LastUpdated
            FROM Report
            WHERE UserID = $1
        `;
        
        const params = [userId];
        
        if (month) {
            query += ' AND Month = $2';
            params.push(month);
        }
        
        query += ' ORDER BY Month DESC';
        
        const result = await pool.query(query, params);
        res.json(result.rows);
    } catch (error) {
        console.error('Error fetching reports:', error);
        res.status(500).json({ error: 'Failed to fetch reports' });
    }
});


app.get('/api/users/:userId/category-breakdown', async (req, res) => {
    try {
        const { userId } = req.params;
        const { month } = req.query;
        
        if (!month) {
            return res.status(400).json({ error: 'Month parameter is required' });
        }
        
        const result = await pool.query(
            `SELECT 
                c.Name AS CategoryName,
                c.Type,
                COUNT(t.TransactionID) AS TransactionCount,
                SUM(t.Amount) AS TotalAmount,
                AVG(t.Amount) AS AvgAmount,
                MIN(t.Amount) AS MinAmount,
                MAX(t.Amount) AS MaxAmount
            FROM Transaction t
            JOIN Category c ON t.CategoryID = c.CategoryID
            WHERE t.UserID = $1 
                AND DATE_TRUNC('month', t.Date) = $2
            GROUP BY c.CategoryID, c.Name, c.Type
            ORDER BY TotalAmount DESC`,
            [userId, month]
        );
        
        res.json(result.rows);
    } catch (error) {
        console.error('Error fetching category breakdown:', error);
        res.status(500).json({ error: 'Failed to fetch category breakdown' });
    }
});




app.use((req, res) => {
    res.status(404).json({ error: 'Route not found' });
});

app.use((err, req, res, next) => {
    console.error('Global error handler:', err.stack);
    res.status(500).json({ error: 'Something went wrong!' });
});



app.listen(PORT, () => {
    console.log(`\n Server is running on http://localhost:${PORT}`);
    console.log(`API endpoints available at http://localhost:${PORT}/api`);
    console.log(`Frontend served from http://localhost:${PORT}\n`);
});


process.on('SIGTERM', () => {
    console.log('SIGTERM signal received: closing HTTP server');
    pool.end(() => {
        console.log('Database pool has ended');
    });
});
