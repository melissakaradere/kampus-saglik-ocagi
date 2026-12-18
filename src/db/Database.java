package db;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Single place for the JDBC connection string.
 * Override with the KSO_DB_URL environment variable, e.g.
 * jdbc:sqlserver://localhost:1433;databaseName=MedikoSosyal;user=sa;password=...;encrypt=false
 */
public final class Database {

    private static final String DEFAULT_URL =
            "jdbc:sqlserver://localhost:1433;databaseName=MedikoSosyal;integratedSecurity=true;encrypt=false";

    private Database() {}

    public static String url() {
        String env = System.getenv("KSO_DB_URL");
        return (env == null || env.isBlank()) ? DEFAULT_URL : env;
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url());
    }
}
