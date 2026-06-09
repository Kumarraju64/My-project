<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - Smart Expense Tracker</title>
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
<body class="auth-wrapper">

    <div class="auth-card">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h4 class="auth-title">
                <i class="bi bi-wallet2 text-primary me-2"></i>Register Account
            </h4>
            <button id="theme-toggle" class="theme-toggle-btn" type="button">
                <i class="bi bi-moon-stars-fill"></i>
            </button>
        </div>
        <p class="auth-subtitle">Create a free account to track your budget and savings.</p>

        <!-- Message Alerts -->
        <%
            String errorMsg = (String) request.getAttribute("errorMsg");
        %>
        <% if (errorMsg != null) { %>
            <div class="alert alert-danger d-flex align-items-center mb-4" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i>
                <div><%= errorMsg %></div>
            </div>
        <% } %>

        <form action="register" method="POST" onsubmit="return validateRegisterForm()">
            
            <!-- Full Name Field -->
            <div class="mb-3">
                <label for="fullName" class="form-label">Full Name <span class="text-danger">*</span></label>
                <div class="input-group">
                    <span class="input-group-text"><i class="bi bi-person text-secondary"></i></span>
                    <input type="text" class="form-control" id="fullName" name="fullName" placeholder="John Doe">
                </div>
            </div>

            <!-- Email Field -->
            <div class="mb-3">
                <label for="email" class="form-label">Email Address <span class="text-danger">*</span></label>
                <div class="input-group">
                    <span class="input-group-text"><i class="bi bi-envelope text-secondary"></i></span>
                    <input type="email" class="form-control" id="email" name="email" placeholder="john@example.com">
                </div>
            </div>

            <!-- Username Field -->
            <div class="mb-3">
                <label for="username" class="form-label">Username <span class="text-danger">*</span></label>
                <div class="input-group">
                    <span class="input-group-text"><i class="bi bi-card-text text-secondary"></i></span>
                    <input type="text" class="form-control" id="username" name="username" placeholder="john_doe">
                </div>
            </div>

            <!-- Mobile Field -->
            <div class="mb-3">
                <label for="mobile" class="form-label">Mobile Number</label>
                <div class="input-group">
                    <span class="input-group-text"><i class="bi bi-phone text-secondary"></i></span>
                    <input type="text" class="form-control" id="mobile" name="mobile" placeholder="10-digit number">
                </div>
            </div>

            <!-- Password Fields -->
            <div class="row">
                <div class="col-md-6 mb-3">
                    <label for="password" class="form-label">Password <span class="text-danger">*</span></label>
                    <div class="input-group">
                        <span class="input-group-text"><i class="bi bi-lock text-secondary"></i></span>
                        <input type="password" class="form-control" id="password" name="password" placeholder="******">
                    </div>
                </div>
                <div class="col-md-6 mb-3">
                    <label for="confirmPassword" class="form-label">Confirm <span class="text-danger">*</span></label>
                    <div class="input-group">
                        <span class="input-group-text"><i class="bi bi-lock-fill text-secondary"></i></span>
                        <input type="password" class="form-control" id="confirmPassword" name="confirmPassword" placeholder="******">
                    </div>
                </div>
            </div>

            <!-- Submit Button -->
            <button type="submit" class="btn btn-primary w-100 mb-3 mt-2">
                <i class="bi bi-person-plus me-2"></i>Create Account
            </button>

            <!-- Login Link -->
            <div class="text-center">
                <span class="text-secondary small">Already have an account? </span>
                <a href="login.jsp" class="text-decoration-none small fw-semibold">Sign In</a>
            </div>
        </form>
    </div>

    <!-- Bootstrap JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
