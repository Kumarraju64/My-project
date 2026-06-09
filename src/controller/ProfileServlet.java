package controller;

import dao.UserDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Controller servlet handling User Profile updates, budget updates, and password changes.
 */
@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendRedirect("profile.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("currentUser");
        String action = request.getParameter("action");

        if ("updateProfile".equalsIgnoreCase(action)) {
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String mobile = request.getParameter("mobile");

            if (fullName == null || email == null || fullName.trim().isEmpty() || email.trim().isEmpty()) {
                session.setAttribute("errorMsg", "Full Name and Email are required.");
                response.sendRedirect("profile.jsp");
                return;
            }

            // Check if email is unique to other users
            if (!userDAO.isEmailUnique(email.trim(), user.getUserId())) {
                session.setAttribute("errorMsg", "Email address is already in use by another user.");
                response.sendRedirect("profile.jsp");
                return;
            }

            user.setFullName(fullName.trim());
            user.setEmail(email.trim());
            user.setMobile(mobile != null ? mobile.trim() : "");

            boolean success = userDAO.updateProfile(user);
            if (success) {
                // Refresh user in session
                User freshUser = userDAO.getUserById(user.getUserId());
                session.setAttribute("currentUser", freshUser);
                session.setAttribute("successMsg", "Profile updated successfully!");
            } else {
                session.setAttribute("errorMsg", "Failed to update profile.");
            }
            response.sendRedirect("profile.jsp");

        } else if ("updateBudget".equalsIgnoreCase(action)) {
            try {
                double budget = Double.parseDouble(request.getParameter("budget"));
                if (budget < 0) {
                    session.setAttribute("errorMsg", "Budget limit cannot be negative.");
                    response.sendRedirect("profile.jsp");
                    return;
                }

                boolean success = userDAO.updateBudget(user.getUserId(), budget);
                if (success) {
                    User freshUser = userDAO.getUserById(user.getUserId());
                    session.setAttribute("currentUser", freshUser);
                    session.setAttribute("successMsg", "Monthly budget updated successfully!");
                } else {
                    session.setAttribute("errorMsg", "Failed to update budget limit.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMsg", "Invalid budget amount format.");
            }
            response.sendRedirect("profile.jsp");

        } else if ("changePassword".equalsIgnoreCase(action)) {
            String oldPassword = request.getParameter("oldPassword");
            String newPassword = request.getParameter("newPassword");
            String confirmNewPassword = request.getParameter("confirmNewPassword");

            if (oldPassword == null || newPassword == null || confirmNewPassword == null ||
                oldPassword.isEmpty() || newPassword.isEmpty() || confirmNewPassword.isEmpty()) {
                session.setAttribute("errorMsg", "All password fields are required.");
                response.sendRedirect("profile.jsp");
                return;
            }

            if (!newPassword.equals(confirmNewPassword)) {
                session.setAttribute("errorMsg", "New passwords do not match.");
                response.sendRedirect("profile.jsp");
                return;
            }

            boolean success = userDAO.changePassword(user.getUserId(), user.getUsername(), oldPassword, newPassword);
            if (success) {
                session.setAttribute("successMsg", "Password changed successfully!");
            } else {
                session.setAttribute("errorMsg", "Failed to change password. Please verify your old password.");
            }
            response.sendRedirect("profile.jsp");
        }
    }
}
