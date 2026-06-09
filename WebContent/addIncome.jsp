<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User, model.Income, dao.IncomeDAO, java.util.List, java.sql.Date" %>
<%
    // Session Verification
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    IncomeDAO incomeDAO = new IncomeDAO();
    
    // Check if we are in "Edit" mode
    String action = request.getParameter("action");
    Income existingIncome = null;
    if ("edit".equalsIgnoreCase(action)) {
        try {
            int incomeId = Integer.parseInt(request.getParameter("incomeId"));
            existingIncome = incomeDAO.getIncomeById(incomeId, currentUser.getUserId());
        } catch (NumberFormatException e) {
            // Log & ignore (existingIncome falls back to null, i.e. Add mode)
        }
    }
    
    boolean isEditMode = (existingIncome != null);

    // Pagination for Income list (simple offset fetch)
    int currentPage = 1;
    int pageSize = 6;
    String pageStr = request.getParameter("page");
    if (pageStr != null && !pageStr.isEmpty()) {
        try {
            currentPage = Integer.parseInt(pageStr);
        } catch (NumberFormatException e) {}
    }
    int offset = (currentPage - 1) * pageSize;
    
    int totalIncomes = incomeDAO.getIncomesCountByUser(currentUser.getUserId());
    List<Income> incomesList = incomeDAO.getIncomesByUserPaged(currentUser.getUserId(), offset, pageSize);
    
    int totalPages = (int) Math.ceil((double) totalIncomes / pageSize);
    if (totalPages == 0) {
        totalPages = 1;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Income - Smart Expense Tracker</title>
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
                <li class="sidebar-item active">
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
                    <h2>Income Management</h2>
                    <p>Log monthly revenues, salaries, and side dividends.</p>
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
                String successMsg = (String) session.getAttribute("successMsg");
                String errorMsg = (String) session.getAttribute("errorMsg");
                if (successMsg != null) {
                    session.removeAttribute("successMsg");
            %>
                <div class="alert alert-success alert-dismissible fade show mb-4" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i><%= successMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>
            <%
                if (errorMsg != null) {
                    session.removeAttribute("errorMsg");
            %>
                <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i><%= errorMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <div class="row g-4">
                <!-- Add/Edit Income Form Card -->
                <div class="col-lg-4">
                    <div class="custom-table-card">
                        <h5 class="mb-4">
                            <i class="bi <%= isEditMode ? "bi-pencil-square" : "bi-plus-circle" %> text-primary me-2"></i>
                            <%= isEditMode ? "Edit Income Details" : "Record Income" %>
                        </h5>
                        
                        <form action="income" method="POST" onsubmit="return validateTransactionForm()">
                            <input type="hidden" name="action" value="<%= isEditMode ? "update" : "add" %>">
                            <% if (isEditMode) { %>
                                <input type="hidden" name="incomeId" value="<%= existingIncome.getIncomeId() %>">
                            <% } %>

                            <!-- Title Field -->
                            <div class="mb-3">
                                <label for="title" class="form-label">Income Title <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="title" name="title" 
                                       placeholder="e.g. Monthly Salary, Sales gig" 
                                       value="<%= isEditMode ? existingIncome.getTitle() : "" %>" required>
                            </div>

                            <!-- Amount Field -->
                            <div class="mb-3">
                                <label for="amount" class="form-label">Amount (₹) <span class="text-danger">*</span></label>
                                <div class="input-group">
                                    <span class="input-group-text">₹</span>
                                    <input type="number" step="0.01" min="0.01" class="form-control" id="amount" name="amount" 
                                           placeholder="0.00" 
                                           value="<%= isEditMode ? existingIncome.getAmount() : "" %>" required>
                                </div>
                            </div>

                            <!-- Date Field -->
                            <div class="mb-3">
                                <label for="incomeDate" class="form-label">Date Received <span class="text-danger">*</span></label>
                                <input type="date" class="form-control" id="incomeDate" name="incomeDate" 
                                       value="<%= isEditMode ? existingIncome.getIncomeDate().toString() : new java.sql.Date(System.currentTimeMillis()).toString() %>" required>
                            </div>

                            <!-- Description Field -->
                            <div class="mb-4">
                                <label for="description" class="form-label">Description / Remarks</label>
                                <textarea class="form-control" id="description" name="description" rows="3" 
                                          placeholder="Additional details..."><%= isEditMode ? existingIncome.getDescription() : "" %></textarea>
                            </div>

                            <!-- Form Actions -->
                            <% if (isEditMode) { %>
                                <div class="d-flex gap-2">
                                    <a href="addIncome.jsp" class="btn btn-outline-secondary w-50">Cancel</a>
                                    <button type="submit" class="btn btn-primary w-50">Save</button>
                                </div>
                            <% } else { %>
                                <button type="submit" class="btn btn-primary w-100">
                                    <i class="bi bi-plus-circle me-1"></i>Record Income
                                </button>
                            <% } %>
                        </form>
                    </div>
                </div>

                <!-- Income History Directory List -->
                <div class="col-lg-8">
                    <div class="custom-table-card">
                        <h5 class="mb-4"><i class="bi bi-clock-history text-primary me-2"></i>Income History Log</h5>
                        
                        <% if (incomesList.isEmpty()) { %>
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-cash fs-2 d-block mb-2 text-secondary"></i>
                                No income entries recorded yet.
                            </div>
                        <% } else { %>
                            <div class="table-responsive">
                                <table class="table align-middle">
                                    <thead>
                                        <tr>
                                            <th>Title</th>
                                            <th>Date</th>
                                            <th>Description</th>
                                            <th class="text-end">Amount</th>
                                            <th class="text-center" style="width: 140px;">Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Income inc : incomesList) { %>
                                            <tr>
                                                <td><strong><%= inc.getTitle() %></strong></td>
                                                <td><span class="text-secondary small"><%= inc.getIncomeDate() %></span></td>
                                                <td class="text-secondary small text-truncate" style="max-width: 180px;">
                                                    <%= (inc.getDescription() != null && !inc.getDescription().isEmpty()) ? inc.getDescription() : "-" %>
                                                </td>
                                                <td class="text-end font-semibold amount-income">
                                                    +₹<%= String.format("%.2f", inc.getAmount()) %>
                                                </td>
                                                <td class="text-center">
                                                    <div class="btn-group">
                                                        <a href="addIncome.jsp?action=edit&incomeId=<%= inc.getIncomeId() %>" 
                                                           class="btn btn-outline-primary btn-sm" title="Edit">
                                                            <i class="bi bi-pencil-square"></i>
                                                        </a>
                                                        <a href="income?action=delete&incomeId=<%= inc.getIncomeId() %>" 
                                                           class="btn btn-outline-danger btn-sm" title="Delete"
                                                           onclick="return confirm('Are you sure you want to delete this income entry?')">
                                                            <i class="bi bi-trash3"></i>
                                                        </a>
                                                    </div>
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>

                            <!-- Pagination Controls -->
                            <% if (totalPages > 1) { %>
                                <nav class="d-flex justify-content-between align-items-center mt-4" aria-label="Income pagination">
                                    <span class="small text-secondary">
                                        Showing page <strong><%= currentPage %></strong> of <strong><%= totalPages %></strong>
                                    </span>
                                    
                                    <ul class="pagination pagination-sm mb-0">
                                        <!-- Previous Button -->
                                        <li class="page-item <%= (currentPage == 1) ? "disabled" : "" %>">
                                            <a class="page-link" href="addIncome.jsp?page=<%= currentPage - 1 %>" aria-label="Previous">
                                                <span aria-hidden="true">&laquo; Previous</span>
                                            </a>
                                        </li>
                                        
                                        <!-- Page Numbers -->
                                        <% for (int i = 1; i <= totalPages; i++) { %>
                                            <li class="page-item <%= (i == currentPage) ? "active" : "" %>">
                                                <a class="page-link" href="addIncome.jsp?page=<%= i %>"><%= i %></a>
                                            </li>
                                        <% } %>
                                        
                                        <!-- Next Button -->
                                        <li class="page-item <%= (currentPage == totalPages) ? "disabled" : "" %>">
                                            <a class="page-link" href="addIncome.jsp?page=<%= currentPage + 1 %>" aria-label="Next">
                                                <span aria-hidden="true">Next &raquo;</span>
                                            </a>
                                        </li>
                                    </ul>
                                </nav>
                            <% } %>
                        <% } %>
                    </div>
                </div>
            </div>
        </main>
    </div>

    <!-- Bootstrap JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
