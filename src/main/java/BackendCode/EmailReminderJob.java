package BackendCode;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import java.sql.*;
import java.util.Properties;
import java.util.Timer;
import java.util.TimerTask;
import jakarta.mail.*;
import jakarta.mail.internet.*;

@WebListener
public class EmailReminderJob implements ServletContextListener {
    private Timer timer;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        timer = new Timer(true);
        timer.scheduleAtFixedRate(new ReminderTask(), 0, 86400000); // 24 hours
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        if (timer != null) timer.cancel();
    }

    class ReminderTask extends TimerTask {
        private static final String DB_URL = "jdbc:mysql://library-db-service-adihpcl9598-1e40.k.aivencloud.com:18683/defaultdb?useSSL=true&requireSSL=true&autoReconnect=true&serverTimezone=UTC";
        private static final String DB_USER = "avnadmin";
        private static final String DB_PASS = "AVNS_M_y84BDpUY38oAAS0w1";
        
        private static final String SENDER_EMAIL = "aadityasingh.knp@gmail.com"; 
        private static final String SENDER_APP_PASSWORD = "hsveatgatrwvhqvt"; 

        @Override
        public void run() {
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                    
                    String createTable = "CREATE TABLE IF NOT EXISTS student_notifications (" +
                                         "id INT AUTO_INCREMENT PRIMARY KEY, crn VARCHAR(50) NOT NULL, title VARCHAR(255) NOT NULL, " +
                                         "message TEXT NOT NULL, is_read TINYINT(1) DEFAULT 0, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)";
                    try (Statement stmt = conn.createStatement()) { stmt.execute(createTable); }

                    String sql = "SELECT b.crn, b.book_title, b.due_date, s.email, s.full_name, DATEDIFF(b.due_date, CURDATE()) as days_left " +
                                 "FROM book_issues b JOIN student_signup s ON b.crn = s.crn " +
                                 "WHERE b.status NOT IN ('RETURNED', 'DEFAULTER') AND DATEDIFF(b.due_date, CURDATE()) IN (0, 2)";
                                 
                    try (PreparedStatement pstmt = conn.prepareStatement(sql);
                         ResultSet rs = pstmt.executeQuery()) {
                        
                        Properties props = new Properties();
                        props.put("mail.smtp.host", "smtp.gmail.com");
                        props.put("mail.smtp.port", "587");
                        props.put("mail.smtp.auth", "true");
                        props.put("mail.smtp.starttls.enable", "true");

                        Session session = Session.getInstance(props, new Authenticator() {
                            protected PasswordAuthentication getPasswordAuthentication() {
                                return new PasswordAuthentication(SENDER_EMAIL, SENDER_APP_PASSWORD);
                            }
                        });

                        while (rs.next()) {
                            String crn = rs.getString("crn");
                            String email = rs.getString("email");
                            String name = rs.getString("full_name");
                            String bookTitle = rs.getString("book_title");
                            Date dueDate = rs.getDate("due_date");
                            int daysLeft = rs.getInt("days_left");
                            
                            String subject = "";
                            String body = "";

                            // FORMAT AS HTML FOR PROFESSIONAL UI RENDER
                            if (daysLeft == 2) {
                                subject = "Library Notice: Upcoming Due Date Reminder";
                                body = "<div style='font-family: \"Ubuntu\", Arial, sans-serif; color: #2c3e50;'>" +
                                       "<h3 style='color: #f6c23e; margin-top: 0;'>Upcoming Due Date Reminder</h3>" +
                                       "<p>Dear <b>" + name + "</b>,</p>" +
                                       "<p>This is a friendly reminder that the book you issued is due for return in exactly <b>2 days</b>.</p>" +
                                       "<ul style='background: #f8f9fa; padding: 15px 30px; border-radius: 8px; border: 1px solid #eaeaea;'>" +
                                       "<li style='margin-bottom: 8px;'><b>Book Title:</b> " + bookTitle + "</li>" +
                                       "<li><b>Due Date:</b> " + dueDate + "</li>" +
                                       "</ul>" +
                                       "<p>Please ensure you return or renew it on time to avoid accruing late fines (₹5 per day).</p>" +
                                       "<p style='margin-top: 20px;'>Regards,<br><b>Library Administration</b></p>" +
                                       "</div>";
                            } else if (daysLeft == 0) {
                                subject = "URGENT: Library Book Due Today!";
                                body = "<div style='font-family: \"Ubuntu\", Arial, sans-serif; color: #2c3e50;'>" +
                                       "<h3 style='color: #e74a3b; margin-top: 0;'>Urgent: Book Due Today</h3>" +
                                       "<p>Dear <b>" + name + "</b>,</p>" +
                                       "<p>The book you issued is <b style='color: #e74a3b;'>DUE TODAY</b>.</p>" +
                                       "<ul style='background: #f8f9fa; padding: 15px 30px; border-radius: 8px; border: 1px solid #eaeaea;'>" +
                                       "<li style='margin-bottom: 8px;'><b>Book Title:</b> " + bookTitle + "</li>" +
                                       "<li><b>Due Date:</b> " + dueDate + "</li>" +
                                       "</ul>" +
                                       "<p style='color: #e74a3b; background: rgba(231, 74, 59, 0.1); padding: 10px; border-left: 4px solid #e74a3b;'><b>Please return or renew it by today</b> to prevent penalty fines from starting tomorrow.</p>" +
                                       "<p style='margin-top: 20px;'>Regards,<br><b>Library Administration</b></p>" +
                                       "</div>";
                            }
                            
                            // Send Email
                            if(email != null && email.contains("@")) {
                                try {
                                    Message message = new MimeMessage(session);
                                    message.setFrom(new InternetAddress(SENDER_EMAIL, "Library Administration"));
                                    message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(email));
                                    message.setSubject(subject);
                                    // SET CONTENT TO HTML TO RENDER BEAUTIFULLY IN INBOX
                                    message.setContent(body, "text/html; charset=utf-8");
                                    Transport.send(message);
                                } catch (Exception e) {}
                            }

                            // Insert into Dashboard Notifications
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
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}