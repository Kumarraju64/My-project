package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * DBConnection provides JDBC connections to the Oracle Database.
 * This class uses standard JDBC with preloaded Oracle Thin Driver.
 */
public class DBConnection {

    // Oracle Database connection parameters
    // Change host, port, SID/Service Name, username, and password as per your Oracle DB installation.
    private static final String DB_URL = "jdbc:oracle:thin:@localhost:1521:xe"; 
    private static final String DB_USER = "system";
    private static final String DB_PASSWORD = "oracle";
    private static final String DB_DRIVER = "oracle.jdbc.driver.OracleDriver";

    static {
        try {
            // Load Oracle JDBC Driver
            Class.forName(DB_DRIVER);
        } catch (ClassNotFoundException e) {
            System.err.println("Error: Oracle JDBC Driver not found in classpath.");
            e.printStackTrace();
        }
    }

    /**
     * Obtains a Connection to the Oracle database.
     * @return Connection object
     * @throws SQLException if connection fails
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
    }
}
