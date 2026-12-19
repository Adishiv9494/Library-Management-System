package BackendCode;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.google.gson.Gson;

@WebServlet("/DefaulterStudentsServlet")
public class DefaulterStudentsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        Map<String,Object> result = new LinkedHashMap<>();
        List<Map<String,Object>> rows = new ArrayList<>();
        String sql = "SELECT DISTINCT crn, student_name, contact, course, status, due_date, fine_amount "
                   + "FROM book_issues WHERE status='DEFAULTER' OR (status<>'RETURNED' AND due_date < DATE_SUB(CURDATE(), INTERVAL 15 DAY)) "
                   + "ORDER BY student_name";
        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String,Object> row = new LinkedHashMap<>();
                row.put("crn", rs.getString("crn"));
                row.put("studentName", rs.getString("student_name"));
                row.put("contact", rs.getString("contact"));
                row.put("course", rs.getString("course"));
                row.put("status", "DEFAULTER");
                row.put("dueDate", rs.getDate("due_date") == null ? null : rs.getDate("due_date").toString());
                row.put("fineAmount", rs.getBigDecimal("fine_amount"));
                rows.add(row);
            }
            result.put("success", true);
            result.put("data", rows);
        } catch (Exception e) {
            log("Unable to load defaulter students", e);
            result.put("success", false);
            result.put("message", "Unable to load defaulter students. Check the local database connection.");
        }
        response.getWriter().write(new Gson().toJson(result));
    }
}
