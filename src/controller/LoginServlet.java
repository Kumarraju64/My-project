package controller;

import dao.UserDAO;
import dao.AdminDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Controller servlet handling user and administrator login requests.
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;
    private AdminDAO adminDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        adminDAO = new AdminDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendRedirect("login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String role = request.getParameter("role"); // "user" or "admin"

        if (username == null || password == null || username.trim().isEmpty() || password.trim().isEmpty()) {
            request.setAttribute("errorMsg", "Please enter username and password.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        HttpSession session = request.getSession(true);

        if ("admin".equalsIgnoreCase(role)) {
            // Admin Authentication
            boolean isAdminValid = adminDAO.validateAdmin(username.trim(), password);
            if (isAdminValid) {
                session.setAttribute("adminUser", username.trim());
                response.sendRedirect("admin.jsp");
            } else {
                request.setAttribute("errorMsg", "Invalid Admin credentials.");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        } else {
            // User Authentication
            User user = userDAO.validateUser(username.trim(), password);
            if (user != null) {
                session.setAttribute("currentUser", user);
                response.sendRedirect("dashboard.jsp");
            } else {
                request.setAttribute("errorMsg", "Invalid Username or Password.");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        }
    }
}
