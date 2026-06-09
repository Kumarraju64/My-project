package dao;

import model.User;
import util.DBConnection;
import util.PasswordHasher;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object (DAO) handling database operations for the USERS table.
 */
public class UserDAO {

    /**
     * Registers a new user in the database.
     * Enforces unique email and username check.
     */
    public boolean registerUser(User user) {
        String sql = "INSERT INTO USERS (FULL_NAME, EMAIL, USERNAME, PASSWORD, MOBILE, BUDGET) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getUsername());
            
            // Secure hashing of password with salt (username)
            String hashedPassword = PasswordHasher.hashPassword(user.getPassword(), user.getUsername());
            ps.setString(4, hashedPassword);
            
            ps.setString(5, user.getMobile());
            ps.setDouble(6, user.getBudget());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Validates user credentials.
     * @return User object if credentials are correct, null otherwise.
     */
    public User validateUser(String username, String password) {
        String sql = "SELECT * FROM USERS WHERE USERNAME = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String storedPassword = rs.getString("PASSWORD");
                    // Hash input password with salt (username) and compare
                    String inputHashed = PasswordHasher.hashPassword(password, username);
                    if (storedPassword.equals(inputHashed)) {
                        User user = new User();
                        user.setUserId(rs.getInt("USER_ID"));
                        user.setFullName(rs.getString("FULL_NAME"));
                        user.setEmail(rs.getString("EMAIL"));
                        user.setUsername(rs.getString("USERNAME"));
                        user.setMobile(rs.getString("MOBILE"));
                        user.setBudget(rs.getDouble("BUDGET"));
                        user.setCreatedAt(rs.getTimestamp("CREATED_AT"));
                        return user;
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Fetches user details by user ID.
     */
    public User getUserById(int userId) {
        String sql = "SELECT * FROM USERS WHERE USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setUserId(rs.getInt("USER_ID"));
                    user.setFullName(rs.getString("FULL_NAME"));
                    user.setEmail(rs.getString("EMAIL"));
                    user.setUsername(rs.getString("USERNAME"));
                    user.setMobile(rs.getString("MOBILE"));
                    user.setBudget(rs.getDouble("BUDGET"));
                    user.setCreatedAt(rs.getTimestamp("CREATED_AT"));
                    return user;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Checks if email is already registered.
     */
    public boolean isEmailUnique(String email, int excludeUserId) {
        String sql = "SELECT COUNT(*) FROM USERS WHERE EMAIL = ? AND USER_ID <> ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, email);
            ps.setInt(2, excludeUserId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) == 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Checks if username is already registered.
     */
    public boolean isUsernameUnique(String username) {
        String sql = "SELECT COUNT(*) FROM USERS WHERE USERNAME = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) == 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Updates user personal profile (Full Name, Mobile, Email).
     */
    public boolean updateProfile(User user) {
        String sql = "UPDATE USERS SET FULL_NAME = ?, EMAIL = ?, MOBILE = ? WHERE USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getMobile());
            ps.setInt(4, user.getUserId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Updates a user's monthly budget limit.
     */
    public boolean updateBudget(int userId, double budget) {
        String sql = "UPDATE USERS SET BUDGET = ? WHERE USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setDouble(1, budget);
            ps.setInt(2, userId);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Updates a user's password. Verifies old password first.
     */
    public boolean changePassword(int userId, String username, String oldPassword, String newPassword) {
        String verifySql = "SELECT PASSWORD FROM USERS WHERE USER_ID = ?";
        String updateSql = "UPDATE USERS SET PASSWORD = ? WHERE USER_ID = ?";
        
        try (Connection conn = DBConnection.getConnection()) {
            // 1. Verify old password
            try (PreparedStatement psVerify = conn.prepareStatement(verifySql)) {
                psVerify.setInt(1, userId);
                try (ResultSet rs = psVerify.executeQuery()) {
                    if (rs.next()) {
                        String storedHash = rs.getString("PASSWORD");
                        String inputOldHashed = PasswordHasher.hashPassword(oldPassword, username);
                        if (!storedHash.equals(inputOldHashed)) {
                            return false; // Old password doesn't match
                        }
                    } else {
                        return false; // User not found
                    }
                }
            }
            
            // 2. Update to new password
            try (PreparedStatement psUpdate = conn.prepareStatement(updateSql)) {
                String inputNewHashed = PasswordHasher.hashPassword(newPassword, username);
                psUpdate.setString(1, inputNewHashed);
                psUpdate.setInt(2, userId);
                return psUpdate.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // ==========================================
    // Admin Operations
    // ==========================================

    /**
     * Fetches all registered users on the platform.
     */
    public List<User> getAllUsers() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT USER_ID, FULL_NAME, EMAIL, USERNAME, MOBILE, BUDGET, CREATED_AT FROM USERS ORDER BY CREATED_AT DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                User user = new User();
                user.setUserId(rs.getInt("USER_ID"));
                user.setFullName(rs.getString("FULL_NAME"));
                user.setEmail(rs.getString("EMAIL"));
                user.setUsername(rs.getString("USERNAME"));
                user.setMobile(rs.getString("MOBILE"));
                user.setBudget(rs.getDouble("BUDGET"));
                user.setCreatedAt(rs.getTimestamp("CREATED_AT"));
                list.add(user);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Deletes a user by user ID.
     */
    public boolean deleteUser(int userId) {
        String sql = "DELETE FROM USERS WHERE USER_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Counts the total number of users in the system.
     */
    public int getTotalUsersCount() {
        String sql = "SELECT COUNT(*) FROM USERS";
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
