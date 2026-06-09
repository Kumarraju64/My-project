package dao;

import model.Category;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object (DAO) handling database operations for the CATEGORY table.
 */
public class CategoryDAO {

    /**
     * Adds a custom user-defined category.
     */
    public boolean addCategory(Category category) {
        String sql = "INSERT INTO CATEGORY (CATEGORY_NAME, USER_ID) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, category.getCategoryName());
            if (category.getUserId() != null) {
                ps.setInt(2, category.getUserId());
            } else {
                ps.setNull(2, Types.INTEGER);
            }
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Updates a custom category name. System categories (USER_ID is null) cannot be modified by regular users.
     */
    public boolean updateCategory(Category category) {
        String sql = "UPDATE CATEGORY SET CATEGORY_NAME = ? WHERE CATEGORY_ID = ? AND USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, category.getCategoryName());
            ps.setInt(2, category.getCategoryId());
            if (category.getUserId() != null) {
                ps.setInt(3, category.getUserId());
            } else {
                return false; // Cannot update system categories
            }
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Deletes a category if it belongs to the user. System categories cannot be deleted.
     */
    public boolean deleteCategory(int categoryId, int userId) {
        String sql = "DELETE FROM CATEGORY WHERE CATEGORY_ID = ? AND USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, categoryId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Retrieves all categories accessible to a specific user (System-wide + User-specific).
     */
    public List<Category> getCategoriesByUser(int userId) {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM CATEGORY WHERE USER_ID IS NULL OR USER_ID = ? ORDER BY USER_ID NULLS FIRST, CATEGORY_NAME ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Category category = new Category();
                    category.setCategoryId(rs.getInt("CATEGORY_ID"));
                    category.setCategoryName(rs.getString("CATEGORY_NAME"));
                    
                    int userVal = rs.getInt("USER_ID");
                    if (rs.wasNull()) {
                        category.setUserId(null);
                    } else {
                        category.setUserId(userVal);
                    }
                    list.add(category);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Fetches a single category by its ID.
     */
    public Category getCategoryById(int categoryId) {
        String sql = "SELECT * FROM CATEGORY WHERE CATEGORY_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Category category = new Category();
                    category.setCategoryId(rs.getInt("CATEGORY_ID"));
                    category.setCategoryName(rs.getString("CATEGORY_NAME"));
                    
                    int userVal = rs.getInt("USER_ID");
                    if (rs.wasNull()) {
                        category.setUserId(null);
                    } else {
                        category.setUserId(userVal);
                    }
                    return category;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
}
