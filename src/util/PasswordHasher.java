package util;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * Utility class to encrypt passwords using salted SHA-256.
 * Zero external dependency.
 */
public class PasswordHasher {

    /**
     * Hashes a plain-text password using SHA-256 algorithm and a salt (usually the username).
     * 
     * @param password The plain-text password to hash
     * @param salt The unique salt (usually username) to append
     * @return Hexadecimal representation of the SHA-256 hash
     */
    public static String hashPassword(String password, String salt) {
        if (password == null || salt == null) {
            return null;
        }
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            // Salting prevents rainbow table attacks
            String input = password + salt;
            byte[] hash = md.digest(input.getBytes());
            
            // Convert byte array to hexadecimal string
            StringBuilder hexString = new StringBuilder();
            for (byte b : hash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) {
                    hexString.append('0');
                }
                hexString.append(hex);
            }
            return hexString.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("Error hashing password: SHA-256 algorithm not available.", e);
        }
    }
}
