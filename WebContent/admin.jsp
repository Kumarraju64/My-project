<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User, dao.UserDAO, dao.ExpenseDAO, java.util.List" %>
<%
    // Admin Session Verification
    String adminUser = (String) session.getAttribute("adminUser");
    if (adminUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    UserDAO userDAO = new UserDAO();
    ExpenseDAO expenseDAO = new ExpenseDAO();

    List<User> usersList = userDAO.getAllUsers();
    int totalUsers = userDAO.getTotalUsersCount();
    int totalTransactions = expenseDAO.getTotalTransactionsCount();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Panel - Smart Expense Tracker</title>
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
        <!-- Sidebar Navigation (Admin Edition) -->
        <aside class="sidebar">
            <div class="sidebar-brand">
                <i class="bi bi-shield-lock-fill text-danger"></i>
                <span>Admin Console</span>
            </div>
            <ul class="sidebar-menu">
                <li class="sidebar-item active">
                    <a href="admin.jsp" class="sidebar-link">
                        <i class="bi bi-speedometer2"></i>User Statistics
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
                    <h2>Administrator Console</h2>
                    <p>System statistics, audit trails, and user management controls.</p>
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

            <!-- Admin Stats Cards -->
            <div class="row g-4 mb-4">
                <div class="col-md-6">
                    <div class="card-stats">
                        <div class="card-stats-icon icon-balance">
                            <i class="bi bi-people-fill text-primary"></i>
                        </div>
                        <div class="card-stats-title">Total Registered Users</div>
                        <div class="card-stats-value text-primary"><%= totalUsers %></div>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="card-stats">
                        <div class="card-stats-icon icon-income">
                            <i class="bi bi-arrow-left-right text-success"></i>
                        </div>
                        <div class="card-stats-title">Total System Transactions</div>
                        <div class="card-stats-value text-success"><%= totalTransactions %></div>
                    </div>
                </div>
            </div>

            <!-- Registered Users Table -->
            <div class="custom-table-card">
                <h5 class="mb-4"><i class="bi bi-people me-2 text-primary"></i>Registered Users Directory</h5>
                <% if (usersList.isEmpty()) { %>
                    <div class="text-center py-5 text-muted">
                        <i class="bi bi-person-x fs-2 d-block mb-2 text-secondary"></i>
                        No users registered in the system.
                    </div>
                <% } else { %>
                    <div class="table-responsive">
                        <table class="table align-middle">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Full Name</th>
                                    <th>Username</th>
                                    <th>Email</th>
                                    <th>Mobile</th>
                                    <th class="text-end">Budget Set</th>
                                    <th>Joined Date</th>
                                    <th class="text-center">Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (User u : usersList) { %>
                                    <tr>
                                        <td><%= u.getUserId() %></td>
                                        <td><strong><%= u.getFullName() %></strong></td>
                                        <td><span class="badge bg-secondary"><%= u.getUsername() %></span></td>
                                        <td><%= u.getEmail() %></td>
                                        <td><%= (u.getMobile() != null && !u.getMobile().isEmpty()) ? u.getMobile() : "-" %></td>
                                        <td class="text-end">₹<%= String.format("%.2f", u.getBudget()) %></td>
                                        <td class="text-secondary small"><%= u.getCreatedAt() %></td>
                                        <td class="text-center">
                                            <a href="admin?action=deleteUser&userId=<%= u.getUserId() %>" 
                                               class="btn btn-outline-danger btn-sm"
                                               onclick="return confirm('Are you sure you want to delete this user? All their transactions will be deleted permanently.')">
                                                <i class="bi bi-trash3 me-1"></i>Delete
                                            </a>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
            </div>
        </main>
    </div>

    <!-- Bootstrap JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
