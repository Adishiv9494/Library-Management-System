package BackendCode;
import java.io.IOException;
import java.security.SecureRandom;
import java.util.Properties;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.mail.*;
import jakarta.mail.internet.*;
@WebServlet("/RegistrationOtpServlet")
public class RegistrationOtpServlet extends HttpServlet {
 private static final SecureRandom RNG=new SecureRandom();
 private static final class State { String email,role; int otp, attempts; long expiry,next,verifiedUntil; }
 public static boolean consume(HttpServletRequest req,String email,String role){
  HttpSession s=req.getSession(false); if(s==null||email==null)return false;
  synchronized(s){ State v=(State)s.getAttribute("registrationOtp");
   if(v==null||!v.email.equals(email.trim())||!v.role.equals(role)||v.verifiedUntil<=System.currentTimeMillis())return false;
   s.removeAttribute("registrationOtp"); return true;
  }
 }
 @Override protected void doPost(HttpServletRequest req,HttpServletResponse res)throws IOException{
  res.setContentType("text/plain;charset=UTF-8"); res.setHeader("Cache-Control","no-store");
  String email=req.getParameter("email"),role=req.getParameter("role"),action=req.getParameter("action");
  if(email==null||!("ADMIN".equals(role)||"STUDENT".equals(role))){res.getWriter().write("error");return;}
  email=email.trim(); if(!email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+")){res.getWriter().write("error");return;}
  HttpSession s=req.getSession(); synchronized(s){
   State v=(State)s.getAttribute("registrationOtp"); long now=System.currentTimeMillis();
   if("verify".equals(action)){
    if(v==null||!email.equals(v.email)||!role.equals(v.role)||now>=v.expiry||v.attempts>=5){res.getWriter().write("expired");return;}
    v.attempts++; if(!String.valueOf(v.otp).equals(req.getParameter("otp"))){res.getWriter().write("invalid");return;}
    v.expiry=0; v.verifiedUntil=now+600000L; res.getWriter().write("success");return;
   }
   if(!"send".equals(action)){res.getWriter().write("error");return;}
   if(v!=null&&now<v.next){res.getWriter().write("wait:"+((v.next-now+999)/1000));return;}
   try{
    String sender=System.getenv("LIB_SMTP_EMAIL"),password=System.getenv("LIB_SMTP_PASSWORD");
    if(sender==null||sender.isBlank()||password==null||password.isBlank())throw new IllegalStateException("SMTP credentials missing");
    int otp=100000+RNG.nextInt(900000); Properties p=new Properties();
    p.put("mail.smtp.host","smtp.gmail.com");p.put("mail.smtp.port","587");p.put("mail.smtp.auth","true");p.put("mail.smtp.starttls.enable","true");p.put("mail.smtp.starttls.required","true");p.put("mail.smtp.ssl.checkserveridentity","true");p.put("mail.smtp.connectiontimeout","10000");p.put("mail.smtp.timeout","10000");p.put("mail.smtp.writetimeout","10000");
    Session mail=Session.getInstance(p,new Authenticator(){protected PasswordAuthentication getPasswordAuthentication(){return new PasswordAuthentication(sender,password);}});
    MimeMessage msg=new MimeMessage(mail);msg.setFrom(new InternetAddress(sender));msg.setRecipient(Message.RecipientType.TO,new InternetAddress(email,true));msg.setSubject("Library System - Registration OTP","UTF-8");msg.setText("Your registration verification code is: "+otp+". Valid for 5 minutes. Do not share it.","UTF-8");Transport.send(msg);
    State n=new State();n.email=email;n.role=role;n.otp=otp;n.expiry=System.currentTimeMillis()+300000L;n.next=System.currentTimeMillis()+40000L;s.setAttribute("registrationOtp",n);res.getWriter().write("success");
   }catch(Exception e){log("Registration OTP delivery failed",e);res.getWriter().write("error");}
  }
 }
}
