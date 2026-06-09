package dao;

import model.Expense;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Data Access Object (DAO) handling database operations for the EXPENSE table.
 * Fully supports Dynamic search, filtering, pagination, and charts aggregations.
 */
public class ExpenseDAO {

    /**
     * Adds a new expense entry.
     */
    public boolean addExpense(Expense expense) {
        String sql = "INSERT INTO EXPENSE (USER_ID, CATEGORY_ID, TITLE, AMOUNT, EXPENSE_DATE, DESCRIPTION) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, expense.getUserId());
            ps.setInt(2, expense.getCategoryId());
            ps.setString(3, expense.getTitle());
            ps.setDouble(4, expense.getAmount());
            ps.setDate(5, expense.getExpenseDate());
            ps.setString(6, expense.getDescription());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Updates an expense entry.
     */
    public boolean updateExpense(Expense expense) {
        String sql = "UPDATE EXPENSE SET CATEGORY_ID = ?, TITLE = ?, AMOUNT = ?, EXPENSE_DATE = ?, DESCRIPTION = ? WHERE EXPENSE_ID = ? AND USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, expense.getCategoryId());
            ps.setString(2, expense.getTitle());
            ps.setDouble(3, expense.getAmount());
            ps.setDate(4, expense.getExpenseDate());
            ps.setString(5, expense.getDescription());
            ps.setInt(6, expense.getExpenseId());
            ps.setInt(7, expense.getUserId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Deletes an expense entry.
     */
    public boolean deleteExpense(int expenseId, int userId) {
        String sql = "DELETE FROM EXPENSE WHERE EXPENSE_ID = ? AND USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, expenseId);
            ps.setInt(2, userId);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Retrieves an expense by ID.
     */
    public Expense getExpenseById(int expenseId, int userId) {
        String sql = "SELECT e.*, c.CATEGORY_NAME FROM EXPENSE e JOIN CATEGORY c ON e.CATEGORY_ID = c.CATEGORY_ID WHERE e.EXPENSE_ID = ? AND e.USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, expenseId);
            ps.setInt(2, userId);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Expense expense = new Expense();
                    expense.setExpenseId(rs.getInt("EXPENSE_ID"));
                    expense.setUserId(rs.getInt("USER_ID"));
                    expense.setCategoryId(rs.getInt("CATEGORY_ID"));
                    expense.setTitle(rs.getString("TITLE"));
                    expense.setAmount(rs.getDouble("AMOUNT"));
                    expense.setExpenseDate(rs.getDate("EXPENSE_DATE"));
                    expense.setDescription(rs.getString("DESCRIPTION"));
                    expense.setCategoryName(rs.getString("CATEGORY_NAME"));
                    return expense;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Gets total sum of expenses for a specific user.
     */
    public double getTotalExpenseByUser(int userId) {
        String sql = "SELECT SUM(AMOUNT) FROM EXPENSE WHERE USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.00;
    }

    /**
     * Helper to bind dynamic search parameters to PreparedStatement.
     */
    private int bindFilterParameters(PreparedStatement ps, String title, Integer categoryId, Date startDate, Date endDate, Double minAmt, Double maxAmt) throws SQLException {
        int idx = 2; // Parameter 1 is always USER_ID
        if (title != null && !title.trim().isEmpty()) {
            ps.setString(idx++, "%" + title.trim().toLowerCase() + "%");
        }
        if (categoryId != null && categoryId > 0) {
            ps.setInt(idx++, categoryId);
        }
        if (startDate != null) {
            ps.setDate(idx++, startDate);
        }
        if (endDate != null) {
            ps.setDate(idx++, endDate);
        }
        if (minAmt != null) {
            ps.setDouble(idx++, minAmt);
        }
        if (maxAmt != null) {
            ps.setDouble(idx++, maxAmt);
        }
        return idx;
    }

    /**
     * Dynamic SQL builder for condition appending.
     */
    private String buildFilterConditions(String baseSql, String title, Integer categoryId, Date startDate, Date endDate, Double minAmt, Double maxAmt) {
        StringBuilder sb = new StringBuilder(baseSql);
        if (title != null && !title.trim().isEmpty()) {
            sb.append(" AND LOWER(e.TITLE) LIKE ?");
        }
        if (categoryId != null && categoryId > 0) {
            sb.append(" AND e.CATEGORY_ID = ?");
        }
        if (startDate != null) {
            sb.append(" AND e.EXPENSE_DATE >= ?");
        }
        if (endDate != null) {
            sb.append(" AND e.EXPENSE_DATE <= ?");
        }
        if (minAmt != null) {
            sb.append(" AND e.AMOUNT >= ?");
        }
        if (maxAmt != null) {
            sb.append(" AND e.AMOUNT <= ?");
        }
        return sb.toString();
    }

    /**
     * Gets the count of matching expenses for pagination.
     */
    public int getExpensesCount(int userId, String title, Integer categoryId, Date startDate, Date endDate, Double minAmt, Double maxAmt) {
        String baseSql = "SELECT COUNT(*) FROM EXPENSE e WHERE e.USER_ID = ?";
        String sql = buildFilterConditions(baseSql, title, categoryId, startDate, endDate, minAmt, maxAmt);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            bindFilterParameters(ps, title, categoryId, startDate, endDate, minAmt, maxAmt);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Gets paginated and filtered list of expenses.
     */
    public List<Expense> getExpensesFiltered(int userId, String title, Integer categoryId, Date startDate, Date endDate, Double minAmt, Double maxAmt, int offset, int size) {
        List<Expense> list = new ArrayList<>();
        String baseSql = "SELECT e.*, c.CATEGORY_NAME FROM EXPENSE e JOIN CATEGORY c ON e.CATEGORY_ID = c.CATEGORY_ID WHERE e.USER_ID = ?";
        String sqlWithConditions = buildFilterConditions(baseSql, title, categoryId, startDate, endDate, minAmt, maxAmt);
        String sql = sqlWithConditions + " ORDER BY e.EXPENSE_DATE DESC, e.EXPENSE_ID DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            int nextIdx = bindFilterParameters(ps, title, categoryId, startDate, endDate, minAmt, maxAmt);
            ps.setInt(nextIdx++, offset);
            ps.setInt(nextIdx, size);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Expense expense = new Expense();
                    expense.setExpenseId(rs.getInt("EXPENSE_ID"));
                    expense.setUserId(rs.getInt("USER_ID"));
                    expense.setCategoryId(rs.getInt("CATEGORY_ID"));
                    expense.setTitle(rs.getString("TITLE"));
                    expense.setAmount(rs.getDouble("AMOUNT"));
                    expense.setExpenseDate(rs.getDate("EXPENSE_DATE"));
                    expense.setDescription(rs.getString("DESCRIPTION"));
                    expense.setCategoryName(rs.getString("CATEGORY_NAME"));
                    list.add(expense);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // ==========================================
    // Analytics & Report Operations (Chart.js)
    // ==========================================

    /**
     * Aggregates expenses by category for Pie / Bar chart representation.
     */
    public Map<String, Double> getCategoryWiseReport(int userId) {
        Map<String, Double> report = new HashMap<>();
        String sql = "SELECT c.CATEGORY_NAME, SUM(e.AMOUNT) AS TOTAL FROM EXPENSE e JOIN CATEGORY c ON e.CATEGORY_ID = c.CATEGORY_ID WHERE e.USER_ID = ? GROUP BY c.CATEGORY_NAME";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    report.put(rs.getString("CATEGORY_NAME"), rs.getDouble("TOTAL"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return report;
    }

    /**
     * Aggregates monthly expenses for Bar charts.
     * Orders output by year-month chronologically.
     */
    public Map<String, Double> getMonthlyReport(int userId) {
        Map<String, Double> report = new HashMap<>();
        // TO_CHAR(EXPENSE_DATE, 'YYYY-MM') formats the date in Oracle.
        String sql = "SELECT TO_CHAR(EXPENSE_DATE, 'YYYY-MM') AS MONTH_STR, SUM(AMOUNT) AS TOTAL FROM EXPENSE WHERE USER_ID = ? GROUP BY TO_CHAR(EXPENSE_DATE, 'YYYY-MM') ORDER BY MONTH_STR ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    report.put(rs.getString("MONTH_STR"), rs.getDouble("TOTAL"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return report;
    }

    /**
     * Returns total transactions (both incomes + expenses) for platform statistics.
     */
    public int getTotalTransactionsCount() {
        String sql = "SELECT (SELECT COUNT(*) FROM EXPENSE) + (SELECT COUNT(*) FROM INCOME) FROM DUAL";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
}
