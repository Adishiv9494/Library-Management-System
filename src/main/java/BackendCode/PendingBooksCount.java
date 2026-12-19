package BackendCode;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/PendingBooksCount")
public class PendingBooksCount extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String DB_URL = "jdbc:mysql://localhost:3306/lib_mng_db?useSSL=false&serverTimezone=UTC";
    private static final String DB_USER = "root";
    private static final String DB_PASS = System.getenv().getOrDefault("LIB_DB_PASSWORD", "");

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("text/plain");
        PrintWriter out = response.getWriter();
        int availableCount = 0;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                 // Calculates exact remaining physical books inside the library
                 PreparedStatement ps = conn.prepareStatement("SELECT (SELECT COUNT(*) FROM booksdata) - (SELECT COUNT(*) FROM book_issues WHERE status != 'RETURNED')");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    availableCount = rs.getInt(1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        out.print(availableCount);
    }
}