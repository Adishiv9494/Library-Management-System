package StudentBackendCode;


import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.google.gson.Gson;

@WebServlet("/StudentNotificationsAPI")
public class StudentNotificationsAPI extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String DB_URL = "jdbc:mysql://library-db-service-adihpcl9598-1e40.k.aivencloud.com:18683/defaultdb?useSSL=true&requireSSL=true&autoReconnect=true&serverTimezone=UTC";
    private static final String DB_USER = "avnadmin";
    private static final String DB_PASS = "AVNS_M_y84BDpUY38oAAS0w1";

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Map<String, Object> result = new HashMap<>();

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("crn") == null) {
            result.put("success", false);
            result.put("message", "Session expired.");
            out.print(new Gson().toJson(result));
            return;
        }

        String crn = (String) session.getAttribute("crn");
        String action = request.getParameter("action");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                
                // Ensure table exists
                String createTable = "CREATE TABLE IF NOT EXISTS student_notifications (" +
                                     "id INT AUTO_INCREMENT PRIMARY KEY, " +
                                     "crn VARCHAR(50) NOT NULL, " +
                                     "title VARCHAR(255) NOT NULL, " +
                                     "message TEXT NOT NULL, " +
                                     "is_read TINYINT(1) DEFAULT 0, " +
                                     "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)";
                try (Statement stmt = conn.createStatement()) {
                    stmt.execute(createTable);
                }

                if ("fetch".equals(action)) {
                    String query = "SELECT * FROM student_notifications WHERE crn = ? ORDER BY created_at DESC";
                    List<Map<String, Object>> notifs = new ArrayList<>();
                    int unreadCount = 0;
                    
                    try (PreparedStatement ps = conn.prepareStatement(query)) {
                        ps.setString(1, crn);
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                Map<String, Object> map = new HashMap<>();
                                map.put("id", rs.getInt("id"));
                                map.put("title", rs.getString("title"));
                                map.put("message", rs.getString("message"));
                                map.put("is_read", rs.getBoolean("is_read"));
                                map.put("created_at", rs.getString("created_at"));
                                notifs.add(map);
                                if (!rs.getBoolean("is_read")) unreadCount++;
                            }
                        }
                    }
                    result.put("success", true);
                    result.put("data", notifs);
                    result.put("unreadCount", unreadCount);

                } else if ("markRead".equals(action)) {
                    String id = request.getParameter("id");
                    String query = "UPDATE student_notifications SET is_read = 1 WHERE id = ? AND crn = ?";
                    try (PreparedStatement ps = conn.prepareStatement(query)) {
                        ps.setInt(1, Integer.parseInt(id));
                        ps.setString(2, crn);
                        ps.executeUpdate();
                    }
                    result.put("success", true);

                } else if ("markAllRead".equals(action)) {
                    String query = "UPDATE student_notifications SET is_read = 1 WHERE crn = ?";
                    try (PreparedStatement ps = conn.prepareStatement(query)) {
                        ps.setString(1, crn);
                        ps.executeUpdate();
                    }
                    result.put("success", true);

                } else if ("deleteRead".equals(action)) {
                    String query = "DELETE FROM student_notifications WHERE crn = ? AND is_read = 1";
                    try (PreparedStatement ps = conn.prepareStatement(query)) {
                        ps.setString(1, crn);
                        ps.executeUpdate();
                    }
                    result.put("success", true);
                }
            }
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", e.getMessage());
        }

        out.print(new Gson().toJson(result));
        out.flush();
    }
}