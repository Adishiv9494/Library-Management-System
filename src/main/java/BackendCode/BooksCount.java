package BackendCode;

import java.io.IOException;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/BooksCount")
public class BooksCount extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("text/plain");
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/lib_mng_db?useSSL=false&serverTimezone=UTC", "root", System.getenv().getOrDefault("LIB_DB_PASSWORD", ""));
            
            PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM booksdata");
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                response.getWriter().write(String.valueOf(rs.getInt(1)));
            } else {
                response.getWriter().write("0");
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) { response.getWriter().write("0"); }
    }
}