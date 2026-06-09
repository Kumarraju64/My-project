package dao;

import model.Income;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object (DAO) handling database operations for the INCOME table.
 */
public class IncomeDAO {

    /**
     * Adds a new income entry.
     */
    public boolean addIncome(Income income) {
        String sql = "INSERT INTO INCOME (USER_ID, TITLE, AMOUNT, INCOME_DATE, DESCRIPTION) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, income.getUserId());
            ps.setString(2, income.getTitle());
            ps.setDouble(3, income.getAmount());
            ps.setDate(4, income.getIncomeDate());
            ps.setString(5, income.getDescription());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Updates an income entry.
     */
    public boolean updateIncome(Income income) {
        String sql = "UPDATE INCOME SET TITLE = ?, AMOUNT = ?, INCOME_DATE = ?, DESCRIPTION = ? WHERE INCOME_ID = ? AND USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, income.getTitle());
            ps.setDouble(2, income.getAmount());
            ps.setDate(3, income.getIncomeDate());
            ps.setString(4, income.getDescription());
            ps.setInt(5, income.getIncomeId());
            ps.setInt(6, income.getUserId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Deletes an income entry.
     */
    public boolean deleteIncome(int incomeId, int userId) {
        String sql = "DELETE FROM INCOME WHERE INCOME_ID = ? AND USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, incomeId);
            ps.setInt(2, userId);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Retrieves an income entry by ID.
     */
    public Income getIncomeById(int incomeId, int userId) {
        String sql = "SELECT * FROM INCOME WHERE INCOME_ID = ? AND USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, incomeId);
            ps.setInt(2, userId);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Income income = new Income();
                    income.setIncomeId(rs.getInt("INCOME_ID"));
                    income.setUserId(rs.getInt("USER_ID"));
                    income.setTitle(rs.getString("TITLE"));
                    income.setAmount(rs.getDouble("AMOUNT"));
                    income.setIncomeDate(rs.getDate("INCOME_DATE"));
                    income.setDescription(rs.getString("DESCRIPTION"));
                    return income;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Gets total sum of incomes for a specific user.
     */
    public double getTotalIncomeByUser(int userId) {
        String sql = "SELECT SUM(AMOUNT) FROM INCOME WHERE USER_ID = ?";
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
     * Retrieves the count of income transactions for pagination.
     */
    public int getIncomesCountByUser(int userId) {
        String sql = "SELECT COUNT(*) FROM INCOME WHERE USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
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
     * Gets all income entries for a user, ordered by date descending.
     */
    public List<Income> getIncomesByUser(int userId) {
        List<Income> list = new ArrayList<>();
        String sql = "SELECT * FROM INCOME WHERE USER_ID = ? ORDER BY INCOME_DATE DESC, INCOME_ID DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Income income = new Income();
                    income.setIncomeId(rs.getInt("INCOME_ID"));
                    income.setUserId(rs.getInt("USER_ID"));
                    income.setTitle(rs.getString("TITLE"));
                    income.setAmount(rs.getDouble("AMOUNT"));
                    income.setIncomeDate(rs.getDate("INCOME_DATE"));
                    income.setDescription(rs.getString("DESCRIPTION"));
                    list.add(income);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Gets paginated list of incomes for table display.
     */
    public List<Income> getIncomesByUserPaged(int userId, int offset, int size) {
        List<Income> list = new ArrayList<>();
        String sql = "SELECT * FROM INCOME WHERE USER_ID = ? ORDER BY INCOME_DATE DESC, INCOME_ID DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ps.setInt(2, offset);
            ps.setInt(3, size);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Income income = new Income();
                    income.setIncomeId(rs.getInt("INCOME_ID"));
                    income.setUserId(rs.getInt("USER_ID"));
                    income.setTitle(rs.getString("TITLE"));
                    income.setAmount(rs.getDouble("AMOUNT"));
                    income.setIncomeDate(rs.getDate("INCOME_DATE"));
                    income.setDescription(rs.getString("DESCRIPTION"));
                    list.add(income);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
