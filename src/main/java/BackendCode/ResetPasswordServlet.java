package BackendCode;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.security.*;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
@WebServlet("/ResetPasswordServlet")
public class ResetPasswordServlet extends HttpServlet {
 protected void doPost(HttpServletRequest req,HttpServletResponse res)throws IOException {
  res.setContentType("text/plain;charset=UTF-8"); res.setHeader("Cache-Control","no-store"); HttpSession s=req.getSession(false);
  if(s==null){res.getWriter().write("expired");return;}
  synchronized(s){ Long expiry=(Long)s.getAttribute("otpExpiry"); String table=(String)s.getAttribute("resetTable"), email=(String)s.getAttribute("resetEmail"), password=req.getParameter("newPassword");
   if(!Boolean.TRUE.equals(s.getAttribute("otp_verified")) || expiry==null || System.currentTimeMillis()>=expiry || email==null || !("lib_loginsignup".equals(table)||"student_signup".equals(table))){res.getWriter().write("expired");return;}
   if(password==null || password.length()<8 || password.length()>128 || !password.equals(req.getParameter("confirmPassword"))){res.getWriter().write("invalid");return;}
   try(Connection c=DatabaseConnection.getConnection(); PreparedStatement p=c.prepareStatement("UPDATE "+table+" SET password_hash=? WHERE email=?")){
    MessageDigest md=MessageDigest.getInstance("SHA-256"); String hash;
    if("lib_loginsignup".equals(table)){byte[] salt=new byte[16];new SecureRandom().nextBytes(salt);md.update(salt);byte[] digest=md.digest(password.getBytes(StandardCharsets.UTF_8));byte[] combined=new byte[48];System.arraycopy(salt,0,combined,0,16);System.arraycopy(digest,0,combined,16,32);hash=Base64.getEncoder().encodeToString(combined);}else{StringBuilder hex=new StringBuilder();for(byte b:md.digest(password.getBytes(StandardCharsets.UTF_8)))hex.append(String.format("%02x",b));hash=hex.toString();}
    p.setString(1,hash);p.setString(2,email);if(p.executeUpdate()!=1){res.getWriter().write("error");return;}
    for(String key:new String[]{"otp","otp_verified","otpExpiry","otpAttempts","resetEmail","resetTable"})s.removeAttribute(key);res.getWriter().write("success");
   }catch(Exception e){log("Password reset failed",e);res.getWriter().write("error");}
  }
 }
}
