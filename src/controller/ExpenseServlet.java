package controller;

import dao.ExpenseDAO;
import model.Expense;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;

/**
 * Controller servlet handling all Expense CRUD operations.
 */
@WebServlet("/expense")
public class ExpenseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ExpenseDAO expenseDAO;

    @Override
    public void init() throws ServletException {
        expenseDAO = new ExpenseDAO();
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
                int expenseId = Integer.parseInt(request.getParameter("expenseId"));
                boolean success = expenseDAO.deleteExpense(expenseId, user.getUserId());
                if (success) {
                    session.setAttribute("successMsg", "Expense deleted successfully!");
                } else {
                    session.setAttribute("errorMsg", "Failed to delete expense.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMsg", "Invalid expense ID.");
            }
            response.sendRedirect("viewExpense.jsp");
        } else {
            response.sendRedirect("viewExpense.jsp");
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
            try {
                String title = request.getParameter("title");
                double amount = Double.parseDouble(request.getParameter("amount"));
                int categoryId = Integer.parseInt(request.getParameter("categoryId"));
                String dateStr = request.getParameter("expenseDate");
                String description = request.getParameter("description");

                Date expenseDate = Date.valueOf(dateStr); // Converts yyyy-mm-dd

                Expense expense = new Expense();
                expense.setUserId(user.getUserId());
                expense.setCategoryId(categoryId);
                expense.setTitle(title.trim());
                expense.setAmount(amount);
                expense.setExpenseDate(expenseDate);
                expense.setDescription(description != null ? description.trim() : "");

                boolean success = expenseDAO.addExpense(expense);
                if (success) {
                    session.setAttribute("successMsg", "Expense added successfully!");
                    response.sendRedirect("viewExpense.jsp");
                } else {
                    request.setAttribute("errorMsg", "Failed to add expense. Database error.");
                    request.getRequestDispatcher("addExpense.jsp").forward(request, response);
                }
            } catch (Exception e) {
                request.setAttribute("errorMsg", "Failed to add expense. Invalid input data: " + e.getMessage());
                request.getRequestDispatcher("addExpense.jsp").forward(request, response);
            }
        } else if ("update".equalsIgnoreCase(action)) {
            try {
                int expenseId = Integer.parseInt(request.getParameter("expenseId"));
                String title = request.getParameter("title");
                double amount = Double.parseDouble(request.getParameter("amount"));
                int categoryId = Integer.parseInt(request.getParameter("categoryId"));
                String dateStr = request.getParameter("expenseDate");
                String description = request.getParameter("description");

                Date expenseDate = Date.valueOf(dateStr);

                Expense expense = new Expense();
                expense.setExpenseId(expenseId);
                expense.setUserId(user.getUserId());
                expense.setCategoryId(categoryId);
                expense.setTitle(title.trim());
                expense.setAmount(amount);
                expense.setExpenseDate(expenseDate);
                expense.setDescription(description != null ? description.trim() : "");

                boolean success = expenseDAO.updateExpense(expense);
                if (success) {
                    session.setAttribute("successMsg", "Expense updated successfully!");
                    response.sendRedirect("viewExpense.jsp");
                } else {
                    request.setAttribute("errorMsg", "Failed to update expense.");
                    request.getRequestDispatcher("addExpense.jsp?action=edit&expenseId=" + expenseId).forward(request, response);
                }
            } catch (Exception e) {
                request.setAttribute("errorMsg", "Failed to update expense. Invalid input data.");
                request.getRequestDispatcher("viewExpense.jsp").forward(request, response);
            }
        }
    }
}
