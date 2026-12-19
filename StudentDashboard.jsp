<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="BackendCode.DatabaseConnection" %>
<%@ page import="java.sql.*" %>
<%
response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
response.setHeader("Pragma", "no-cache");
response.setDateHeader("Expires", 0);

String fullName = (String) session.getAttribute("full_name");
String email = (String) session.getAttribute("email");
String rollNo = (String) session.getAttribute("crn"); 
String profileImage = (String) session.getAttribute("profile_image");

if (rollNo == null || rollNo.trim().isEmpty() || email == null) {
    response.sendRedirect("StudentSignup.jsp");
    return;
}

String initials = "S";
if (fullName != null && !fullName.trim().isEmpty()) {
    String[] parts = fullName.trim().split("\\s+");
    initials = parts.length > 1 ? parts[0].substring(0, 1).toUpperCase() + parts[parts.length - 1].substring(0, 1).toUpperCase() : parts[0].substring(0, 1).toUpperCase();
}

String myIssuedCount = "Unavailable";
String availableCount = "Unavailable";
String ebooksCount = "Unavailable";
String downloadEBooksCount = "Unavailable";

try (Connection conn = DatabaseConnection.getConnection()) {
    try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM book_issues WHERE crn = ? AND COALESCE(status, '') <> 'RETURNED'")) {
        ps.setString(1, rollNo);
        try (ResultSet rs = ps.executeQuery()) { if (rs.next()) myIssuedCount = rs.getString(1); }
    } catch (SQLException e) { application.log("Issued book count failed", e); }
    try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM booksdata b WHERE NOT EXISTS (SELECT 1 FROM book_issues i WHERE i.accession_number = b.accession_number AND COALESCE(i.status, '') <> 'RETURNED')" ); ResultSet rs = ps.executeQuery()) {
        if (rs.next()) availableCount = rs.getString(1);
    } catch (SQLException e) { application.log("Available book count failed", e); }
    try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM ebooks"); ResultSet rs = ps.executeQuery()) {
        if (rs.next()) ebooksCount = rs.getString(1);
    } catch (SQLException e) { application.log("E-book count failed", e); }
    try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM downloaded_ebooks WHERE crn = ?")) {
        ps.setString(1, rollNo);
        try (ResultSet rs = ps.executeQuery()) { if (rs.next()) downloadEBooksCount = rs.getString(1); }
    } catch (SQLException e) { application.log("Downloaded e-book count failed", e); }
} catch (Exception e) { application.log("Student dashboard database connection failed", e); }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css"/>
    <link rel="icon" type="image/x-icon" href="logo2.jpg">
    <title>Student Dashboard</title>
    <style>
        @import url("https://fonts.googleapis.com/css2?family=Ubuntu:wght@300;400;500;700&display=swap");
        * { font-family: "Ubuntu", sans-serif; margin: 0; padding: 0; box-sizing: border-box; }
        :root { --blue: #2a2185; --white: #fff; --gray: #f5f5f5; --black1: #222; --black2: #999; --dark-bg: #1e1e1e; --dark-bg-card: #333; }
        
        /* Interactive Mesh Background */
        body { 
            min-height: 100vh; overflow-x: hidden; transition: background 0.3s ease; 
            background-color: #f4f6f9;
            background-image: radial-gradient(rgba(0,0,0,0.03) 1.5px, transparent 1.5px), radial-gradient(rgba(0,0,0,0.03) 1.5px, transparent 1.5px);
            background-size: 30px 30px; background-position: 0 0, 15px 15px;
        }
        body.dark-mode { 
            background-color: #0a0514; color: white;
            background-image: radial-gradient(rgba(255,255,255,0.02) 1.5px, transparent 1.5px), radial-gradient(rgba(255,255,255,0.02) 1.5px, transparent 1.5px);
        }

        /* ===== 3D Background Styles ===== */
        .bg-3d { position: fixed; top: 0; left: 0; width: 100%; height: 100%; z-index: -1; pointer-events: none; overflow: hidden; perspective: 1200px; }
        .bg-grid { position: absolute; bottom: -30%; left: -50%; width: 200%; height: 100%; background-image: linear-gradient(rgba(78, 115, 223, 0.15) 2px, transparent 2px), linear-gradient(90deg, rgba(78, 115, 223, 0.15) 2px, transparent 2px); background-size: 60px 60px; transform-origin: top center; transform: rotateX(70deg) translateY(0); animation: gridMove 20s linear infinite; -webkit-mask-image: linear-gradient(to top, rgba(0,0,0,1) 0%, rgba(0,0,0,0) 80%); mask-image: linear-gradient(to top, rgba(0,0,0,1) 0%, rgba(0,0,0,0) 80%); transition: background-image 0.5s ease; }
        body.dark-mode .bg-grid { background-image: linear-gradient(rgba(136, 68, 238, 0.25) 2px, transparent 2px), linear-gradient(90deg, rgba(136, 68, 238, 0.25) 2px, transparent 2px); }
        @keyframes gridMove { 0% { transform: rotateX(70deg) translateY(0); } 100% { transform: rotateX(70deg) translateY(60px); } }
        .layer { position: absolute; top: 0; left: 0; width: 100%; height: 100%; transform-style: preserve-3d; transition: transform 0.1s ease-out; }
        .float-book { position: absolute; font-size: 4rem; animation: floatBook 20s ease-in-out infinite; color: rgba(78, 115, 223, 0.18); filter: drop-shadow(0 10px 15px rgba(0,0,0,0.1)); }
        body.dark-mode .float-book { color: rgba(255, 255, 255, 0.1); filter: drop-shadow(0 10px 20px rgba(136, 68, 238, 0.2)); }
        .float-book:nth-child(1) { top: 10%; left: 5%; animation-delay: 0s; font-size: 5rem; transform: translateZ(50px); }
        .float-book:nth-child(2) { top: 20%; right: 8%; animation-delay: 3s; font-size: 3.5rem; transform: translateZ(100px); }
        .float-book:nth-child(3) { bottom: 25%; left: 10%; animation-delay: 6s; font-size: 4.5rem; transform: translateZ(20px); }
        .float-book:nth-child(4) { bottom: 15%; right: 5%; animation-delay: 9s; font-size: 3rem; transform: translateZ(80px); }
        .float-book:nth-child(5) { top: 50%; left: 3%; animation-delay: 12s; font-size: 3.8rem; transform: translateZ(120px); }
        .float-book:nth-child(6) { top: 40%; right: 3%; animation-delay: 15s; font-size: 4.2rem; transform: translateZ(40px); }
        .float-page { position: absolute; width: 40px; height: 50px; border-radius: 2px; transform: rotate(10deg) skewX(-5deg); animation: floatPage 25s ease-in-out infinite; background: rgba(78, 115, 223, 0.08); border: 1px solid rgba(78, 115, 223, 0.15); }
        body.dark-mode .float-page { background: rgba(255, 255, 255, 0.04); border: 1px solid rgba(255, 255, 255, 0.05); }
        .float-page:nth-child(7) { top: 12%; left: 22%; animation-delay: 1s; width: 35px; height: 45px; transform: translateZ(60px); }
        .float-page:nth-child(8) { top: 28%; right: 20%; animation-delay: 5s; width: 45px; height: 55px; transform: translateZ(110px); }
        .float-page:nth-child(9) { bottom: 18%; left: 28%; animation-delay: 8s; width: 30px; height: 40px; transform: translateZ(30px); }
        .float-page:nth-child(10) { bottom: 38%; right: 15%; animation-delay: 12s; width: 50px; height: 60px; transform: translateZ(90px); }
        .float-dot { position: absolute; border-radius: 50%; animation: floatDot 18s ease-in-out infinite; background: rgba(78, 115, 223, 0.08); }
        body.dark-mode .float-dot { background: rgba(255, 255, 255, 0.04); }
        .float-dot:nth-child(11) { top: 15%; left: 48%; width: 80px; height: 80px; animation-delay: 2s; transform: translateZ(40px); }
        .float-dot:nth-child(12) { bottom: 28%; right: 42%; width: 120px; height: 120px; animation-delay: 7s; transform: translateZ(70px); }
        .float-dot:nth-child(13) { top: 58%; left: 18%; width: 60px; height: 60px; animation-delay: 10s; transform: translateZ(130px); }
        .gradient-orb { position: absolute; border-radius: 50%; filter: blur(80px); opacity: 1; animation: orbFloat 30s ease-in-out infinite; }
        .gradient-orb:nth-child(14) { background: radial-gradient(circle, rgba(78, 115, 223, 0.20), transparent); top: -20%; left: -20%; width: 60%; height: 60%; animation-delay: 0s; transform: translateZ(-100px); }
        body.dark-mode .gradient-orb:nth-child(14) { background: radial-gradient(circle, rgba(136, 68, 238, 0.25), transparent); }
        .gradient-orb:nth-child(15) { background: radial-gradient(circle, rgba(255, 102, 0, 0.15), transparent); bottom: -20%; right: -20%; width: 60%; height: 60%; animation-delay: 15s; transform: translateZ(-100px); }
        body.dark-mode .gradient-orb:nth-child(15) { background: radial-gradient(circle, rgba(255, 51, 102, 0.20), transparent); }
        @keyframes floatBook { 0%, 100% { transform: translateY(0) rotate(0deg); } 25% { transform: translateY(-30px) rotate(5deg); } 50% { transform: translateY(20px) rotate(-5deg); } 75% { transform: translateY(-15px) rotate(3deg); } }
        @keyframes floatPage { 0%, 100% { transform: translateY(0) rotate(10deg) skewX(-5deg); } 33% { transform: translateY(-40px) rotate(15deg) skewX(-8deg); } 66% { transform: translateY(30px) rotate(5deg) skewX(-2deg); } }
        @keyframes floatDot { 0%, 100% { transform: translate(0, 0); } 25% { transform: translate(30px, -20px) scale(1.1); } 50% { transform: translate(-20px, 30px) scale(0.9); } 75% { transform: translate(15px, -10px) scale(1.05); } }
        @keyframes orbFloat { 0%, 100% { transform: translate(0, 0) scale(1); } 33% { transform: translate(5%, -5%) scale(1.1); } 66% { transform: translate(-5%, 5%) scale(0.9); } }

        .container { position: relative; width: 100%; z-index: 1; }
        
        .navigation { position: fixed; top: 0; left: 0; width: 300px; height: 100%; background: var(--blue); border-left: 10px solid var(--blue); transition: 0.5s; overflow: hidden; display: flex; flex-direction: column; justify-content: space-between; z-index: 1000; }
        .navigation.active { width: 80px; }
        .navigation ul { width: 100%; flex-grow: 1; overflow-y: auto; overflow-x: hidden; padding-bottom: 10px; }
        .navigation ul::-webkit-scrollbar { width: 5px; }
        .navigation ul::-webkit-scrollbar-track { background: var(--blue); }
        .navigation ul::-webkit-scrollbar-thumb { background: rgba(255, 255, 255, 0.2); border-radius: 10px; }
        .navigation ul li { position: relative; width: 100%; list-style: none; border-top-left-radius: 30px; border-bottom-left-radius: 30px; }
        .navigation ul li:hover, .navigation ul li.hovered { background-color: var(--white); }
        .navigation ul li:nth-child(1) { margin-bottom: 40px; pointer-events: none; }
        .navigation ul li a { position: relative; display: block; width: 100%; display: flex; text-decoration: none; color: var(--white); }
        .navigation ul li:hover a, .navigation ul li.hovered a { color: var(--blue); }
        .navigation ul li a .icon { position: relative; display: block; min-width: 60px; height: 60px; line-height: 75px; text-align: center; }
        .navigation ul li a .icon ion-icon { font-size: 1.75rem; }
        .navigation ul li a .title { position: relative; display: block; padding: 0 10px; height: 60px; line-height: 60px; text-align: start; white-space: nowrap; }
        .navigation ul li:hover a::before, .navigation ul li.hovered a::before { content: ""; position: absolute; right: 0; top: -50px; width: 50px; height: 50px; background-color: transparent; border-radius: 50%; box-shadow: 35px 35px 0 10px var(--gray); pointer-events: none; }
        .navigation ul li:hover a::after, .navigation ul li.hovered a::after { content: ""; position: absolute; right: 0; bottom: -50px; width: 50px; height: 50px; background-color: transparent; border-radius: 50%; box-shadow: 35px -35px 0 10px var(--gray); pointer-events: none; }
        
        .sidebar-profile { padding: 20px 10px; background: rgba(0, 0, 0, 0.15); border-top-left-radius: 20px; display: flex; flex-direction: column; align-items: center; color: var(--white); text-align: center; transition: 0.5s; margin-top: auto; flex-shrink: 0; }
        .navigation.active .sidebar-profile { padding: 20px 0; background: transparent; }
        .sidebar-profile .user-img { width: 70px; height: 70px; border-radius: 50%; background: var(--white); color: var(--blue); display: flex; align-items: center; justify-content: center; font-size: 26px; font-weight: bold; margin-bottom: 12px; overflow: hidden; border: 3px solid rgba(255, 255, 255, 0.4); }
        .sidebar-profile .user-img img { width: 100%; height: 100%; object-fit: cover; }
        .navigation.active .sidebar-profile .user-img { width: 45px; height: 45px; font-size: 18px; }
        .profile-info { margin-bottom: 15px; width: 100%; }
        .navigation.active .profile-info { display: none; }
        .profile-info h4 { font-size: 1.1rem; margin-bottom: 4px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; padding: 0 10px; }
        .profile-info p { font-size: 0.85rem; color: #d1d8e0; white-space: nowrap; }
        .logout-btn { width: 85%; padding: 10px; background: #ff4757; color: white; text-decoration: none; border-radius: 8px; font-weight: 500; display: flex; align-items: center; justify-content: center; gap: 8px; transition: 0.3s; }
        .logout-btn:hover { background: #ff6b81; transform: translateY(-2px); }
        .navigation.active .logout-btn { width: 45px; height: 45px; padding: 0; border-radius: 50%; }
        .navigation.active .logout-btn span { display: none; }
        .navigation.active .logout-btn ion-icon { font-size: 1.2rem; margin: 0; }
        
        .main { position: absolute; width: calc(100% - 300px); left: 300px; min-height: 100vh; background: transparent; transition: 0.5s; }
        .main.active { width: calc(100% - 80px); left: 80px; }
        .topbar { width: 100%; height: 70px; display: flex; justify-content: space-between; align-items: center; padding: 0 20px; }
        .toggle { position: relative; width: 60px; height: 60px; display: flex; justify-content: center; align-items: center; font-size: 2.5rem; cursor: pointer; color: var(--black1); }
        
        .topbar-actions { display: flex; align-items: center; gap: 20px; }
        
        #mode-toggle { background: linear-gradient(115deg, #0a0a0a, #4e54c8); border: 2px solid rgba(255, 165, 0, 0.6); color: #ff6600; border-radius: 50%; font-size: 20px; cursor: pointer; transition: all 0.3s ease; box-shadow: 0px 5px 15px rgba(255, 165, 0, 0.5); display: flex; align-items: center; justify-content: center; width: 45px; height: 45px; }
        #mode-toggle:hover { transform: scale(1.1); }
        
        /* NOTIFICATION SYSTEM CSS */
        .notif-wrapper { position: relative; }
        .notif-btn { background: none; border: none; font-size: 1.5rem; color: var(--black1); cursor: pointer; transition: 0.3s; display: flex; align-items: center; justify-content: center; width: 45px; height: 45px; }
        .notif-btn:hover { color: var(--blue); transform: scale(1.1); }
        .notif-badge { position: absolute; top: 0px; right: 0px; font-size: 0.65rem; padding: 4px 6px; background-color: #e74a3b; color: white; border-radius: 50%; display: none; border: 2px solid var(--white); font-family: sans-serif; font-weight: bold;}
        
        .notif-dropdown { position: absolute; top: 140%; right: -10px; width: 340px; background: rgba(255,255,255,0.95); backdrop-filter: blur(15px); border-radius: 12px; box-shadow: 0 10px 40px rgba(0,0,0,0.2); z-index: 1050; display: none; animation: fadeIn 0.2s ease; border: 1px solid rgba(0,0,0,0.05); overflow: hidden; }
        .notif-header { padding: 18px 20px; background: linear-gradient(135deg, var(--blue), #4e54c8); color: white; display: flex; justify-content: space-between; align-items: center; font-weight: bold; font-family: 'Ubuntu', sans-serif; font-size: 1.1rem; letter-spacing: 0.5px;}
        .notif-body { max-height: 320px; overflow-y: auto; }
        .notif-body::-webkit-scrollbar { width: 6px; }
        .notif-body::-webkit-scrollbar-track { background: transparent; }
        .notif-body::-webkit-scrollbar-thumb { background: rgba(0,0,0,0.1); border-radius: 10px; }
        .notif-item { padding: 16px 20px; border-bottom: 1px solid rgba(0,0,0,0.05); cursor: pointer; transition: all 0.2s; display: flex; flex-direction: column; font-family: 'Ubuntu', sans-serif;}
        .notif-item:hover { background-color: rgba(42, 33, 133, 0.04); padding-left: 25px; }
        .notif-item.unread { background-color: rgba(231, 74, 59, 0.04); border-left: 5px solid #e74a3b; }
        .notif-title { font-weight: bold; font-size: 0.95rem; color: var(--black1); margin-bottom: 6px; display: flex; align-items: center; gap: 8px;}
        .notif-time { font-size: 0.8rem; color: var(--black2); display: flex; align-items: center; gap: 5px;}
        .notif-footer { padding: 12px 20px; background: var(--gray); display: flex; justify-content: space-between; border-top: 1px solid rgba(0,0,0,0.05); }
        .notif-footer button { padding: 6px 12px; border: none; border-radius: 6px; cursor: pointer; font-weight: bold; font-size: 0.85rem; transition: 0.2s; display: flex; align-items: center; gap: 5px;}
        .btn-read-all { background: rgba(42, 33, 133, 0.1); color: var(--blue); }
        .btn-read-all:hover { background: var(--blue); color: white;}
        .btn-clear { background: rgba(231, 74, 59, 0.1); color: #e74a3b; }
        .btn-clear:hover { background: #e74a3b; color: white;}

        /* Cards Glassmorphism over 3D */
        .cardBox { position: relative; width: 100%; padding: 20px; display: grid; grid-template-columns: repeat(4, 1fr); grid-gap: 30px; }
        .cardBox .card { position: relative; background: rgba(255, 255, 255, 0.85); backdrop-filter: blur(10px); padding: 30px; border-radius: 20px; display: flex; justify-content: space-between; cursor: pointer; box-shadow: 0 7px 25px rgba(0, 0, 0, 0.08); transition: background 0.3s, transform 0.3s; border: 1px solid rgba(255,255,255,0.5); }
        .cardBox .card .numbers { position: relative; font-weight: 500; font-size: 2.5rem; color: var(--blue); }
        .cardBox .card .cardName { color: var(--black2); font-size: 1.1rem; margin-top: 5px; font-weight: 600; }
        .cardBox .card .iconBx { font-size: 3.5rem; color: var(--black2); transition: color 0.3s; }
        .cardBox .card:hover { background: var(--blue); transform: translateY(-5px); border-color: var(--blue); }
        .cardBox .card:hover .numbers, .cardBox .card:hover .cardName, .cardBox .card:hover .iconBx { color: var(--white); }
        
        .gallery-container { width: 100%; max-width: 1000px; margin: 30px auto; padding: 20px; position: relative; overflow: hidden; border-radius: 15px; box-shadow: 0 10px 30px rgba(0,0,0,0.1); background: rgba(255, 255, 255, 0.85); backdrop-filter: blur(10px); }
        .gallery-title { text-align: center; margin-bottom: 20px; font-size: 2rem; color: var(--blue); position: relative; font-weight: 700; }
        .gallery-title::after { content: ''; position: absolute; bottom: -10px; left: 50%; transform: translateX(-50%); width: 100px; height: 3px; background: var(--blue); }
        .single-slide { width: 100%; height: 400px; position: relative; overflow: hidden; border-radius: 10px; }
        .single-slide img { width: 100%; height: 100%; object-fit: cover; position: absolute; top: 0; left: 0; opacity: 0; transition: opacity 1s ease-in-out; border-radius: 10px; }
        .single-slide img.active { opacity: 1; }
        .slider-controls { position: absolute; bottom: 20px; left: 50%; transform: translateX(-50%); display: flex; gap: 10px; z-index: 10; }
        .slider-controls .dot { width: 12px; height: 12px; border-radius: 50%; background: rgba(255,255,255,0.5); cursor: pointer; transition: all 0.3s; }
        .slider-controls .dot.active { background: var(--blue); transform: scale(1.2); }
        
        /* Modal Reader (SweetAlert) */
        .swal-modern-popup { border-radius: 15px !important; padding: 0 !important; overflow: hidden; box-shadow: 0 15px 50px rgba(0,0,0,0.2) !important;}
        .swal-modern-title { background: #f8f9fa; padding: 25px 30px !important; margin: 0 !important; font-family: 'Ubuntu', sans-serif; font-size: 1.5rem !important; color: #2c3e50 !important; border-bottom: 1px solid #eaeaea; text-align: left !important; display: flex !important; align-items: center; gap: 15px; }
        .swal-modern-html { padding: 30px !important; text-align: left !important; font-family: 'Ubuntu', sans-serif; font-size: 1.05rem !important; color: #444 !important; line-height: 1.7 !important; white-space: pre-wrap; background: #fff; }
        .swal-msg-box { background: rgba(78, 115, 223, 0.04); border-left: 5px solid #4e73df; padding: 20px 25px; border-radius: 0 8px 8px 0; margin-top: 10px; box-shadow: inset 0 0 10px rgba(0,0,0,0.02); }
        .swal-modern-actions { background: #f8f9fa; padding: 15px 30px !important; margin: 0 !important; border-top: 1px solid #eaeaea; }
        .swal-modern-confirm { border-radius: 8px !important; padding: 10px 25px !important; font-weight: bold !important; letter-spacing: 0.5px; }

        /* Dark Mode Settings */
        body.dark-mode .navigation { background-color: var(--dark-bg); border-left-color: var(--dark-bg); }
        body.dark-mode .navigation ul::-webkit-scrollbar-track { background: var(--dark-bg); }
        body.dark-mode .toggle { color: var(--white); }
        body.dark-mode .notif-btn { color: var(--white); }
        body.dark-mode .notif-badge { border-color: var(--dark-bg-card); }
        body.dark-mode .notif-dropdown { background: rgba(22, 30, 50, 0.95); border-color: #444; box-shadow: 0 10px 40px rgba(0,0,0,0.5); }
        body.dark-mode .notif-body::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.2); }
        body.dark-mode .notif-item { border-bottom-color: #333; color: white; }
        body.dark-mode .notif-title { color: white; }
        body.dark-mode .notif-item:hover { background-color: rgba(255,255,255,0.05); }
        body.dark-mode .notif-footer { background: #1a1a2e; border-top-color: #333; }
        
        body.dark-mode .swal-modern-title { background: #1a1a2e; color: #fff !important; border-bottom-color: #333; }
        body.dark-mode .swal-modern-html { background: #16213e; color: #ddd !important; }
        body.dark-mode .swal-msg-box { background: rgba(255, 255, 255, 0.03); border-left-color: #5a67d8; }
        body.dark-mode .swal-modern-actions { background: #1a1a2e; border-top-color: #333; }

        body.dark-mode .cardBox .card { background-color: rgba(22, 30, 50, 0.85); box-shadow: 0 7px 25px rgba(0, 0, 0, 0.5); border-color: rgba(255,255,255,0.1); }
        body.dark-mode .cardBox .card .cardName, body.dark-mode .cardBox .card .iconBx { color: #bbb; }
        body.dark-mode .gallery-container { background: rgba(22, 30, 50, 0.85); box-shadow: 0 10px 30px rgba(0,0,0,0.5); }
        body.dark-mode .gallery-title { color: #fff; }
        body.dark-mode .gallery-title::after { background: #fff; }
        body.dark-mode .navigation ul li:hover a::before, body.dark-mode .navigation ul li.hovered a::before { box-shadow: 35px 35px 0 10px #0a0514; }
        body.dark-mode .navigation ul li:hover a::after, body.dark-mode .navigation ul li.hovered a::after { box-shadow: 35px -35px 0 10px #0a0514; }
        body.dark-mode #mode-toggle { background: rgba(255, 255, 255, 0.1); color: white; border-color: white; box-shadow: none;}
        
        @keyframes fadeIn { from { opacity: 0; transform: translateY(-10px); } to { opacity: 1; transform: translateY(0); } }
        
        @media (max-width: 991px) { .navigation { left: -300px; } .navigation.active { width: 300px; left: 0; } .main { width: 100%; left: 0; } .main.active { left: 300px; } .cardBox { grid-template-columns: repeat(2, 1fr); } }
        @media (max-width: 768px) { .single-slide { height: 300px; } }
        @media (max-width: 480px) { .cardBox { grid-template-columns: repeat(1, 1fr); } .navigation { width: 100%; left: -100%; z-index: 1000; } .navigation.active { width: 100%; left: 0; } .toggle { z-index: 10001; } .main.active .toggle { color: #fff; position: fixed; right: 0; left: initial; } .single-slide { height: 200px; } .gallery-title { font-size: 1.5rem; } .slider-controls .dot { width: 10px; height: 10px; } .notif-dropdown { width: 260px; right: -50px; } }
    </style>
</head>
<body>

    <!-- ===== 3D ANIMATED BACKGROUND ===== -->
    <div class="bg-3d">
        <div class="bg-grid"></div>
        <div class="layer" id="parallaxLayer">
            <div class="float-book"><i class="fas fa-book"></i></div>
            <div class="float-book"><i class="fas fa-book-open"></i></div>
            <div class="float-book"><i class="fas fa-book"></i></div>
            <div class="float-book"><i class="fas fa-book-open"></i></div>
            <div class="float-book"><i class="fas fa-book"></i></div>
            <div class="float-book"><i class="fas fa-book-open"></i></div>
            <div class="float-page"></div>
            <div class="float-page"></div>
            <div class="float-page"></div>
            <div class="float-page"></div>
            <div class="float-dot"></div>
            <div class="float-dot"></div>
            <div class="float-dot"></div>
            <div class="gradient-orb"></div>
            <div class="gradient-orb"></div>
        </div>
    </div>

    <!-- MAIN FOREGROUND WRAPPER -->
    <div class="container">
        <div class="navigation">
            <ul>
                <li>
                    <a href="#">
                        <span class="icon" style="display: flex; align-items: center; justify-content: center; height: 60px;">
                            <img src="logo2.jpg" alt="Logo" style="width: 36px; height: 36px; border-radius: 50%; object-fit: cover; box-shadow: 0 2px 10px rgba(0,0,0,0.2);">
                        </span>
                        <span class="title">Library Management</span>
                    </a>
                </li>
                <li><a href="StudentDashboard.jsp"><span class="icon"><ion-icon name="home-outline"></ion-icon></span><span class="title">Home</span></a></li>
                <li><a href="StudentIssuedBooks.jsp"><span class="icon"><ion-icon name="book-outline"></ion-icon></span><span class="title">Issued Books</span></a></li>
                <li><a href="AvailableBooks.jsp"><span class="icon"><ion-icon name="file-tray-full-outline"></ion-icon></span><span class="title">Available Books</span></a></li>
                <li><a href="ViewEBooks.jsp"><span class="icon"><ion-icon name="desktop-outline"></ion-icon></span><span class="title">View E-Books</span></a></li>
                <li><a href="DownloadEBooks.jsp"><span class="icon"><ion-icon name="download-outline"></ion-icon></span><span class="title">Downloads E-books</span></a></li>
            </ul>

            <div class="sidebar-profile">
                <div class="user-img">
                    <% if (profileImage != null && !profileImage.isEmpty()) { %>
                        <img src="data:image/jpeg;base64,<%= profileImage %>" alt="Profile Picture">
                    <% } else { %>
                        <%= initials %>
                    <% } %>
                </div>
                <div class="profile-info">
                    <h4><%= fullName %></h4>
                    <p>Roll No: <%= rollNo %></p>
                </div>
                <a href="StudentLogoutServlet" class="logout-btn">
                    <ion-icon name="log-out-outline"></ion-icon>
                    <span>Logout</span>
                </a>
            </div>
        </div>

        <div class="main animate__animated animate__fadeIn">
            <div class="topbar">
                <div class="toggle"><ion-icon name="menu-outline"></ion-icon></div>
                
                <div class="topbar-actions">
                    <button id="mode-toggle" title="Toggle Theme">🌙</button>

                    <div class="notif-wrapper" id="notifWrapper">
                        <button class="notif-btn" id="bellIcon">
                            <i class="fas fa-bell"></i>
                            <span class="notif-badge animate__animated animate__rubberBand" id="notifCount">0</span>
                        </button>
                        
                        <div class="notif-dropdown" id="notifDropdown">
                            <div class="notif-header">
                                <span><i class="fas fa-envelope-open-text me-2"></i>Messages</span>
                                <span style="font-size: 0.8rem; background: rgba(255,255,255,0.2); padding: 4px 10px; border-radius: 12px; font-weight: normal;" id="headerUnreadCount">0 New</span>
                            </div>
                            <div class="notif-body" id="notifList">
                            </div>
                            <div class="notif-footer">
                                <button class="btn-read-all" onclick="markAllRead()"><i class="fas fa-check-double me-1"></i> Read All</button>
                                <button class="btn-clear" onclick="deleteRead()"><i class="fas fa-trash-alt me-1"></i> Clear Read</button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="cardBox">
                <div class="card" onclick="window.location.href='StudentIssuedBooks.jsp'">
                    <div>
                        <div class="numbers"><%= myIssuedCount %></div>
                        <div class="cardName">My Issued Books</div>
                    </div>
                    <div class="iconBx"><ion-icon name="book-outline"></ion-icon></div>
                </div>

                <div class="card" onclick="window.location.href='AvailableBooks.jsp'">
                    <div>
                        <div class="numbers"><%= availableCount %></div>
                        <div class="cardName">Available Books</div>
                    </div>
                    <div class="iconBx"><ion-icon name="file-tray-full-outline"></ion-icon></div>
                </div>
                                
                <div class="card" onclick="window.location.href='ViewEBooks.jsp'">
                    <div>
                        <div class="numbers"><%= ebooksCount %></div>
                        <div class="cardName">Total E-Books</div>
                    </div>
                    <div class="iconBx"><ion-icon name="desktop-outline"></ion-icon></div>
                </div>

                <div class="card" onclick="window.location.href='DownloadEBooks.jsp'">
                    <div>
                        <div class="numbers"><%= downloadEBooksCount %></div>
                        <div class="cardName">My Downloads</div>
                    </div>
                    <div class="iconBx"><ion-icon name="download-outline"></ion-icon></div>
                </div>
            </div>
            
            <div class="gallery-container">
                <h2 class="gallery-title">Our Library Gallery</h2>
                <div class="single-slide">
                    <img src="library_01.jpg" alt="Library Image 1" class="active">
                    <img src="library_05.jpg" alt="Library Image 5">
                    <img src="library_07.jpg" alt="Library Image 7">
                    <img src="library_02.jpg" alt="Library Image 2">
                    <img src="library_03.jpg" alt="Library Image 3">
                    <img src="library_04.jpg" alt="Library Image 4">
                    <img src="library_09.jpg" alt="Library Image 9">
                    <img src="library_08.jpg" alt="Library Image 8">
                </div>
                <div class="slider-controls" id="slider-controls"></div>
            </div>

            <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
            <script>
            $(document).ready(function() {
                // Interactive 3D Parallax JS
                const parallaxLayer = document.getElementById('parallaxLayer');
                if(parallaxLayer) {
                    document.addEventListener('mousemove', function(e) {
                        if (window.innerWidth > 768) {
                            const x = (window.innerWidth / 2 - e.pageX) / 40;
                            const y = (window.innerHeight / 2 - e.pageY) / 40;
                            parallaxLayer.style.transform = `rotateY(${x}deg) rotateX(${y}deg)`;
                        }
                    });
                }

                const modeToggle = document.getElementById("mode-toggle");
                const body = document.body;
                if (localStorage.getItem("theme") === "dark") { body.classList.add("dark-mode"); modeToggle.innerHTML = "☀"; } 
                else { body.classList.remove("dark-mode"); modeToggle.innerHTML = "🌙"; }
                modeToggle.addEventListener("click", () => {
                    body.classList.toggle("dark-mode");
                    if (body.classList.contains("dark-mode")) { modeToggle.innerHTML = "☀"; localStorage.setItem("theme", "dark"); } 
                    else { modeToggle.innerHTML = "🌙"; localStorage.setItem("theme", "light"); }
                });

                const toggle = document.querySelector(".toggle");
                const navigation = document.querySelector(".navigation");
                const main = document.querySelector(".main");
                if (toggle && navigation && main) {
                    toggle.onclick = function() { navigation.classList.toggle("active"); main.classList.toggle("active"); };
                }
                
                const galleryContainer = document.querySelector('.single-slide');
                if (galleryContainer) {
                    const images = galleryContainer.querySelectorAll('img');
                    const sliderControls = document.getElementById('slider-controls');
                    let currentIndex = 0; let autoSlideInterval;
                    if (sliderControls) {
                        images.forEach((_, index) => {
                            const dot = document.createElement('div');
                            dot.classList.add('dot');
                            if (index === 0) dot.classList.add('active');
                            dot.addEventListener('click', () => goToSlide(index));
                            sliderControls.appendChild(dot);
                        });
                    }
                    const dots = sliderControls ? sliderControls.querySelectorAll('.dot') : [];
                    function goToSlide(index) {
                        images[currentIndex].classList.remove('active');
                        if (dots.length > 0) dots[currentIndex].classList.remove('active');
                        currentIndex = index;
                        images[currentIndex].classList.add('active');
                        if (dots.length > 0) dots[currentIndex].classList.add('active');
                        resetAutoSlide();
                    }
                    function nextSlide() { goToSlide((currentIndex + 1) % images.length); }
                    function startAutoSlide() { autoSlideInterval = setInterval(nextSlide, 3000); }
                    function resetAutoSlide() { clearInterval(autoSlideInterval); startAutoSlide(); }
                    images[0].classList.add('active');
                    if (dots.length > 0) dots[0].classList.add('active');
                    startAutoSlide();
                    galleryContainer.addEventListener('mouseenter', () => clearInterval(autoSlideInterval));
                    galleryContainer.addEventListener('mouseleave', startAutoSlide);
                }

                // NOTIFICATION SYSTEM LOGIC
                const notifDropdown = $('#notifDropdown');
                
                $('#bellIcon').click(function(e) {
                    e.stopPropagation();
                    notifDropdown.toggle();
                });

                $(document).click(function(e) {
                    if (!$(e.target).closest('#notifWrapper').length) {
                        notifDropdown.hide();
                    }
                });

                function fetchNotifications() {
                    $.post('StudentNotificationsAPI', { action: 'fetch' }, function(response) {
                        if (response.success) {
                            let unread = response.unreadCount;
                            if (unread > 0) {
                                $('#notifCount').text(unread).show();
                                $('#headerUnreadCount').text(unread + ' New');
                            } else {
                                $('#notifCount').hide();
                                $('#headerUnreadCount').text('0 New');
                            }

                            let html = '';
                            if (response.data.length === 0) {
                                html = '<div style="text-align: center; padding: 40px 20px; color: var(--black2); font-family: sans-serif;"><i class="fas fa-envelope-open fa-3x mb-3" style="opacity: 0.3;"></i><br><span style="font-size: 1.1rem; font-weight: bold;">Inbox Zero!</span><br><span style="font-size: 0.9rem;">You have no new messages.</span></div>';
                            } else {
                                response.data.forEach(function(n) {
                                    let readClass = n.is_read ? '' : 'unread';
                                    let dateObj = new Date(n.created_at);
                                    let timeStr = dateObj.toLocaleDateString() + " " + dateObj.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
                                    
                                    let safeTitle = n.title ? n.title.replace(/'/g, "\\'").replace(/"/g, "&quot;") : '';
                                    let safeMessage = n.message ? n.message.replace(/\n/g, '\\n').replace(/'/g, "\\'").replace(/"/g, "&quot;") : '';
                                    
                                    let iconHtml = '<i class="fas fa-envelope text-primary"></i> ';
                                    if(n.title.toLowerCase().includes('urgent') || n.title.toLowerCase().includes('defaulter')) {
                                        iconHtml = '<i class="fas fa-exclamation-triangle text-danger"></i> ';
                                    }

                                    html += '<div class="notif-item ' + readClass + '" onclick="openNotification(' + n.id + ', \'' + safeTitle + '\', \'' + safeMessage + '\')">' +
                                                '<div class="notif-title">' + iconHtml + n.title + '</div>' +
                                                '<div class="notif-time"><i class="far fa-clock me-1"></i> ' + timeStr + '</div>' +
                                             '</div>';
                                });
                            }
                            $('#notifList').html(html);
                        }
                    }, 'json');
                }

                fetchNotifications();
                setInterval(fetchNotifications, 10000);

                window.openNotification = function(id, title, message) {
                    $.post('StudentNotificationsAPI', { action: 'markRead', id: id }, function() {
                        fetchNotifications(); 
                    });

                    let headerIcon = title.toLowerCase().includes('urgent') || title.toLowerCase().includes('defaulter') 
                        ? '<i class="fas fa-exclamation-triangle text-danger"></i>' 
                        : '<i class="fas fa-envelope-open-text text-primary"></i>';

                    Swal.fire({
                        title: headerIcon + '  ' + title,
                        html: '<div class="swal-msg-box">' + message + '</div>',
                        confirmButtonColor: '#4e73df',
                        confirmButtonText: '<i class="fas fa-check-circle me-2"></i>Close Message',
                        width: '650px',
                        showClass: { popup: 'animate__animated animate__zoomIn' },
                        hideClass: { popup: 'animate__animated animate__zoomOut' },
                        customClass: {
                            popup: 'swal-modern-popup',
                            title: 'swal-modern-title',
                            htmlContainer: 'swal-modern-html',
                            actions: 'swal-modern-actions',
                            confirmButton: 'swal-modern-confirm'
                        }
                    });
                    notifDropdown.hide();
                };

                window.markAllRead = function() {
                    $.post('StudentNotificationsAPI', { action: 'markAllRead' }, function(res) {
                        if(res.success) fetchNotifications();
                    }, 'json');
                };

                window.deleteRead = function() {
                    $.post('StudentNotificationsAPI', { action: 'deleteRead' }, function(res) {
                        if(res.success) fetchNotifications();
                    }, 'json');
                };
            });
            </script>
            <script type="module" src="https://unpkg.com/ionicons@5.5.2/dist/ionicons/ionicons.esm.js"></script>
            <script nomodule src="https://unpkg.com/ionicons@5.5.2/dist/ionicons/ionicons.js"></script>
        </div>
    </div>
    
    <script>
    (function() {
        const idleLimit = 10 * 60 * 1000; 
        let idleTimer;

        function resetIdleTimer() {
            clearTimeout(idleTimer);
            idleTimer = setTimeout(autoLogout, idleLimit);
        }

        function autoLogout() {
            Swal.fire({
                icon: 'warning',
                title: 'Session Expired',
                text: 'You have been logged out due to 10 minutes of inactivity.',
                timer: 3000,
                showConfirmButton: false
            }).then(() => {
                window.location.href = 'StudentLogoutServlet';
            });
        }

        ['mousemove', 'mousedown', 'keypress', 'touchstart', 'scroll'].forEach(event => {
            document.addEventListener(event, resetIdleTimer, true);
        });
        resetIdleTimer();
    })();
    </script>
</body>
</html>