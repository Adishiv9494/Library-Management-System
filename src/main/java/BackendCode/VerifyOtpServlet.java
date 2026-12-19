package BackendCode;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
@WebServlet("/VerifyOtpServlet")
public class VerifyOtpServlet extends HttpServlet {
 protected void doPost(HttpServletRequest req,HttpServletResponse res)throws IOException {
  res.setContentType("text/plain;charset=UTF-8"); res.setHeader("Cache-Control","no-store"); HttpSession s=req.getSession(false);
  if(s==null){res.getWriter().write("expired");return;}
  synchronized(s){ Integer otp=(Integer)s.getAttribute("otp"); Long expiry=(Long)s.getAttribute("otpExpiry"); Integer attempts=(Integer)s.getAttribute("otpAttempts");
   if(otp==null || expiry==null || System.currentTimeMillis()>=expiry){res.getWriter().write("expired");return;}
   if(attempts==null) attempts=0;
   if(attempts>=5){res.getWriter().write("locked");return;}
   if(!otp.toString().equals(req.getParameter("otp"))){s.setAttribute("otpAttempts",++attempts);res.getWriter().write(attempts>=5?"locked":"error");return;}
   s.removeAttribute("otp"); s.setAttribute("otp_verified",true); res.getWriter().write("success");
  }
 }
}
