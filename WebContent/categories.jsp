<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User, model.Category, dao.CategoryDAO, java.util.List" %>
<%
    // Session Verification
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    CategoryDAO categoryDAO = new CategoryDAO();
    List<Category> categories = categoryDAO.getCategoriesByUser(currentUser.getUserId());

    // Check if we are in "Edit" mode for a custom category
    String action = request.getParameter("action");
    Category existingCategory = null;
    if ("edit".equalsIgnoreCase(action)) {
        try {
            int categoryId = Integer.parseInt(request.getParameter("categoryId"));
            existingCategory = categoryDAO.getCategoryById(categoryId);
            // Ensure the user owns this category before editing
            if (existingCategory == null || existingCategory.getUserId() == null || 
                existingCategory.getUserId() != currentUser.getUserId()) {
                existingCategory = null; // Revert if system default or not owned
            }
        } catch (NumberFormatException e) {
            // Log & ignore
        }
    }
    
    boolean isEditMode = (existingCategory != null);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Categories - Smart Expense Tracker</title>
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
                <li class="sidebar-item active">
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
                    <h2>Category Management</h2>
                    <p>Add custom tags to organize and structure your transaction logs.</p>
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
                <!-- Add/Edit Category Form Card -->
                <div class="col-lg-4">
                    <div class="custom-table-card">
                        <h5 class="mb-4">
                            <i class="bi <%= isEditMode ? "bi-pencil-square" : "bi-plus-circle" %> text-primary me-2"></i>
                            <%= isEditMode ? "Edit Custom Category" : "Add Custom Category" %>
                        </h5>
                        
                        <form action="category" method="POST">
                            <input type="hidden" name="action" value="<%= isEditMode ? "update" : "add" %>">
                            <% if (isEditMode) { %>
                                <input type="hidden" name="categoryId" value="<%= existingCategory.getCategoryId() %>">
                            <% } %>

                            <div class="mb-4">
                                <label for="categoryName" class="form-label">Category Name <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="categoryName" name="categoryName" 
                                       placeholder="e.g. Subscriptions, Gifts" 
                                       value="<%= isEditMode ? existingCategory.getCategoryName() : "" %>" required>
                                <span class="text-secondary small d-block mt-2">Custom categories can be selected when recording new expenses.</span>
                            </div>

                            <% if (isEditMode) { %>
                                <div class="d-flex gap-2">
                                    <a href="categories.jsp" class="btn btn-outline-secondary w-50">Cancel</a>
                                    <button type="submit" class="btn btn-primary w-50">Save</button>
                                </div>
                            <% } else { %>
                                <button type="submit" class="btn btn-primary w-100">
                                    <i class="bi bi-plus-circle me-1"></i>Create Category
                                </button>
                            <% } %>
                        </form>
                    </div>
                </div>

                <!-- Categories Directory List -->
                <div class="col-lg-8">
                    <div class="custom-table-card">
                        <h5 class="mb-4"><i class="bi bi-tags text-primary me-2"></i>Categories Directory</h5>
                        
                        <div class="table-responsive">
                            <table class="table align-middle">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Category Name</th>
                                        <th>Access Level</th>
                                        <th class="text-center" style="width: 140px;">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Category cat : categories) { 
                                        boolean isSystemCat = (cat.getUserId() == null);
                                    %>
                                        <tr>
                                            <td><%= cat.getCategoryId() %></td>
                                            <td><strong><%= cat.getCategoryName() %></strong></td>
                                            <td>
                                                <span class="badge <%= isSystemCat ? "bg-primary-light text-primary" : "bg-warning-light text-warning" %>">
                                                    <%= isSystemCat ? "Global System Default" : "User Customized" %>
                                                </span>
                                            </td>
                                            <td class="text-center">
                                                <% if (!isSystemCat) { %>
                                                    <div class="btn-group">
                                                        <a href="categories.jsp?action=edit&categoryId=<%= cat.getCategoryId() %>" 
                                                           class="btn btn-outline-primary btn-sm" title="Edit">
                                                            <i class="bi bi-pencil-square"></i>
                                                        </a>
                                                        <a href="category?action=delete&categoryId=<%= cat.getCategoryId() %>" 
                                                           class="btn btn-outline-danger btn-sm" title="Delete"
                                                           onclick="return confirm('Are you sure you want to delete this custom category? Expenses using this category will also be deleted!')">
                                                            <i class="bi bi-trash3"></i>
                                                        </a>
                                                    </div>
                                                <% } else { %>
                                                    <span class="text-secondary small font-normal">- Locked -</span>
                                                <% } %>
                                            </td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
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
