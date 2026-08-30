package BackendCode;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.Properties;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.mail.*;
import jakarta.mail.internet.*;

@WebServlet("/SendMassReminderServlet")
public class SendMassReminderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String DB_URL = "jdbc:mysql://library-db-service-adihpcl9598-1e40.k.aivencloud.com:18683/defaultdb?useSSL=true&requireSSL=true&autoReconnect=true&serverTimezone=UTC";
    private static final String DB_USER = "avnadmin";
    private static final String DB_PASS = "AVNS_M_y84BDpUY38oAAS0w1";

    private static final String SENDER_EMAIL = "aadityasingh.knp@gmail.com"; 
    private static final String SENDER_APP_PASSWORD = "hsveatgatrwvhqvt"; 

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        String listType = request.getParameter("listType");
        if (listType == null || (!listType.equals("issued") && !listType.equals("defaulter"))) {
            out.print("{\"status\":\"error\", \"message\":\"Invalid request type.\"}");
            return;
        }

        int successCount = 0;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                
                // Ensure notification table exists
                String createTable = "CREATE TABLE IF NOT EXISTS student_notifications (" +
                                     "id INT AUTO_INCREMENT PRIMARY KEY, crn VARCHAR(50) NOT NULL, title VARCHAR(255) NOT NULL, " +
                                     "message TEXT NOT NULL, is_read TINYINT(1) DEFAULT 0, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)";
                try (Statement stmt = conn.createStatement()) { stmt.execute(createTable); }

                String sql;
                if (listType.equals("issued")) {
                    sql = "SELECT b.crn, b.student_name, b.book_title, b.due_date, s.email, DATEDIFF(CURDATE(), b.due_date) as days_late " +
                          "FROM book_issues b JOIN student_signup s ON b.crn = s.crn WHERE b.status NOT IN ('RETURNED', 'DEFAULTER')";
                } else {
                    sql = "SELECT b.crn, b.student_name, b.book_title, b.due_date, s.email, DATEDIFF(CURDATE(), b.due_date) as days_late " +
                          "FROM book_issues b JOIN student_signup s ON b.crn = s.crn WHERE b.status = 'DEFAULTER'";
                }

                try (PreparedStatement pstmt = conn.prepareStatement(sql);
                     ResultSet rs = pstmt.executeQuery()) {

                    Properties props = new Properties();
                    props.put("mail.smtp.host", "smtp.gmail.com");
                    props.put("mail.smtp.port", "587");
                    props.put("mail.smtp.auth", "true");
                    props.put("mail.smtp.starttls.enable", "true");

                    Session mailSession = Session.getInstance(props, new Authenticator() {
                        protected PasswordAuthentication getPasswordAuthentication() {
                            return new PasswordAuthentication(SENDER_EMAIL, SENDER_APP_PASSWORD);
                        }
                    });

                    while (rs.next()) {
                        String crn = rs.getString("crn");
                        String email = rs.getString("email");
                        String name = rs.getString("student_name");
                        String book = rs.getString("book_title");
                        String due = rs.getDate("due_date").toString();
                        int daysLate = rs.getInt("days_late");

                        String subject = "";
                        String body = "";

                        // FORMAT AS HTML FOR PROFESSIONAL UI RENDER IN BOTH EMAIL & SWEETALERT
                        if (listType.equals("defaulter")) {
                            long fine = Math.max(0, daysLate * 5);
                            subject = "URGENT: Defaulter Notice & Pending Fine - Library";
                            body = "<div style='font-family: \"Ubuntu\", Arial, sans-serif; color: #2c3e50;'>" +
                                   "<h3 style='color: #e74a3b; margin-top: 0;'>Library Defaulter Notice</h3>" +
                                   "<p>Dear <b>" + name + "</b>,</p>" +
                                   "<p>Our records indicate that you have severely exceeded the return date for the following library book:</p>" +
                                   "<table style='border-collapse: collapse; width: 100%; max-width: 550px; margin: 15px 0;'>" +
                                   "<tr><td style='padding: 10px; border: 1px solid #ddd; background: #f8f9fa;'><b>Book Title:</b></td><td style='padding: 10px; border: 1px solid #ddd;'>" + book + "</td></tr>" +
                                   "<tr><td style='padding: 10px; border: 1px solid #ddd; background: #f8f9fa;'><b>Due Date:</b></td><td style='padding: 10px; border: 1px solid #ddd;'>" + due + "</td></tr>" +
                                   "<tr><td style='padding: 10px; border: 1px solid #ddd; background: #f8f9fa;'><b>Days Overdue:</b></td><td style='padding: 10px; border: 1px solid #ddd; color: #e74a3b;'><b>" + daysLate + " days</b></td></tr>" +
                                   "<tr><td style='padding: 10px; border: 1px solid #ddd; background: #f8f9fa;'><b>Pending Fine:</b></td><td style='padding: 10px; border: 1px solid #ddd; color: #e74a3b; font-size: 1.1rem;'><b>₹" + fine + "</b></td></tr>" +
                                   "</table>" +
                                   "<p style='color: #e74a3b; background: rgba(231, 74, 59, 0.1); padding: 10px; border-left: 4px solid #e74a3b;'><b>ACTION REQUIRED:</b> Your account is currently flagged as a <strong>DEFAULTER</strong>. Please return the book and clear your pending fines immediately to restore your library privileges.</p>" +
                                   "<p style='margin-top: 20px;'>Regards,<br><b>Library Administration</b></p>" +
                                   "</div>";
                        } else {
                            subject = "Notice: Library Book Status Update";
                            String fineNotice = daysLate > 0 ? "<p style='color: #e74a3b; background: rgba(231, 74, 59, 0.1); padding: 10px; border-left: 4px solid #e74a3b;'><b>Note:</b> Your book is <b>" + daysLate + " days</b> overdue. A fine of <b>₹" + (daysLate * 5) + "</b> has been applied.</p>" : "";
                            
                            body = "<div style='font-family: \"Ubuntu\", Arial, sans-serif; color: #2c3e50;'>" +
                                   "<h3 style='color: #4e73df; margin-top: 0;'>Library Book Status Update</h3>" +
                                   "<p>Dear <b>" + name + "</b>,</p>" +
                                   "<p>This is a formal status update regarding your currently issued library book.</p>" +
                                   "<ul style='background: #f8f9fa; padding: 15px 30px; border-radius: 8px; border: 1px solid #eaeaea;'>" +
                                   "<li style='margin-bottom: 8px;'><b>Book Title:</b> " + book + "</li>" +
                                   "<li><b>Due Date:</b> " + due + "</li>" +
                                   "</ul>" +
                                   fineNotice +
                                   "<p>Please ensure the book is returned or renewed on time to avoid further penalties.</p>" +
                                   "<p style='margin-top: 20px;'>Regards,<br><b>Library Administration</b></p>" +
                                   "</div>";
                        }

                        // Send Email as HTML
                        if (email != null && email.contains("@")) {
                            sendEmail(mailSession, email, subject, body);
                            successCount++;
                        }
                        
                        // Insert directly into student dashboard notification table
                        String insertNotif = "INSERT INTO student_notifications (crn, title, message) VALUES (?, ?, ?)";
                        try (PreparedStatement insertPs = conn.prepareStatement(insertNotif)) {
                            insertPs.setString(1, crn);
                            insertPs.setString(2, subject);
                            insertPs.setString(3, body);
                            insertPs.executeUpdate();
                        }
                    }
                }
            }
            out.print("{\"status\":\"success\", \"message\":\"Sent emails & notifications to " + successCount + " students.\"}");
        } catch (Exception e) {
            out.print("{\"status\":\"error\", \"message\":\"" + e.getMessage() + "\"}");
        }
    }

    private boolean sendEmail(Session session, String to, String subject, String body) {
        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(SENDER_EMAIL, "Library Administration"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));
            message.setSubject(subject);
            // SET CONTENT TO HTML TO RENDER BEAUTIFULLY IN INBOX
            message.setContent(body, "text/html; charset=utf-8");
            Transport.send(message);
            return true;
        } catch (Exception e) {
            return false;
        }
    }
}