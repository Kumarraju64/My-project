/**
 * Smart Expense Tracker - Client-side validation helper
 */

// Form Validation for Registration
function validateRegisterForm() {
    const fullName = document.getElementById("fullName").value.trim();
    const email = document.getElementById("email").value.trim();
    const username = document.getElementById("username").value.trim();
    const password = document.getElementById("password").value;
    const confirmPassword = document.getElementById("confirmPassword").value;
    const mobile = document.getElementById("mobile").value.trim();
    
    // Clear previous errors
    clearErrors();

    let isValid = true;

    if (fullName === "") {
        showError("fullName", "Full name is required.");
        isValid = false;
    }

    if (email === "") {
        showError("email", "Email is required.");
        isValid = false;
    } else if (!validateEmail(email)) {
        showError("email", "Please enter a valid email address.");
        isValid = false;
    }

    if (username === "") {
        showError("username", "Username is required.");
        isValid = false;
    } else if (username.length < 4) {
        showError("username", "Username must be at least 4 characters long.");
        isValid = false;
    }

    if (password === "") {
        showError("password", "Password is required.");
        isValid = false;
    } else if (password.length < 6) {
        showError("password", "Password must be at least 6 characters long.");
        isValid = false;
    }

    if (confirmPassword === "") {
        showError("confirmPassword", "Please confirm your password.");
        isValid = false;
    } else if (password !== confirmPassword) {
        showError("confirmPassword", "Passwords do not match.");
        isValid = false;
    }

    if (mobile !== "" && !/^[0-9]{10}$/.test(mobile)) {
        showError("mobile", "Please enter a valid 10-digit mobile number.");
        isValid = false;
    }

    return isValid;
}

// Form Validation for Profile Update
function validateProfileForm() {
    const fullName = document.getElementById("fullName").value.trim();
    const email = document.getElementById("email").value.trim();
    const mobile = document.getElementById("mobile").value.trim();

    clearErrors();
    let isValid = true;

    if (fullName === "") {
        showError("fullName", "Full name is required.");
        isValid = false;
    }

    if (email === "") {
        showError("email", "Email is required.");
        isValid = false;
    } else if (!validateEmail(email)) {
        showError("email", "Please enter a valid email address.");
        isValid = false;
    }

    if (mobile !== "" && !/^[0-9]{10}$/.test(mobile)) {
        showError("mobile", "Please enter a valid 10-digit mobile number.");
        isValid = false;
    }

    return isValid;
}

// Form Validation for Password Change
function validateChangePasswordForm() {
    const oldPassword = document.getElementById("oldPassword").value;
    const newPassword = document.getElementById("newPassword").value;
    const confirmNewPassword = document.getElementById("confirmNewPassword").value;

    clearErrors();
    let isValid = true;

    if (oldPassword === "") {
        showError("oldPassword", "Old password is required.");
        isValid = false;
    }

    if (newPassword === "") {
        showError("newPassword", "New password is required.");
        isValid = false;
    } else if (newPassword.length < 6) {
        showError("newPassword", "New password must be at least 6 characters long.");
        isValid = false;
    }

    if (confirmNewPassword === "") {
        showError("confirmNewPassword", "Please confirm your new password.");
        isValid = false;
    } else if (newPassword !== confirmNewPassword) {
        showError("confirmNewPassword", "New passwords do not match.");
        isValid = false;
    }

    return isValid;
}

// Form Validation for Incomes and Expenses
function validateTransactionForm() {
    const title = document.getElementById("title").value.trim();
    const amountStr = document.getElementById("amount").value.trim();
    
    // Clear previous errors
    clearErrors();
    let isValid = true;

    if (title === "") {
        showError("title", "Title is required.");
        isValid = false;
    }

    if (amountStr === "") {
        showError("amount", "Amount is required.");
        isValid = false;
    } else {
        const amount = parseFloat(amountStr);
        if (isNaN(amount) || amount <= 0) {
            showError("amount", "Amount must be a positive number greater than 0.");
            isValid = false;
        }
    }

    return isValid;
}

// Utility Validation Helpers
function validateEmail(email) {
    const re = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    return re.test(email);
}

function showError(fieldId, message) {
    const field = document.getElementById(fieldId);
    if (field) {
        field.classList.add("is-invalid");
        
        // Find if error message div already exists, if not create one
        let errorDiv = field.nextElementSibling;
        if (!errorDiv || !errorDiv.classList.contains("invalid-feedback")) {
            errorDiv = document.createElement("div");
            errorDiv.className = "invalid-feedback";
            field.parentNode.insertBefore(errorDiv, field.nextSibling);
        }
        errorDiv.textContent = message;
    }
}

function clearErrors() {
    const inputs = document.querySelectorAll(".form-control, .form-select");
    inputs.forEach(input => {
        input.classList.remove("is-invalid");
    });
}
