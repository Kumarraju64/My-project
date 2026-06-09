<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User, model.Expense, model.Income, dao.ExpenseDAO, dao.IncomeDAO, java.util.List, java.util.ArrayList, java.util.Collections, java.util.Comparator" %>
<%
    // Session Verification
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Instantiating DAOs to load dashboard stats
    ExpenseDAO expenseDAO = new ExpenseDAO();
    IncomeDAO incomeDAO = new IncomeDAO();

    double totalIncome = incomeDAO.getTotalIncomeByUser(currentUser.getUserId());
    double totalExpense = expenseDAO.getTotalExpenseByUser(currentUser.getUserId());
    double balance = totalIncome - totalExpense;
    double budgetLimit = currentUser.getBudget();
    
    // Calculate Budget Warnings & Progress
    double budgetPercentage = 0.00;
    if (budgetLimit > 0) {
        budgetPercentage = (totalExpense / budgetLimit) * 100;
    }

    // Combine recent expenses and incomes for "Recent Transactions" section
    // Fetch all, sort them chronologically, and take the top 5
    List<Expense> expensesList = expenseDAO.getExpensesFiltered(currentUser.getUserId(), null, null, null, null, null, null, 0, 10);
    List<Income> incomesList = incomeDAO.getIncomesByUser(currentUser.getUserId());
    
    // Simple helper wrapper class for unified transaction list
    class Transaction {
        String title;
        double amount;
        java.sql.Date date;
        String type; // "INCOME" or "EXPENSE"
        String category; // Category name or "Income"
        
        Transaction(String title, double amount, java.sql.Date date, String type, String category) {
            this.title = title;
            this.amount = amount;
            this.date = date;
            this.type = type;
            this.category = category;
        }
    }
    
    List<Transaction> transactions = new ArrayList<>();
    for (Expense e : expensesList) {
        transactions.add(new Transaction(e.getTitle(), e.getAmount(), e.getExpenseDate(), "EXPENSE", e.getCategoryName()));
    }
    for (Income i : incomesList) {
        transactions.add(new Transaction(i.getTitle(), i.getAmount(), i.getIncomeDate(), "INCOME", "Income"));
    }
    
    // Sort transactions by date descending
    Collections.sort(transactions, new Comparator<Transaction>() {
        @Override
        public int compare(Transaction t1, Transaction t2) {
            return t2.date.compareTo(t1.date);
        }
    });
    
    // Get top 5 recent ones
    List<Transaction> recentTransactions = transactions.subList(0, Math.min(transactions.size(), 5));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Smart Expense Tracker</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css" rel="stylesheet">
    <!-- Custom Style -->
    <link href="css/style.css" rel="stylesheet">
    <!-- Theme Manager script -->
    <script src="js/theme.js"></script>
