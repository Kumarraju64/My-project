package controller;

import dao.CategoryDAO;
import model.Category;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Controller servlet handling Category CRUD operations.
 */
@WebServlet("/category")
public class CategoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CategoryDAO categoryDAO;

    @Override
    public void init() throws ServletException {
        categoryDAO = new CategoryDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("currentUser");
        String action = request.getParameter("action");

        if ("delete".equalsIgnoreCase(action)) {
            try {
                int categoryId = Integer.parseInt(request.getParameter("categoryId"));
                
                // Double-check if the category is custom (not system default) before deleting
                Category cat = categoryDAO.getCategoryById(categoryId);
                if (cat != null && cat.getUserId() != null && cat.getUserId() == user.getUserId()) {
                    boolean success = categoryDAO.deleteCategory(categoryId, user.getUserId());
                    if (success) {
                        session.setAttribute("successMsg", "Custom category deleted successfully!");
                    } else {
                        session.setAttribute("errorMsg", "Failed to delete category.");
                    }
                } else {
                    session.setAttribute("errorMsg", "Access Denied: Cannot delete default system categories.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMsg", "Invalid category ID.");
            }
            response.sendRedirect("categories.jsp");
        } else {
            response.sendRedirect("categories.jsp");
        }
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

        if ("add".equalsIgnoreCase(action)) {
            String categoryName = request.getParameter("categoryName");
            if (categoryName == null || categoryName.trim().isEmpty()) {
                session.setAttribute("errorMsg", "Category name cannot be empty.");
                response.sendRedirect("categories.jsp");
                return;
            }

            Category category = new Category();
            category.setCategoryName(categoryName.trim());
            category.setUserId(user.getUserId()); // Custom category for this user

            boolean success = categoryDAO.addCategory(category);
            if (success) {
                session.setAttribute("successMsg", "Custom category added successfully!");
            } else {
                session.setAttribute("errorMsg", "Failed to add category. Name might already exist.");
            }
            response.sendRedirect("categories.jsp");
        } else if ("update".equalsIgnoreCase(action)) {
            try {
                int categoryId = Integer.parseInt(request.getParameter("categoryId"));
                String categoryName = request.getParameter("categoryName");

                if (categoryName == null || categoryName.trim().isEmpty()) {
                    session.setAttribute("errorMsg", "Category name cannot be empty.");
                    response.sendRedirect("categories.jsp");
                    return;
                }

                // Check if user is allowed to edit it (custom categories only)
                Category cat = categoryDAO.getCategoryById(categoryId);
                if (cat != null && cat.getUserId() != null && cat.getUserId() == user.getUserId()) {
                    cat.setCategoryName(categoryName.trim());
                    boolean success = categoryDAO.updateCategory(cat);
                    if (success) {
                        session.setAttribute("successMsg", "Category updated successfully!");
                    } else {
                        session.setAttribute("errorMsg", "Failed to update category. Name might be duplicate.");
                    }
                } else {
                    session.setAttribute("errorMsg", "Access Denied: Cannot modify default system categories.");
                }
            } catch (Exception e) {
                session.setAttribute("errorMsg", "Failed to update category. Invalid inputs.");
            }
            response.sendRedirect("categories.jsp");
        }
    }
}
