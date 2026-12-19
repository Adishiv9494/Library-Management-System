package BackendCode;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Shared local MySQL connection for the Library_Managment_System web application.
 * Configure LIB_DB_URL, LIB_DB_USER and LIB_DB_PASSWORD in the Tomcat process environment.
 */
public final class DatabaseConnection {
    private static final String CONFIGURED_URL = System.getenv().getOrDefault(
        "LIB_DB_URL",
        "jdbc:mysql://localhost:3306/lib_mng_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
    );
    // Supply the local authentication option even if an older environment URL omits it.
    private static final String URL = localUrl(CONFIGURED_URL);

    private static String localUrl(String url) {
        if (!url.matches("(?i)^jdbc:mysql://(?:localhost|127\\.0\\.0\\.1)(?::[0-9]+)?/.*")) {
            return url;
        }
        if (url.matches("(?i).*[?&]allowPublicKeyRetrieval=.*")) {
            return url.replaceAll("(?i)([?&]allowPublicKeyRetrieval=)[^&]*", "$1true");
        }
        return url + (url.contains("?") ? "&" : "?") + "allowPublicKeyRetrieval=true";
    }

    private static final String USER = System.getenv().getOrDefault("LIB_DB_USER", "root");
    private static final String PASSWORD = System.getenv().getOrDefault("LIB_DB_PASSWORD", "");

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("MySQL Connector/J is missing from WEB-INF/lib: " + e.getMessage());
        }
    }

    private DatabaseConnection() { }

    public static Connection getConnection() throws SQLException {
        if (PASSWORD.isEmpty()) {
            throw new SQLException("LIB_DB_PASSWORD is not configured. Set it in the environment used by Tomcat.");
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
