package BackendCode;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.security.SecureRandom;
import java.util.Properties;
import jakarta.mail.*;
import jakarta.mail.internet.*;
@WebServlet("/SendOtpServlet")
public class SendOtpServlet extends HttpServlet {
    private static final SecureRandom RANDOM = new SecureRandom();
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        res.setContentType("text/plain;charset=UTF-8"); res.setHeader("Cache-Control", "no-store");
        HttpSession s = req.getSession();
        synchronized(s) {
            String email = req.getParameter("email"), role = req.getParameter("role");
            if(email == null || !("ADMIN".equals(role) || "STUDENT".equals(role))) { res.getWriter().write("error"); return; }
            email = email.trim();
            try { new InternetAddress(email,true).validate(); } catch(Exception e) { res.getWriter().write("error"); return; }
            String table = "ADMIN".equals(role) ? "lib_loginsignup" : "student_signup";
            Long next = (Long)s.getAttribute("resetNextSend");
            Long expiry = (Long)s.getAttribute("otpExpiry");
            long now = System.currentTimeMillis();
            if (next != null && now < next && expiry != null && now < expiry
                    && s.getAttribute("otp") instanceof Integer) {
                long seconds = (next - now + 999L) / 1000L;
                boolean same = email.equalsIgnoreCase(String.valueOf(s.getAttribute("resetEmail")))
                        && table.equals(s.getAttribute("resetTable"));
                res.getWriter().write((same ? "wait:" : "cooldown:") + seconds);
                return;
            }
            try(Connection c=DatabaseConnection.getConnection(); PreparedStatement p=c.prepareStatement("SELECT email FROM "+table+" WHERE email=?")) {
                p.setString(1,email); try(ResultSet r=p.executeQuery()) { if(!r.next()) { res.getWriter().write("error"); return; } email=r.getString(1); }
                String sender=System.getenv("LIB_SMTP_EMAIL"), password=System.getenv("LIB_SMTP_PASSWORD");
                if(sender==null || sender.isBlank() || password==null || password.isBlank()) throw new IllegalStateException("SMTP environment variables missing");
                int otp=100000+RANDOM.nextInt(900000);
                Properties props=new Properties();
                props.put("mail.smtp.host","smtp.gmail.com"); props.put("mail.smtp.port","587"); props.put("mail.smtp.auth","true");
                props.put("mail.smtp.starttls.enable","true"); props.put("mail.smtp.starttls.required","true"); props.put("mail.smtp.ssl.checkserveridentity","true");
                props.put("mail.smtp.connectiontimeout","10000"); props.put("mail.smtp.timeout","10000"); props.put("mail.smtp.writetimeout","10000");
                Session mail=Session.getInstance(props,new Authenticator(){ protected PasswordAuthentication getPasswordAuthentication(){return new PasswordAuthentication(sender,password);} });
                MimeMessage msg=new MimeMessage(mail); msg.setFrom(new InternetAddress(sender)); msg.setRecipient(Message.RecipientType.TO,new InternetAddress(email));
                msg.setSubject("Library System - Password Reset OTP","UTF-8"); msg.setText("Your password reset OTP is: "+otp+". Valid for 5 minutes. Do not share it.","UTF-8"); Transport.send(msg);
                s.removeAttribute("otp_verified");
                s.setAttribute("otp",otp); s.setAttribute("resetEmail",email); s.setAttribute("resetTable",table); s.setAttribute("otpExpiry",System.currentTimeMillis()+300000L); s.setAttribute("otpAttempts",0); s.setAttribute("resetNextSend",System.currentTimeMillis()+40000L);
                res.getWriter().write("success");
            } catch(Exception e){ log("Password reset OTP failed",e); res.getWriter().write("error"); }
        }
    }
}
