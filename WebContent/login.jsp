<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Smart Expense Tracker</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css" rel="stylesheet">
    <!-- Custom Style -->
    <link href="css/style.css" rel="stylesheet">
    <!-- Theme Manager script -->
    <script src="js/theme.js"></script>
</head>
<body class="auth-wrapper">

    <div class="auth-card">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h4 class="auth-title">
                <i class="bi bi-wallet2 text-primary me-2"></i>Smart Expense Tracker
            </h4>
            <button id="theme-toggle" class="theme-toggle-btn" type="button">
                <i class="bi bi-moon-stars-fill"></i>
            </button>
        </div>
        <p class="auth-subtitle">Sign in to manage your budget and track expenses.</p>

        <!-- Message Alerts -->
        <%
            String errorMsg = (String) request.getAttribute("errorMsg");
            String successMsg = (String) request.getAttribute("successMsg");
            
            // Check session messages as well
            if (errorMsg == null && session.getAttribute("errorMsg") != null) {
                errorMsg = (String) session.getAttribute("errorMsg");
                session.removeAttribute("errorMsg");
            }
            if (successMsg == null && session.getAttribute("successMsg") != null) {
                successMsg = (String) session.getAttribute("successMsg");
                session.removeAttribute("successMsg");
            }
        %>
        <% if (errorMsg != null) { %>
            <div class="alert alert-danger d-flex align-items-center mb-4" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i>
                <div><%= errorMsg %></div>
            </div>
        <% } %>
        <% if (successMsg != null) { %>
            <div class="alert alert-success d-flex align-items-center mb-4" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i>
                <div><%= successMsg %></div>
            </div>
        <% } %>

        <form action="login" method="POST">
            <!-- Role Selector -->
            <div class="mb-4">
                <label class="form-label d-block">Login As</label>
                <div class="btn-group w-100" role="group">
                    <input type="radio" class="btn-check" name="role" id="roleUser" value="user" checked>
                    <label class="btn btn-outline-primary w-50" for="roleUser">
                        <i class="bi bi-person me-1"></i>User
                    </label>
                    
                    <input type="radio" class="btn-check" name="role" id="roleAdmin" value="admin">
                    <label class="btn btn-outline-primary w-50" for="roleAdmin">
                        <i class="bi bi-shield-lock me-1"></i>Admin
                    </label>
                </div>
            </div>

            <!-- Username Field -->
            <div class="mb-3">
                <label for="username" class="form-label">Username</label>
                <div class="input-group">
                    <span class="input-group-text"><i class="bi bi-person text-secondary"></i></span>
                    <input type="text" class="form-control" id="username" name="username" placeholder="Enter username" required>
                </div>
            </div>

            <!-- Password Field -->
            <div class="mb-4">
                <div class="d-flex justify-content-between">
                    <label for="password" class="form-label">Password</label>
                </div>
                <div class="input-group">
                    <span class="input-group-text"><i class="bi bi-lock text-secondary"></i></span>
                    <input type="password" class="form-control" id="password" name="password" placeholder="Enter password" required>
                </div>
            </div>

            <!-- Submit Button -->
            <button type="submit" class="btn btn-primary w-100 mb-3">
                <i class="bi bi-box-arrow-in-right me-2"></i>Sign In
            </button>

            <!-- Registration Link -->
            <div class="text-center">
                <span class="text-secondary small">Don't have an account? </span>
                <a href="register.jsp" class="text-decoration-none small fw-semibold">Sign Up</a>
            </div>
        </form>
    </div>

    <!-- Bootstrap JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
