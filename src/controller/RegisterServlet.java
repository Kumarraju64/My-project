package controller;

import dao.UserDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Controller servlet handling user registration requests.
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendRedirect("register.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String mobile = request.getParameter("mobile");

        // Simple validation
        if (fullName == null || email == null || username == null || 
            password == null || confirmPassword == null || 
            fullName.trim().isEmpty() || email.trim().isEmpty() || username.trim().isEmpty()) {
            
            request.setAttribute("errorMsg", "Please fill in all required fields.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        if (!password.equals(confirmPassword)) {
            request.setAttribute("errorMsg", "Passwords do not match.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // Check uniqueness of username and email
        if (!userDAO.isUsernameUnique(username)) {
            request.setAttribute("errorMsg", "Username already exists. Please choose another one.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        if (!userDAO.isEmailUnique(email, 0)) {
            request.setAttribute("errorMsg", "Email address already registered.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // Create user object and register
        User user = new User();
        user.setFullName(fullName.trim());
        user.setEmail(email.trim());
        user.setUsername(username.trim());
        user.setPassword(password); // Will be hashed inside userDAO.registerUser
        user.setMobile(mobile != null ? mobile.trim() : "");
        user.setBudget(0.00); // Default budget

        boolean success = userDAO.registerUser(user);
        if (success) {
            request.setAttribute("successMsg", "Registration successful! Please login.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        } else {
            request.setAttribute("errorMsg", "Registration failed due to a database error. Please try again.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }
}
