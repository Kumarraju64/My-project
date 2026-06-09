<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User, model.Expense, model.Category, dao.ExpenseDAO, dao.CategoryDAO, java.util.List, java.sql.Date" %>
<%
    // Session Verification
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Instantiating DAOs
    ExpenseDAO expenseDAO = new ExpenseDAO();
    CategoryDAO categoryDAO = new CategoryDAO();
    
    // Retrieve categories for filter dropdown
    List<Category> categories = categoryDAO.getCategoriesByUser(currentUser.getUserId());

    // Reading filter parameters
    String searchTitle = request.getParameter("searchTitle");
    
    Integer filterCategory = null;
    String filterCategoryStr = request.getParameter("filterCategory");
    if (filterCategoryStr != null && !filterCategoryStr.isEmpty()) {
        try {
            filterCategory = Integer.parseInt(filterCategoryStr);
        } catch (NumberFormatException e) {}
    }
    
    Date startDate = null;
    String startDateStr = request.getParameter("startDate");
    if (startDateStr != null && !startDateStr.isEmpty()) {
        try {
            startDate = Date.valueOf(startDateStr);
        } catch (IllegalArgumentException e) {}
    }
    
    Date endDate = null;
    String endDateStr = request.getParameter("endDate");
    if (endDateStr != null && !endDateStr.isEmpty()) {
        try {
            endDate = Date.valueOf(endDateStr);
        } catch (IllegalArgumentException e) {}
    }
    
    Double minAmount = null;
    String minAmountStr = request.getParameter("minAmount");
    if (minAmountStr != null && !minAmountStr.isEmpty()) {
        try {
            minAmount = Double.parseDouble(minAmountStr);
        } catch (NumberFormatException e) {}
    }
    
    Double maxAmount = null;
    String maxAmountStr = request.getParameter("maxAmount");
    if (maxAmountStr != null && !maxAmountStr.isEmpty()) {
        try {
            maxAmount = Double.parseDouble(maxAmountStr);
        } catch (NumberFormatException e) {}
    }

    // Pagination Parameters
    int currentPage = 1;
    int pageSize = 8; // Items per page
    String pageStr = request.getParameter("page");
    if (pageStr != null && !pageStr.isEmpty()) {
        try {
            currentPage = Integer.parseInt(pageStr);
        } catch (NumberFormatException e) {}
    }

    int offset = (currentPage - 1) * pageSize;
    
    // Fetch matching data
    int totalRecords = expenseDAO.getExpensesCount(currentUser.getUserId(), searchTitle, filterCategory, startDate, endDate, minAmount, maxAmount);
    List<Expense> expenses = expenseDAO.getExpensesFiltered(currentUser.getUserId(), searchTitle, filterCategory, startDate, endDate, minAmount, maxAmount, offset, pageSize);
    
    int totalPages = (int) Math.ceil((double) totalRecords / pageSize);
    if (totalPages == 0) {
        totalPages = 1;
    }
    
    // Helper to build current URL filter query parameters for pagination links
    StringBuilder queryParams = new StringBuilder();
    if (searchTitle != null && !searchTitle.isEmpty()) queryParams.append("&searchTitle=").append(searchTitle);
    if (filterCategory != null) queryParams.append("&filterCategory=").append(filterCategory);
    if (startDateStr != null && !startDateStr.isEmpty()) queryParams.append("&startDate=").append(startDateStr);
    if (endDateStr != null && !endDateStr.isEmpty()) queryParams.append("&endDate=").append(endDateStr);
    if (minAmountStr != null && !minAmountStr.isEmpty()) queryParams.append("&minAmount=").append(minAmountStr);
    if (maxAmountStr != null && !maxAmountStr.isEmpty()) queryParams.append("&maxAmount=").append(maxAmountStr);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Expenses - Smart Expense Tracker</title>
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
                <li class="sidebar-item active">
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
                    <h2>Expenses Directory</h2>
                    <p>Search, filter, and audit your personal transactions.</p>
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

            <!-- Search and Filter Form -->
            <div class="custom-table-card mb-4">
                <h6 class="mb-3 font-semibold"><i class="bi bi-funnel text-primary me-2"></i>Filters & Search Parameters</h6>
                <form action="viewExpense.jsp" method="GET">
                    <div class="row g-3">
                        <!-- Search Title -->
                        <div class="col-md-4">
                            <label for="searchTitle" class="form-label small">Search by Title</label>
                            <input type="text" class="form-control" id="searchTitle" name="searchTitle" 
                                   placeholder="e.g. rent, coffee" value="<%= searchTitle != null ? searchTitle : "" %>">
                        </div>
                        <!-- Filter Category -->
                        <div class="col-md-4">
                            <label for="filterCategory" class="form-label small">Category</label>
                            <select class="form-select" id="filterCategory" name="filterCategory">
                                <option value="">All Categories</option>
                                <% for (Category cat : categories) { %>
                                    <option value="<%= cat.getCategoryId() %>" 
                                        <%= (filterCategory != null && filterCategory == cat.getCategoryId()) ? "selected" : "" %>>
                                        <%= cat.getCategoryName() %>
                                    </option>
                                <% } %>
                            </select>
                        </div>
                        <!-- Date Range Starts -->
                        <div class="col-md-2">
                            <label for="startDate" class="form-label small">From Date</label>
                            <input type="date" class="form-control" id="startDate" name="startDate" value="<%= startDateStr != null ? startDateStr : "" %>">
                        </div>
                        <!-- Date Range Ends -->
                        <div class="col-md-2">
                            <label for="endDate" class="form-label small">To Date</label>
                            <input type="date" class="form-control" id="endDate" name="endDate" value="<%= endDateStr != null ? endDateStr : "" %>">
                        </div>

                        <!-- Amount range starts -->
                        <div class="col-md-3">
                            <label for="minAmount" class="form-label small">Min Amount (₹)</label>
                            <input type="number" step="0.01" min="0" class="form-control" id="minAmount" name="minAmount" 
                                   placeholder="0.00" value="<%= minAmountStr != null ? minAmountStr : "" %>">
                        </div>
                        <!-- Amount range ends -->
                        <div class="col-md-3">
                            <label for="maxAmount" class="form-label small">Max Amount (₹)</label>
                            <input type="number" step="0.01" min="0" class="form-control" id="maxAmount" name="maxAmount" 
                                   placeholder="99999.00" value="<%= maxAmountStr != null ? maxAmountStr : "" %>">
                        </div>
                        <!-- Action Buttons -->
                        <div class="col-md-6 d-flex align-items-end gap-2">
                            <a href="viewExpense.jsp" class="btn btn-outline-secondary w-50">
                                <i class="bi bi-arrow-counterclockwise me-1"></i>Reset
                            </a>
                            <button type="submit" class="btn btn-primary w-50">
                                <i class="bi bi-search me-1"></i>Apply Filters
                            </button>
                        </div>
                    </div>
                </form>
            </div>

            <!-- Expenses Directory Table -->
            <div class="custom-table-card">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h5 class="mb-0 font-semibold"><i class="bi bi-receipt text-primary me-2"></i>Expense Listing</h5>
                    <span class="badge bg-secondary font-medium"><%= totalRecords %> records found</span>
                </div>

                <% if (expenses.isEmpty()) { %>
                    <div class="text-center py-5 text-muted">
                        <i class="bi bi-search fs-2 d-block mb-2 text-secondary"></i>
                        No expense logs match the filter criteria.
                    </div>
                <% } else { %>
                    <div class="table-responsive">
                        <table class="table align-middle">
                            <thead>
                                <tr>
                                    <th>Title</th>
                                    <th>Category</th>
                                    <th>Date</th>
                                    <th>Description</th>
                                    <th class="text-end">Amount</th>
                                    <th class="text-center" style="width: 160px;">Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Expense exp : expenses) { %>
                                    <tr>
                                        <td>
                                            <strong class="text-dark-emphasis"><%= exp.getTitle() %></strong>
                                        </td>
                                        <td>
                                            <span class="badge-category"><%= exp.getCategoryName() %></span>
                                        </td>
                                        <td>
                                            <span class="text-secondary small"><%= exp.getExpenseDate() %></span>
                                        </td>
                                        <td class="text-secondary small text-truncate" style="max-width: 200px;">
                                            <%= (exp.getDescription() != null && !exp.getDescription().isEmpty()) ? exp.getDescription() : "-" %>
                                        </td>
                                        <td class="text-end font-semibold amount-expense">
                                            -₹<%= String.format("%.2f", exp.getAmount()) %>
                                        </td>
                                        <td class="text-center">
                                            <div class="btn-group">
                                                <a href="addExpense.jsp?action=edit&expenseId=<%= exp.getExpenseId() %>" 
                                                   class="btn btn-outline-primary btn-sm" title="Edit">
                                                    <i class="bi bi-pencil-square"></i>
                                                </a>
                                                <a href="expense?action=delete&expenseId=<%= exp.getExpenseId() %>" 
                                                   class="btn btn-outline-danger btn-sm" title="Delete"
                                                   onclick="return confirm('Are you sure you want to delete this expense?')">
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
                        <nav class="d-flex justify-content-between align-items-center mt-4" aria-label="Expense pagination">
                            <span class="small text-secondary">
                                Showing page <strong><%= currentPage %></strong> of <strong><%= totalPages %></strong>
                            </span>
                            
                            <ul class="pagination pagination-sm mb-0">
                                <!-- Previous Button -->
                                <li class="page-item <%= (currentPage == 1) ? "disabled" : "" %>">
                                    <a class="page-link" href="viewExpense.jsp?page=<%= currentPage - 1 %><%= queryParams.toString() %>" aria-label="Previous">
                                        <span aria-hidden="true">&laquo; Previous</span>
                                    </a>
                                </li>
                                
                                <!-- Page Numbers -->
                                <% for (int i = 1; i <= totalPages; i++) { %>
                                    <li class="page-item <%= (i == currentPage) ? "active" : "" %>">
                                        <a class="page-link" href="viewExpense.jsp?page=<%= i %><%= queryParams.toString() %>"><%= i %></a>
                                    </li>
                                <% } %>
                                
                                <!-- Next Button -->
                                <li class="page-item <%= (currentPage == totalPages) ? "disabled" : "" %>">
                                    <a class="page-link" href="viewExpense.jsp?page=<%= currentPage + 1 %><%= queryParams.toString() %>" aria-label="Next">
                                        <span aria-hidden="true">Next &raquo;</span>
                                    </a>
                                </li>
                            </ul>
                        </nav>
                    <% } %>
                <% } %>
            </div>
        </main>
    </div>

    <!-- Bootstrap JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
