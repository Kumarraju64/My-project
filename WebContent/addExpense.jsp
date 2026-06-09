<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User, model.Expense, model.Category, dao.ExpenseDAO, dao.CategoryDAO, java.util.List" %>
<%
    // Session Verification
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    CategoryDAO categoryDAO = new CategoryDAO();
    List<Category> categories = categoryDAO.getCategoriesByUser(currentUser.getUserId());

    // Check if we are in "Edit" mode
    String action = request.getParameter("action");
    Expense existingExpense = null;
    if ("edit".equalsIgnoreCase(action)) {
        try {
            int expenseId = Integer.parseInt(request.getParameter("expenseId"));
            ExpenseDAO expenseDAO = new ExpenseDAO();
            existingExpense = expenseDAO.getExpenseById(expenseId, currentUser.getUserId());
        } catch (NumberFormatException e) {
            // Log & ignore (existingExpense will be null, falling back to Add mode)
        }
    }
    
    boolean isEditMode = (existingExpense != null);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= isEditMode ? "Edit Expense" : "Add Expense" %> - Smart Expense Tracker</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css" rel="stylesheet">
    <!-- Custom Style -->
    <link href="css/style.css" rel="stylesheet">
    <!-- Theme Manager script -->
    <script src="js/theme.js"></script>
    <!-- Validation helper script -->
    <script src="js/validation.js"></script>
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
                <li class="sidebar-item">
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
                <li class="sidebar-item <%= !isEditMode ? "active" : "" %>">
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
                    <h2><%= isEditMode ? "Modify Expense Log" : "Record New Expense" %></h2>
                    <p><%= isEditMode ? "Update details of an existing payment record." : "Enter transaction details to update your remaining balance." %></p>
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

            <!-- Alerts for Success/Error -->
            <%
                String errorMsg = (String) request.getAttribute("errorMsg");
                if (errorMsg == null && session.getAttribute("errorMsg") != null) {
                    errorMsg = (String) session.getAttribute("errorMsg");
                    session.removeAttribute("errorMsg");
                }
            %>
            <% if (errorMsg != null) { %>
                <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i><%= errorMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <!-- Add/Edit Form Card -->
            <div class="row">
                <div class="col-lg-8 mx-auto">
                    <div class="custom-table-card">
                        <h5 class="mb-4">
                            <i class="bi <%= isEditMode ? "bi-pencil-square" : "bi-plus-circle" %> text-primary me-2"></i>
                            <%= isEditMode ? "Edit Transaction #" + existingExpense.getExpenseId() : "New Transaction Details" %>
                        </h5>
                        
                        <form action="expense" method="POST" onsubmit="return validateTransactionForm()">
                            <input type="hidden" name="action" value="<%= isEditMode ? "update" : "add" %>">
                            <% if (isEditMode) { %>
                                <input type="hidden" name="expenseId" value="<%= existingExpense.getExpenseId() %>">
                            <% } %>

                            <!-- Title Field -->
                            <div class="mb-3">
                                <label for="title" class="form-label">Expense Title / Item Name <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="title" name="title" 
                                       placeholder="e.g. Weekly Groceries, Restaurant bill" 
                                       value="<%= isEditMode ? existingExpense.getTitle() : "" %>" required>
                            </div>

                            <div class="row">
                                <!-- Amount Field -->
                                <div class="col-md-6 mb-3">
                                    <label for="amount" class="form-label">Amount (₹) <span class="text-danger">*</span></label>
                                    <div class="input-group">
                                        <span class="input-group-text">₹</span>
                                        <input type="number" step="0.01" min="0.01" class="form-control" id="amount" name="amount" 
                                               placeholder="0.00" 
                                               value="<%= isEditMode ? existingExpense.getAmount() : "" %>" required>
                                    </div>
                                </div>
                                <!-- Category Field -->
                                <div class="col-md-6 mb-3">
                                    <label for="categoryId" class="form-label">Expense Category <span class="text-danger">*</span></label>
                                    <select class="form-select" id="categoryId" name="categoryId" required>
                                        <option value="" disabled <%= !isEditMode ? "selected" : "" %>>Select category</option>
                                        <% for (Category cat : categories) { %>
                                            <option value="<%= cat.getCategoryId() %>" 
                                                <%= (isEditMode && cat.getCategoryId() == existingExpense.getCategoryId()) ? "selected" : "" %>>
                                                <%= cat.getCategoryName() %>
                                            </option>
                                        <% } %>
                                    </select>
                                </div>
                            </div>

                            <!-- Date Field -->
                            <div class="mb-3">
                                <label for="expenseDate" class="form-label">Transaction Date <span class="text-danger">*</span></label>
                                <input type="date" class="form-control" id="expenseDate" name="expenseDate" 
                                       value="<%= isEditMode ? existingExpense.getExpenseDate().toString() : new java.sql.Date(System.currentTimeMillis()).toString() %>" required>
                            </div>

                            <!-- Description Field -->
                            <div class="mb-4">
                                <label for="description" class="form-label">Description / Remarks</label>
                                <textarea class="form-control" id="description" name="description" rows="3" 
                                          placeholder="Additional details..."><%= isEditMode ? existingExpense.getDescription() : "" %></textarea>
                            </div>

                            <!-- Form Actions -->
                            <div class="d-flex gap-3">
                                <a href="viewExpense.jsp" class="btn btn-outline-secondary w-50">
                                    <i class="bi bi-x-circle me-1"></i>Cancel
                                </a>
                                <button type="submit" class="btn btn-primary w-50">
                                    <i class="bi <%= isEditMode ? "bi-check-circle" : "bi-plus-circle" %> me-1"></i>
                                    <%= isEditMode ? "Save Changes" : "Record Expense" %>
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </main>
    </div>

    <!-- Bootstrap JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
