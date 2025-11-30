const API_BASE_URL = 'http://localhost:3000/api';


let currentUser = null;
let currentMonth = null;
let allCategories = [];
let transactionModal = null;


document.addEventListener('DOMContentLoaded', function() {
 
    transactionModal = new bootstrap.Modal(document.getElementById('transactionModal'));
  
    const today = new Date();
    const currentMonthStr = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}`;
    document.getElementById('monthSelect').value = currentMonthStr;
    currentMonth = `${currentMonthStr}-01`;
    
    
    loadUsers();
    
  
    document.getElementById('userSelect').addEventListener('change', handleUserChange);
    document.getElementById('monthSelect').addEventListener('change', handleMonthChange);
    document.getElementById('transactionType').addEventListener('change', filterCategoriesByType);
});



async function loadUsers() {
    try {
        const response = await fetch(`${API_BASE_URL}/users`);
        const users = await response.json();
        
        const userSelect = document.getElementById('userSelect');
        userSelect.innerHTML = '<option value="">-- Select a user --</option>';
        
        users.forEach(user => {
            const option = document.createElement('option');
            option.value = user.userid;
            option.textContent = `${user.name} (${user.email})`;
            userSelect.appendChild(option);
        });
    } catch (error) {
        console.error('Error loading users:', error);
        showAlert('Failed to load users', 'danger');
    }
}

function handleUserChange(event) {
    const userId = event.target.value;
    if (userId) {
        currentUser = userId;
        document.getElementById('userNameDisplay').textContent = 
            event.target.options[event.target.selectedIndex].text.split(' (')[0];
        loadUserData();
    } else {
        currentUser = null;
        document.getElementById('dashboardSection').style.display = 'none';
        clearAllData();
    }
}

function handleMonthChange(event) {
    const monthValue = event.target.value;
    if (monthValue) {
        currentMonth = `${monthValue}-01`;
        if (currentUser) {
            loadUserData();
        }
    }
}


async function loadUserData() {
    if (!currentUser || !currentMonth) return;
    
    document.getElementById('dashboardSection').style.display = 'flex';
    
    await Promise.all([
        loadCategories(),
        loadMonthlyReport(),
        loadTransactions(),
        loadBudgets(),
        loadCategoryBreakdown()
    ]);
}

async function loadCategories() {
    try {
        const response = await fetch(`${API_BASE_URL}/users/${currentUser}/categories`);
        allCategories = await response.json();
        
        const filterCategory = document.getElementById('filterCategory');
        filterCategory.innerHTML = '<option value="">All Categories</option>';

const incomeCategories = allCategories.filter(c => c.type === 'Income');
const expenseCategories = allCategories.filter(c => c.type === 'Expense');

if (incomeCategories.length > 0) {
    const incomeGroup = document.createElement('optgroup');
    incomeGroup.label = 'Income';
    incomeCategories.forEach(cat => {
        const option = document.createElement('option');
        option.value = cat.categoryid;
        option.textContent = cat.name;
        incomeGroup.appendChild(option);
    });
    filterCategory.appendChild(incomeGroup);
}

if (expenseCategories.length > 0) {
    const expenseGroup = document.createElement('optgroup');
    expenseGroup.label = 'Expense';
    expenseCategories.forEach(cat => {
        const option = document.createElement('option');
        option.value = cat.categoryid;
        option.textContent = cat.name;
        expenseGroup.appendChild(option);
    });
    filterCategory.appendChild(expenseGroup);
}
    } catch (error) {
        console.error('Error loading categories:', error);
    }
}

async function loadMonthlyReport() {
    try {
        const response = await fetch(
            `${API_BASE_URL}/users/${currentUser}/reports?month=${currentMonth}`
        );
        const reports = await response.json();
        
        if (reports.length > 0) {
            const report = reports[0];
            document.getElementById('totalIncome').textContent = 
                formatCurrency(report.totalincome);
            document.getElementById('totalExpense').textContent = 
                formatCurrency(report.totalexpense);
            document.getElementById('totalSavings').textContent = 
                formatCurrency(report.savings);
            document.getElementById('savingsRate').textContent = 
                `Savings Rate: ${report.savingsrate || 0}%`;
        } else {
            document.getElementById('totalIncome').textContent = '$0.00';
            document.getElementById('totalExpense').textContent = '$0.00';
            document.getElementById('totalSavings').textContent = '$0.00';
            document.getElementById('savingsRate').textContent = 'Savings Rate: 0%';
        }
    } catch (error) {
        console.error('Error loading monthly report:', error);
    }
}

async function loadTransactions() {
    try {
        const filterType = document.getElementById('filterType').value;
        const filterCategory = document.getElementById('filterCategory').value;
        
        let url = `${API_BASE_URL}/users/${currentUser}/transactions?month=${currentMonth}`;
        if (filterType) url += `&type=${filterType}`;
        if (filterCategory) url += `&categoryId=${filterCategory}`;
        
        const response = await fetch(url);
        const transactions = await response.json();
        
        displayTransactions(transactions);
    } catch (error) {
        console.error('Error loading transactions:', error);
        showAlert('Failed to load transactions', 'danger');
    }
}

function displayTransactions(transactions) {
    const tbody = document.getElementById('transactionsTableBody');
    
    if (transactions.length === 0) {
        tbody.innerHTML = '<tr><td colspan="8" class="text-center text-muted">No transactions found</td></tr>';
        return;
    }
    
    tbody.innerHTML = transactions.map(t => `
        <tr>
            <td>${formatDate(t.date)}</td>
            <td><span class="badge-${t.type.toLowerCase()}">${t.type}</span></td>
            <td>${t.categoryname}</td>
            <td>${t.merchant || '-'}</td>
            <td><strong>${formatCurrency(t.amount)}</strong></td>
            <td>${t.paymentmethod || '-'}</td>
            <td>${t.notes || '-'}</td>
            <td>
                <button class="btn btn-sm btn-outline-primary" onclick="editTransaction(${t.transactionid})">
                    <i class="bi bi-pencil"></i>
                </button>
                <button class="btn btn-sm btn-outline-danger" onclick="deleteTransaction(${t.transactionid})">
                    <i class="bi bi-trash"></i>
                </button>
            </td>
        </tr>
    `).join('');
}

async function loadBudgets() {
    try {
        const response = await fetch(
            `${API_BASE_URL}/users/${currentUser}/budgets?month=${currentMonth}`
        );
        const budgets = await response.json();
        
        displayBudgets(budgets);
    } catch (error) {
        console.error('Error loading budgets:', error);
    }
}

function displayBudgets(budgets) {
    const container = document.getElementById('budgetsContainer');
    
    if (budgets.length === 0) {
        container.innerHTML = '<p class="text-center text-muted">No budgets set for this month</p>';
        return;
    }
    
    container.innerHTML = budgets.map(b => {
        const percentage = parseFloat(b.percentageused) || 0;
        let statusClass = 'budget-on-track';
        let statusText = 'On Track';
        let progressColor = 'bg-success';
        
        if (percentage > 100) {
            statusClass = 'budget-over';
            statusText = 'Over Budget';
            progressColor = 'bg-danger';
        } else if (percentage > 90) {
            statusClass = 'budget-warning';
            statusText = 'Warning: 90% Used';
            progressColor = 'bg-warning';
        } else if (percentage > 75) {
            statusClass = 'budget-warning';
            statusText = 'Caution: 75% Used';
            progressColor = 'bg-info';
        }
        
        return `
            <div class="card budget-card ${statusClass}">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <h6 class="mb-0"><strong>${b.categoryname}</strong></h6>
                        <span class="status-${statusClass.split('-')[1]}">${statusText}</span>
                    </div>
                    <div class="progress mb-2">
                        <div class="progress-bar ${progressColor}" role="progressbar" 
                             style="width: ${Math.min(percentage, 100)}%"
                             aria-valuenow="${percentage}" aria-valuemin="0" aria-valuemax="100">
                            ${percentage.toFixed(1)}%
                        </div>
                    </div>
                    <div class="d-flex justify-content-between">
                        <small>Spent: <strong>${formatCurrency(b.amountspent)}</strong></small>
                        <small>Budget: <strong>${formatCurrency(b.amountlimit)}</strong></small>
                        <small>Remaining: <strong>${formatCurrency(b.remaining)}</strong></small>
                    </div>
                </div>
            </div>
        `;
    }).join('');
}

async function loadCategoryBreakdown() {
    try {
        const response = await fetch(
            `${API_BASE_URL}/users/${currentUser}/category-breakdown?month=${currentMonth}`
        );
        const breakdown = await response.json();
        
        displayCategoryBreakdown(breakdown);
    } catch (error) {
        console.error('Error loading category breakdown:', error);
    }
}

function displayCategoryBreakdown(breakdown) {
    const tbody = document.getElementById('categoryBreakdownBody');
    
    if (breakdown.length === 0) {
        tbody.innerHTML = '<tr><td colspan="5" class="text-center text-muted">No data available</td></tr>';
        return;
    }
    
    tbody.innerHTML = breakdown.map(c => `
        <tr>
            <td><strong>${c.categoryname}</strong></td>
            <td><span class="badge-${c.type.toLowerCase()}">${c.type}</span></td>
            <td>${c.transactioncount}</td>
            <td><strong>${formatCurrency(c.totalamount)}</strong></td>
            <td>${formatCurrency(c.avgamount)}</td>
        </tr>
    `).join('');
}


function showAddTransactionModal() {
    if (!currentUser) {
        showAlert('Please select a user first', 'warning');
        return;
    }

    document.getElementById('transactionForm').reset();
    document.getElementById('transactionId').value = '';
    document.getElementById('transactionModalTitle').textContent = 'Add Transaction';
    

    const today = new Date().toISOString().split('T')[0];
    document.getElementById('transactionDate').value = today;
    
    populateTransactionCategories();
    
    transactionModal.show();
}

function populateTransactionCategories(type = null) {
    const select = document.getElementById('transactionCategory');
    select.innerHTML = '<option value="">Select Category</option>';
    
    const filteredCategories = type 
        ? allCategories.filter(c => c.type === type)
        : allCategories;
    
    filteredCategories.forEach(cat => {
        const option = document.createElement('option');
        option.value = cat.categoryid;
        option.textContent = `${cat.name} (${cat.type})`;
        select.appendChild(option);
    });
}

function filterCategoriesByType() {
    const type = document.getElementById('transactionType').value;
    if (type) {
        populateTransactionCategories(type);
    }
}

async function saveTransaction() {
    const transactionId = document.getElementById('transactionId').value;
    const data = {
        amount: parseFloat(document.getElementById('transactionAmount').value),
        type: document.getElementById('transactionType').value,
        date: document.getElementById('transactionDate').value,
        paymentMethod: document.getElementById('transactionPaymentMethod').value,
        merchant: document.getElementById('transactionMerchant').value,
        notes: document.getElementById('transactionNotes').value,
        categoryId: parseInt(document.getElementById('transactionCategory').value)
    };
    

    if (!data.amount || !data.type || !data.date || !data.categoryId) {
        showAlert('Please fill in all required fields', 'warning');
        return;
    }
    
    try {
        let response;
        if (transactionId) {
    
            response = await fetch(`${API_BASE_URL}/transactions/${transactionId}`, {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });
        } else {
        
            response = await fetch(`${API_BASE_URL}/users/${currentUser}/transactions`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });
        }
        
        if (response.ok) {
            showAlert(
                transactionId ? 'Transaction updated successfully' : 'Transaction added successfully',
                'success'
            );
            transactionModal.hide();
            loadUserData(); 
        } else {
            showAlert('Failed to save transaction', 'danger');
        }
    } catch (error) {
        console.error('Error saving transaction:', error);
        showAlert('Failed to save transaction', 'danger');
    }
}

async function editTransaction(transactionId) {
    try {
     
        const response = await fetch(
            `${API_BASE_URL}/users/${currentUser}/transactions`
        );
        const transactions = await response.json();
        const transaction = transactions.find(t => t.transactionid === transactionId);
        
        if (!transaction) {
            showAlert('Transaction not found', 'danger');
            return;
        }
        
 
        document.getElementById('transactionId').value = transaction.transactionid;
        document.getElementById('transactionType').value = transaction.type;
        document.getElementById('transactionAmount').value = transaction.amount;
        document.getElementById('transactionDate').value = transaction.date.split('T')[0];
        document.getElementById('transactionPaymentMethod').value = transaction.paymentmethod || '';
        document.getElementById('transactionMerchant').value = transaction.merchant || '';
        document.getElementById('transactionNotes').value = transaction.notes || '';
        
        populateTransactionCategories(transaction.type);
        document.getElementById('transactionCategory').value = transaction.categoryid;
        
        document.getElementById('transactionModalTitle').textContent = 'Edit Transaction';
        transactionModal.show();
    } catch (error) {
        console.error('Error loading transaction:', error);
        showAlert('Failed to load transaction', 'danger');
    }
}

async function deleteTransaction(transactionId) {
    if (!confirm('Are you sure you want to delete this transaction?')) {
        return;
    }
    
    try {
        const response = await fetch(`${API_BASE_URL}/transactions/${transactionId}`, {
            method: 'DELETE'
        });
        
        if (response.ok) {
            showAlert('Transaction deleted successfully', 'success');
            loadUserData(); 
        } else {
            showAlert('Failed to delete transaction', 'danger');
        }
    } catch (error) {
        console.error('Error deleting transaction:', error);
        showAlert('Failed to delete transaction', 'danger');
    }
}



function applyFilters() {
    if (currentUser && currentMonth) {
        loadTransactions();
    }
}


function formatCurrency(amount) {
    return new Intl.NumberFormat('en-US', {
        style: 'currency',
        currency: 'USD'
    }).format(amount || 0);
}

function formatDate(dateString) {
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'short',
        day: 'numeric'
    });
}

function showAlert(message, type = 'info') {
 
    const alertDiv = document.createElement('div');
    alertDiv.className = `alert alert-${type} alert-dismissible fade show position-fixed`;
    alertDiv.style.cssText = 'top: 20px; right: 20px; z-index: 9999; min-width: 300px;';
    alertDiv.innerHTML = `
        ${message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    `;
    
    document.body.appendChild(alertDiv);
    
    setTimeout(() => {
        alertDiv.remove();
    }, 3000);
}

function clearAllData() {
    document.getElementById('transactionsTableBody').innerHTML = 
        '<tr><td colspan="8" class="text-center text-muted">Select a user to view transactions</td></tr>';
    document.getElementById('budgetsContainer').innerHTML = 
        '<p class="text-center text-muted">Select a user to view budgets</p>';
    document.getElementById('categoryBreakdownBody').innerHTML = 
        '<tr><td colspan="5" class="text-center text-muted">Select a user to view reports</td></tr>';
}
