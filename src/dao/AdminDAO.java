package dao;

import util.DBConnection;
import util.PasswordHasher;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Data Access Object (DAO) handling database operations for the ADMIN table.
 */
public class AdminDAO {

    /**
     * Validates administrator credentials.
     * @return true if credentials are valid, false otherwise.
     */
    public boolean validateAdmin(String username, String password) {
        String sql = "SELECT * FROM ADMIN WHERE USERNAME = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String storedPassword = rs.getString("PASSWORD");
                    // Hash input password with salt (username) and compare
                    String inputHashed = PasswordHasher.hashPassword(password, username);
                    return storedPassword.equals(inputHashed);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
