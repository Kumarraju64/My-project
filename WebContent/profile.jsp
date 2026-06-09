<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%
    // Session Verification
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - Smart Expense Tracker</title>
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
                <li class="sidebar-item active">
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
                    <h2>Account Configuration</h2>
                    <p>Manage personal profile properties, monthly budgets, and security keys.</p>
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
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i><%= successMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>
            <%
                if (errorMsg != null) {
                    session.removeAttribute("errorMsg");
            %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i><%= errorMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <div class="row g-4">
                <!-- Profile Settings Card -->
                <div class="col-lg-6">
                    <div class="custom-table-card">
                        <h5 class="mb-4"><i class="bi bi-person text-primary me-2"></i>Personal Details</h5>
                        <form action="profile" method="POST" onsubmit="return validateProfileForm()">
                            <input type="hidden" name="action" value="updateProfile">
                            
                            <div class="mb-3">
                                <label for="fullName" class="form-label">Full Name <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="fullName" name="fullName" value="<%= currentUser.getFullName() %>">
                            </div>
                            
                            <div class="mb-3">
                                <label for="email" class="form-label">Email Address <span class="text-danger">*</span></label>
                                <input type="email" class="form-control" id="email" name="email" value="<%= currentUser.getEmail() %>">
                            </div>
                            
                            <div class="mb-3">
                                <label for="username" class="form-label">Username</label>
                                <input type="text" class="form-control text-secondary" id="username" value="<%= currentUser.getUsername() %>" disabled>
                                <span class="text-muted small">Username cannot be modified.</span>
                            </div>
                            
                            <div class="mb-4">
                                <label for="mobile" class="form-label">Mobile Number</label>
                                <input type="text" class="form-control" id="mobile" name="mobile" value="<%= currentUser.getMobile() %>">
                            </div>
                            
                            <button type="submit" class="btn btn-primary w-100">
                                <i class="bi bi-save me-2"></i>Save Profile Details
                            </button>
                        </form>
                    </div>
                </div>

                <!-- Budget Limits & Passwords Card -->
                <div class="col-lg-6">
                    <!-- Budget Settings Card -->
                    <div class="custom-table-card mb-4">
                        <h5 class="mb-4"><i class="bi bi-sliders text-primary me-2"></i>Monthly Spending Budget</h5>
                        <form action="profile" method="POST">
                            <input type="hidden" name="action" value="updateBudget">
                            
                            <div class="mb-4">
                                <label for="budget" class="form-label">Monthly Limit (₹)</label>
                                <div class="input-group">
                                    <span class="input-group-text">₹</span>
                                    <input type="number" step="0.01" min="0" class="form-control" id="budget" name="budget" value="<%= currentUser.getBudget() %>" required>
                                </div>
                                <span class="text-secondary small">Set to 0 to disable alerts. Warning alerts fire when spending exceeds 85% and 100%.</span>
                            </div>
                            
                            <button type="submit" class="btn btn-primary w-100">
                                <i class="bi bi-arrow-repeat me-2"></i>Update Budget Limit
                            </button>
                        </form>
                    </div>

                    <!-- Security Change Password Card -->
                    <div class="custom-table-card">
                        <h5 class="mb-4"><i class="bi bi-shield-lock text-primary me-2"></i>Security & Password</h5>
                        <form action="profile" method="POST" onsubmit="return validateChangePasswordForm()">
                            <input type="hidden" name="action" value="changePassword">
                            
                            <div class="mb-3">
                                <label for="oldPassword" class="form-label">Current Password</label>
                                <input type="password" class="form-control" id="oldPassword" name="oldPassword" placeholder="******">
                            </div>
                            
                            <div class="mb-3">
                                <label for="newPassword" class="form-label">New Password</label>
                                <input type="password" class="form-control" id="newPassword" name="newPassword" placeholder="******">
                            </div>
                            
                            <div class="mb-4">
                                <label for="confirmNewPassword" class="form-label">Confirm New Password</label>
                                <input type="password" class="form-control" id="confirmNewPassword" name="confirmNewPassword" placeholder="******">
                            </div>
                            
                            <button type="submit" class="btn btn-outline-danger w-100">
                                <i class="bi bi-key me-2"></i>Change Security Password
                            </button>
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
