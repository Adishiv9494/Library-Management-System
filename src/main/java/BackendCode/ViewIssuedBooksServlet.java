package BackendCode;

import java.io.IOException;
import java.sql.*;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.google.gson.Gson;

@WebServlet("/ViewIssuedBooks")
public class ViewIssuedBooksServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        Map<String,Object> result = new LinkedHashMap<>();
        List<Map<String,Object>> data = new ArrayList<>();
        String crn = trim(request.getParameter("crn"));
        String name = trim(request.getParameter("studentName"));
        String course = trim(request.getParameter("course"));
        String from = trim(request.getParameter("fromDate"));
        String to = trim(request.getParameter("toDate"));

        StringBuilder sql = new StringBuilder(
            "SELECT issue_id, crn, student_name, contact, course, accession_number, book_title, author, edition, issue_date, due_date, status, fine_amount "
          + "FROM book_issues WHERE UPPER(TRIM(COALESCE(status, 'ISSUED'))) <> 'RETURNED' AND return_date IS NULL");
        if (crn != null) sql.append(" AND crn LIKE ?");
        if (name != null) sql.append(" AND student_name LIKE ?");
        if (course != null) sql.append(" AND course = ?");
        if (from != null) sql.append(" AND issue_date >= ?");
        if (to != null) sql.append(" AND issue_date <= ?");
        sql.append(" ORDER BY due_date ASC");

        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int i = 1;
            if (crn != null) ps.setString(i++, "%" + crn + "%");
            if (name != null) ps.setString(i++, "%" + name + "%");
            if (course != null) ps.setString(i++, course);
            if (from != null) ps.setDate(i++, java.sql.Date.valueOf(from));
            if (to != null) ps.setDate(i++, java.sql.Date.valueOf(to));
            try (ResultSet rs = ps.executeQuery()) {
                LocalDate today = LocalDate.now();
                while (rs.next()) {
                    int id = rs.getInt("issue_id");
                    java.sql.Date due = rs.getDate("due_date");
                    String status = rs.getString("status");
                    if (status == null || status.trim().isEmpty()) status = "ISSUED";
                    double fine = rs.getBigDecimal("fine_amount") == null ? 0.0 : rs.getBigDecimal("fine_amount").doubleValue();
                    if (due != null && !"RETURNED".equalsIgnoreCase(status)) {
                        long overdueDays = ChronoUnit.DAYS.between(due.toLocalDate(), today);
                        if (overdueDays > 0) {
                            status = overdueDays >= 15 ? "DEFAULTER" : "OVERDUE";
                            fine = overdueDays * 5.0;

                        }
                    }
                    Map<String,Object> row = new LinkedHashMap<>();
                    row.put("issueId", id);
                    row.put("crn", rs.getString("crn"));
                    row.put("studentName", rs.getString("student_name"));
                    row.put("contact", rs.getString("contact"));
                    row.put("course", rs.getString("course"));
                    row.put("accessionNumber", rs.getInt("accession_number"));
                    row.put("bookTitle", rs.getString("book_title"));
                    row.put("author", rs.getString("author"));
                    row.put("edition", rs.getString("edition"));
                    row.put("issueDate", rs.getDate("issue_date") == null ? null : rs.getDate("issue_date").toString());
                    row.put("dueDate", due == null ? null : due.toString());
                    row.put("status", status);
                    row.put("fineAmount", fine);
                    data.add(row);
                }
            }
            result.put("success", true);
            result.put("data", data);
        } catch (Exception e) {
            log("Unable to load issued books", e);
            result.put("success", false);
            result.put("data", Collections.emptyList());
            if (e instanceof SQLException && ((SQLException)e).getErrorCode() == 1146) {
                result.put("message", "Required table book_issues is missing in the configured database. Check LIB_DB_URL and restore the table from your backup.");
            } else {
                result.put("message", "Unable to load issued books. Check Tomcat Console for the database error.");
            }
        }
        response.getWriter().write(new Gson().toJson(result));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }

    private String trim(String s) { return s == null || s.trim().isEmpty() ? null : s.trim(); }
}
