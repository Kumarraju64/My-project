package controller;

import dao.IncomeDAO;
import model.Income;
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
 * Controller servlet handling all Income CRUD operations.
 */
@WebServlet("/income")
public class IncomeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private IncomeDAO incomeDAO;

    @Override
    public void init() throws ServletException {
        incomeDAO = new IncomeDAO();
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
                int incomeId = Integer.parseInt(request.getParameter("incomeId"));
                boolean success = incomeDAO.deleteIncome(incomeId, user.getUserId());
                if (success) {
                    session.setAttribute("successMsg", "Income deleted successfully!");
                } else {
                    session.setAttribute("errorMsg", "Failed to delete income entry.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMsg", "Invalid income ID.");
            }
            response.sendRedirect("addIncome.jsp");
        } else {
            response.sendRedirect("addIncome.jsp");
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
                String dateStr = request.getParameter("incomeDate");
                String description = request.getParameter("description");

                Date incomeDate = Date.valueOf(dateStr);

                Income income = new Income();
                income.setUserId(user.getUserId());
                income.setTitle(title.trim());
                income.setAmount(amount);
                income.setIncomeDate(incomeDate);
                income.setDescription(description != null ? description.trim() : "");

                boolean success = incomeDAO.addIncome(income);
                if (success) {
                    session.setAttribute("successMsg", "Income added successfully!");
                } else {
                    session.setAttribute("errorMsg", "Failed to add income. Database error.");
                }
            } catch (Exception e) {
                session.setAttribute("errorMsg", "Failed to add income. Invalid input format.");
            }
            response.sendRedirect("addIncome.jsp");
        } else if ("update".equalsIgnoreCase(action)) {
            try {
                int incomeId = Integer.parseInt(request.getParameter("incomeId"));
                String title = request.getParameter("title");
                double amount = Double.parseDouble(request.getParameter("amount"));
                String dateStr = request.getParameter("incomeDate");
                String description = request.getParameter("description");

                Date incomeDate = Date.valueOf(dateStr);

                Income income = new Income();
                income.setIncomeId(incomeId);
                income.setUserId(user.getUserId());
                income.setTitle(title.trim());
                income.setAmount(amount);
                income.setIncomeDate(incomeDate);
                income.setDescription(description != null ? description.trim() : "");

                boolean success = incomeDAO.updateIncome(income);
                if (success) {
                    session.setAttribute("successMsg", "Income updated successfully!");
                } else {
                    session.setAttribute("errorMsg", "Failed to update income.");
                }
            } catch (Exception e) {
                session.setAttribute("errorMsg", "Failed to update income. Invalid input format.");
            }
            response.sendRedirect("addIncome.jsp");
        }
    }
}
