package BackendCode;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.google.gson.Gson;

@WebServlet("/ViewIssuedBooks")
public class ViewIssuedBooksServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String DB_URL = "jdbc:mysql://library-db-service-adihpcl9598-1e40.k.aivencloud.com:18683/defaultdb?useSSL=true&requireSSL=true&autoReconnect=true&serverTimezone=UTC";
    private static final String DB_USER = "avnadmin";
    private static final String DB_PASS = "AVNS_M_y84BDpUY38oAAS0w1";

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Map<String, Object> result = new HashMap<>();
        List<Map<String, Object>> dataList = new ArrayList<>();

        String crnFilter = request.getParameter("crn");
        String nameFilter = request.getParameter("studentName");
        String courseFilter = request.getParameter("course");
        String fromDate = request.getParameter("fromDate");
        String toDate = request.getParameter("toDate");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                
                StringBuilder query = new StringBuilder("SELECT * FROM book_issues WHERE status NOT IN ('RETURNED', 'DEFAULTER')");
                
                if (crnFilter != null && !crnFilter.trim().isEmpty()) { query.append(" AND crn LIKE ?"); }
                if (nameFilter != null && !nameFilter.trim().isEmpty()) { query.append(" AND student_name LIKE ?"); }
                if (courseFilter != null && !courseFilter.trim().isEmpty()) { query.append(" AND course = ?"); }
                if (fromDate != null && !fromDate.trim().isEmpty()) { query.append(" AND issue_date >= ?"); }
                if (toDate != null && !toDate.trim().isEmpty()) { query.append(" AND issue_date <= ?"); }
                
                query.append(" ORDER BY due_date ASC");

                try (PreparedStatement pstmt = conn.prepareStatement(query.toString())) {
                    int paramIndex = 1;
                    if (crnFilter != null && !crnFilter.trim().isEmpty()) { pstmt.setString(paramIndex++, "%" + crnFilter.trim() + "%"); }
                    if (nameFilter != null && !nameFilter.trim().isEmpty()) { pstmt.setString(paramIndex++, "%" + nameFilter.trim() + "%"); }
                    if (courseFilter != null && !courseFilter.trim().isEmpty()) { pstmt.setString(paramIndex++, courseFilter.trim()); }
                    if (fromDate != null && !fromDate.trim().isEmpty()) { pstmt.setString(paramIndex++, fromDate.trim()); }
                    if (toDate != null && !toDate.trim().isEmpty()) { pstmt.setString(paramIndex++, toDate.trim()); }

                    try (ResultSet rs = pstmt.executeQuery()) {
                        long currentTime = System.currentTimeMillis();
                        while (rs.next()) {
                            int issueId = rs.getInt("issue_id");
                            java.sql.Date dueDate = rs.getDate("due_date");
                            String status = rs.getString("status");
                            
                            if (dueDate != null && currentTime > dueDate.getTime()) {
                                long diffDays = (currentTime - dueDate.getTime()) / (1000 * 60 * 60 * 24);
                                
                                // DEFAULTER THRESHOLD: 15 DAYS
                                if (diffDays >= 15) {
                                    try(PreparedStatement up = conn.prepareStatement("UPDATE book_issues SET status='DEFAULTER', fine_amount=? WHERE issue_id=?")) {
                                        up.setDouble(1, diffDays * 5);
                                        up.setInt(2, issueId);
                                        up.executeUpdate();
                                    }
                                    continue; // Skip rendering this row, they are now a defaulter
                                } else {
                                    status = "OVERDUE";
                                    try(PreparedStatement up = conn.prepareStatement("UPDATE book_issues SET status='OVERDUE', fine_amount=? WHERE issue_id=?")) {
                                        up.setDouble(1, diffDays * 5);
                                        up.setInt(2, issueId);
                                        up.executeUpdate();
                                    }
                                }
                            }

                            Map<String, Object> map = new HashMap<>();
                            map.put("issueId", issueId);
                            map.put("crn", rs.getString("crn"));
                            map.put("studentName", rs.getString("student_name"));
                            map.put("contact", rs.getString("contact"));
                            map.put("course", rs.getString("course"));
                            map.put("accessionNumber", rs.getInt("accession_number"));
                            map.put("bookTitle", rs.getString("book_title"));
                            map.put("author", rs.getString("author"));
                            map.put("edition", rs.getString("edition"));
                            map.put("issueDate", rs.getString("issue_date"));
                            map.put("dueDate", rs.getString("due_date"));
                            map.put("status", status);
                            
                            dataList.add(map);
                        }
                    }
                }
            }
            result.put("success", true);
            result.put("data", dataList);
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", e.getMessage());
        }

        out.print(new Gson().toJson(result));
        out.flush();
    }
}