</head>
<body>

    <div class="app-container">
        <!-- Sidebar Navigation -->
        <aside class="sidebar">
            <div class="sidebar-brand">
                <i class="bi bi-wallet2 text-primary"></i>
                <span>Tracker Panel</span>
            </div>
            <ul class="sidebar-menu">
                <li class="sidebar-item active">
                    <a href="dashboard.jsp" class="sidebar-link">
                        <i class="bi bi-speedometer2"></i>Dashboard
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="addIncome.jsp" class="sidebar-link">
                        <i class="bi bi-cash-stack"></i>Manage Income
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="viewExpense.jsp" class="sidebar-link">
                        <i class="bi bi-list-ul"></i>View Expenses
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="addExpense.jsp" class="sidebar-link">
                        <i class="bi bi-plus-circle"></i>Add Expense
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="categories.jsp" class="sidebar-link">
                        <i class="bi bi-tags"></i>Categories
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="reports.jsp" class="sidebar-link">
                        <i class="bi bi-bar-chart-line"></i>Reports & Charts
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="profile.jsp" class="sidebar-link">
                        <i class="bi bi-person-gear"></i>My Profile
                    </a>
                </li>
            </ul>
            <div class="sidebar-footer">
                <a href="logout" class="sidebar-link text-danger">
                    <i class="bi bi-box-arrow-right"></i>Logout
                </a>
            </div>
        </aside>

        <!-- Main Content Panel -->
        <main class="main-content">
            <!-- Content Header -->
            <header class="content-header">
                <div class="header-title">
                    <h2>Welcome back, <%= currentUser.getFullName() %>!</h2>
                    <p>Track, manage, and optimize your monthly budget.</p>
                </div>
                <div class="header-actions">
                    <button id="sidebar-toggle" class="btn btn-outline-primary d-lg-none" type="button">
                        <i class="bi bi-list"></i>
                    </button>
                    <button id="theme-toggle" class="theme-toggle-btn" type="button">
                        <i class="bi bi-moon-stars-fill"></i>
                    </button>
                </div>
            </header>

            <!-- Budget Alert Notifications -->
            <% if (budgetLimit > 0) { %>
                <% if (budgetPercentage >= 100) { %>
                    <div class="budget-alert budget-alert-critical border-danger" role="alert">
                        <i class="bi bi-exclamation-octagon-fill text-danger fs-5"></i>
                        <div>
                            <strong>Critical Warning:</strong> You have exceeded your monthly budget of <strong>₹<%= String.format("%.2f", budgetLimit) %></strong>! (Spent: <%= String.format("%.1f", budgetPercentage) %>%)
                        </div>
                    </div>
                <% } else if (budgetPercentage >= 85) { %>
                    <div class="budget-alert border-warning" role="alert">
                        <i class="bi bi-exclamation-triangle-fill text-warning fs-5"></i>
                        <div>
                            <strong>Budget Alert:</strong> You have utilized <strong><%= String.format("%.1f", budgetPercentage) %>%</strong> of your monthly limit (₹<%= String.format("%.2f", budgetLimit) %>). Try trimming down your non-essential expenses.
                        </div>
                    </div>
                <% } %>
            <% } %>

            <!-- Stats Row Cards -->
            <div class="row g-4 mb-4">
                <div class="col-md-4">
                    <div class="card-stats">
                        <div class="card-stats-icon icon-income">
                            <i class="bi bi-arrow-down-left-circle"></i>
                        </div>
                        <div class="card-stats-title">Total Income</div>
                        <div class="card-stats-value text-success">₹<%= String.format("%.2f", totalIncome) %></div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card-stats">
                        <div class="card-stats-icon icon-expense">
                            <i class="bi bi-arrow-up-right-circle"></i>
                        </div>
                        <div class="card-stats-title">Total Expenses</div>
                        <div class="card-stats-value text-danger">₹<%= String.format("%.2f", totalExpense) %></div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card-stats">
                        <div class="card-stats-icon icon-balance">
                            <i class="bi bi-piggy-bank"></i>
                        </div>
                        <div class="card-stats-title">Remaining Balance</div>
                        <div class="card-stats-value text-primary">₹<%= String.format("%.2f", balance) %></div>
                    </div>
                </div>
            </div>

            <!-- Budget Progress Section -->
            <% if (budgetLimit > 0) { 
                String barClass = "bg-primary";
                if (budgetPercentage >= 100) {
                    barClass = "bg-danger";
                } else if (budgetPercentage >= 85) {
                    barClass = "bg-warning";
                }
            %>
                <div class="custom-table-card mb-4">
                    <h5 class="mb-3 font-semibold"><i class="bi bi-sliders2-vertical text-primary me-2"></i>Monthly Budget Progress</h5>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-secondary small">Spent: ₹<%= String.format("%.2f", totalExpense) %></span>
                        <span class="text-secondary small">Limit: ₹<%= String.format("%.2f", budgetLimit) %></span>
                    </div>
                    <div class="progress" style="height: 12px; border-radius: 6px; background-color: var(--border-color);">
                        <div class="progress-bar <%= barClass %> progress-bar-striped progress-bar-animated" role="progressbar" 
                             style="width: <%= Math.min(budgetPercentage, 100) %>%" 
                             aria-valuenow="<%= budgetPercentage %>" aria-valuemin="0" aria-valuemax="100">
                        </div>
                    </div>
                    <div class="text-end mt-2">
                        <span class="badge <%= budgetPercentage >= 100 ? "bg-danger" : (budgetPercentage >= 85 ? "bg-warning text-dark" : "bg-success") %>">
                            <%= String.format("%.1f", budgetPercentage) %>% Utilized
                        </span>
                    </div>
                </div>
            <% } else { %>
                <div class="custom-table-card mb-4 p-4 text-center bg-body-tertiary">
                    <h6 class="text-secondary mb-2">No monthly budget limit configured.</h6>
                    <p class="text-muted small mb-3">Setting up a budget allows Tracker to warn you when spending goes out of bounds.</p>
                    <a href="profile.jsp" class="btn btn-outline-primary btn-sm"><i class="bi bi-gear me-1"></i>Set Budget Now</a>
                </div>
            <% } %>

            <!-- Recent Transactions & Quick Actions -->
            <div class="row g-4">
                <div class="col-lg-8">
                    <div class="custom-table-card">
                        <h5 class="mb-4 font-semibold"><i class="bi bi-clock-history text-primary me-2"></i>Recent Transactions</h5>
                        <% if (recentTransactions.isEmpty()) { %>
                            <div class="text-center py-4 text-muted">
                                <i class="bi bi-wallet2 fs-2 d-block mb-2 text-secondary"></i>
                                No transactions recorded yet.
                            </div>
                        <% } else { %>
                            <div class="table-responsive">
                                <table class="table align-middle">
                                    <thead>
                                        <tr>
                                            <th>Title</th>
                                            <th>Type</th>
                                            <th>Category</th>
                                            <th>Date</th>
                                            <th class="text-end">Amount</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Transaction t : recentTransactions) { %>
                                            <tr>
                                                <td>
                                                    <span class="font-medium"><%= t.title %></span>
                                                </td>
                                                <td>
                                                    <span class="badge <%= "INCOME".equals(t.type) ? "bg-success-light text-success" : "bg-danger-light text-danger" %>">
                                                        <%= t.type %>
                                                    </span>
                                                </td>
                                                <td>
                                                    <span class="badge-category"><%= t.category %></span>
                                                </td>
                                                <td>
                                                    <span class="text-secondary small"><%= t.date %></span>
                                                </td>
                                                <td class="text-end font-semibold <%= "INCOME".equals(t.type) ? "amount-income" : "amount-expense" %>">
                                                    <%= "INCOME".equals(t.type) ? "+" : "-" %>₹<%= String.format("%.2f", t.amount) %>
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        <% } %>
                    </div>
                </div>

                <div class="col-lg-4">
                    <div class="custom-table-card">
                        <h5 class="mb-4 font-semibold"><i class="bi bi-lightning-charge text-primary me-2"></i>Quick Actions</h5>
                        <div class="d-grid gap-3">
                            <a href="addExpense.jsp" class="btn btn-primary text-start p-3 d-flex align-items-center justify-content-between">
                                <div>
                                    <i class="bi bi-plus-circle-fill me-2 fs-5"></i>
                                    <strong>Record New Expense</strong>
                                    <span class="d-block small text-white-50 font-normal">Log personal payments</span>
                                </div>
                                <i class="bi bi-chevron-right"></i>
                            </a>
                            <a href="addIncome.jsp" class="btn btn-success text-start p-3 text-white d-flex align-items-center justify-content-between">
                                <div>
                                    <i class="bi bi-cash-stack me-2 fs-5"></i>
                                    <strong>Add Income Entry</strong>
                                    <span class="d-block small text-white-50 font-normal">Log incoming revenues</span>
                                </div>
                                <i class="bi bi-chevron-right"></i>
                            </a>
                            <a href="reports.jsp" class="btn btn-info text-start p-3 text-white d-flex align-items-center justify-content-between">
                                <div>
                                    <i class="bi bi-bar-chart-fill me-2 fs-5"></i>
                                    <strong>Analytics Dashboard</strong>
                                    <span class="d-block small text-white-50 font-normal">Export PDF/Excel summaries</span>
                                </div>
                                <i class="bi bi-chevron-right"></i>
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>

    <!-- Bootstrap JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
