<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Base64" %>
<%@ page import="java.sql.*" %>
<%
response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
response.setHeader("Pragma", "no-cache");
response.setDateHeader("Expires", 0);

String email = (String) session.getAttribute("email");
String firstName = (String) session.getAttribute("first_name");
String lastName = (String) session.getAttribute("last_name");
String contactNumber = (String) session.getAttribute("contact_number");
String profileImage = (String) session.getAttribute("profile_image");
String address = (String) session.getAttribute("address");

if (email == null || email.trim().isEmpty()) {
    response.sendRedirect("Login.jsp");
    return;
}

String fullName = "";
if (firstName != null && lastName != null) {
    fullName = firstName + " " + lastName;
} else if (firstName != null) {
    fullName = firstName;
} else if (lastName != null) {
    fullName = lastName;
} else {
    fullName = "Admin";
}

String initials = "A";
if (firstName != null && !firstName.isEmpty() && lastName != null && !lastName.isEmpty()) {
    initials = firstName.substring(0, 1).toUpperCase() + lastName.substring(0, 1).toUpperCase();
} else if (firstName != null && !firstName.isEmpty()) {
    initials = firstName.substring(0, 1).toUpperCase();
}

if (contactNumber == null || profileImage == null || address == null) {
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://library-db-service-adihpcl9598-1e40.k.aivencloud.com:18683/defaultdb?useSSL=true&requireSSL=true&autoReconnect=true&failOverReadOnly=false&serverTimezone=UTC", "avnadmin", "AVNS_M_y84BDpUY38oAAS0w1");
        
        String query = "SELECT first_name, last_name, contact_number, profile_image, address FROM lib_loginsignup WHERE email = ?";
        PreparedStatement pstmt = conn.prepareStatement(query);
        pstmt.setString(1, email); 
        
        ResultSet rs = pstmt.executeQuery();
        if (rs.next()) {
            firstName = rs.getString("first_name");
            lastName = rs.getString("last_name");
            contactNumber = rs.getString("contact_number");
            address = rs.getString("address");
            
            byte[] imageBytes = rs.getBytes("profile_image");
            if (imageBytes != null && imageBytes.length > 0) {
                profileImage = Base64.getEncoder().encodeToString(imageBytes);
                session.setAttribute("profile_image", profileImage);
            }
            
            session.setAttribute("first_name", firstName);
            session.setAttribute("last_name", lastName);
            session.setAttribute("contact_number", contactNumber);
            session.setAttribute("address", address);
        }
        
        rs.close();
        pstmt.close();
        conn.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11/dist/sweetalert2.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css"/>
    <link rel="icon" type="image/x-icon" href="logo2.jpg">
    <title>Admin Dashboard</title>
    
   <style>
        @import url("https://fonts.googleapis.com/css2?family=Ubuntu:wght@300;400;500;700&display=swap");
        
        * { font-family: "Ubuntu", sans-serif; margin: 0; padding: 0; box-sizing: border-box; }
        
        :root { 
            --blue: #2a2185; 
            --white: #fff; 
            --gray: #f5f5f5; 
            --black1: #222; 
            --black2: #999; 
            --dark-bg: #1e1e1e; 
            --dark-bg-card: #333; 
        }
        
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
        
        .navigation { position: fixed; top: 0; left: 0; width: 300px; height: 100vh; background: var(--blue); border-left: 10px solid var(--blue); transition: 0.5s; overflow: hidden; display: flex; flex-direction: column; justify-content: space-between; z-index: 1000;}
        .navigation.active { width: 80px; }
        
        .navigation ul { width: 100%; flex-grow: 1; overflow-y: auto; overflow-x: hidden; padding-bottom: 10px; }
        .navigation ul::-webkit-scrollbar { width: 5px; }
        .navigation ul::-webkit-scrollbar-track { background: var(--blue); }
        .navigation ul::-webkit-scrollbar-thumb { background: rgba(255, 255, 255, 0.2); border-radius: 10px; }
        .navigation ul::-webkit-scrollbar-thumb:hover { background: rgba(255, 255, 255, 0.4); }
        
        .navigation ul li { position: relative; width: 100%; list-style: none; border-top-left-radius: 30px; border-bottom-left-radius: 30px; }
        .navigation ul li:hover, .navigation ul li.hovered { background-color: var(--white); }
        .navigation ul li:nth-child(1) { margin-bottom: 40px; pointer-events: none; }
        .navigation ul li a { position: relative; display: block; width: 100%; display: flex; text-decoration: none; color: var(--white); }
        .navigation ul li:hover a, .navigation ul li.hovered a { color: var(--blue); }
        .navigation ul li a .icon { position: relative; display: block; min-width: 60px; height: 60px; line-height: 75px; text-align: center; }
        .navigation ul li a .icon ion-icon { font-size: 1.75rem; }
        .navigation ul li a .title { position: relative; display: block; padding: 0 10px; height: 60px; line-height: 60px; text-align: start; white-space: nowrap; }
        
        .navigation ul li:hover a::before, .navigation ul li.hovered a::before { content: ""; position: absolute; right: 0; top: -50px; width: 50px; height: 50px; background-color: transparent; border-radius: 50%; box-shadow: 35px 35px 0 10px var(--white); pointer-events: none; }
        .navigation ul li:hover a::after, .navigation ul li.hovered a::after { content: ""; position: absolute; right: 0; bottom: -50px; width: 50px; height: 50px; background-color: transparent; border-radius: 50%; box-shadow: 35px -35px 0 10px var(--white); pointer-events: none; }

        .sidebar-widget { margin: 5px; padding: 12px; background: rgba(255, 255, 255, 0.1); border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 16px; display: flex; align-items: center; justify-content: space-between; color: var(--white); transition: all 0.4s ease; overflow: hidden; flex-shrink: 0; }
        body.dark-mode .sidebar-widget { background: rgba(0, 0, 0, 0.2); border-color: rgba(255, 255, 255, 0.05); }

        .widget-profile-info { display: flex; align-items: center; gap: 12px; overflow: hidden; }
        .widget-user-img { width: 45px; height: 45px; border-radius: 12px; background: var(--white); color: var(--blue); display: flex; align-items: center; justify-content: center; font-size: 18px; font-weight: bold; overflow: hidden; flex-shrink: 0; box-shadow: 0 4px 10px rgba(0,0,0,0.1); }
        .widget-user-img img { width: 100%; height: 100%; object-fit: cover; }
        .widget-text { display: flex; flex-direction: column; overflow: hidden; white-space: nowrap; max-width: 120px; }
        .widget-text h4 { font-size: 0.95rem; color: var(--white); margin: 0; text-overflow: ellipsis; overflow: hidden; font-weight: 600; }
        .widget-text p { font-size: 0.75rem; color: rgba(255,255,255,0.7); margin: 0; text-overflow: ellipsis; overflow: hidden; }

        .widget-logout-btn { width: 40px; height: 40px; border-radius: 10px; background: rgba(255, 71, 87, 0.2); color: #ff4757; display: flex; align-items: center; justify-content: center; text-decoration: none; transition: all 0.3s ease; font-size: 1.3rem; flex-shrink: 0; }
        .widget-logout-btn:hover { background: #ff4757; color: var(--white); transform: scale(1.05); box-shadow: 0 5px 15px rgba(255, 71, 87, 0.4); }

        .navigation.active .sidebar-widget { margin: 10px; flex-direction: column; justify-content: center; gap: 15px; padding: 15px 0; border-radius: 20px; }
        .navigation.active .widget-text { display: none; }
        .navigation.active .widget-user-img { border-radius: 50%; width: 40px; height: 40px; }
        .navigation.active .widget-logout-btn { border-radius: 50%; width: 40px; height: 40px; }

        .main { position: absolute; width: calc(100% - 300px); left: 300px; min-height: 100vh; background: transparent; transition: 0.5s; }
        .main.active { width: calc(100% - 80px); left: 80px; }
        .topbar { width: 100%; height: 70px; display: flex; justify-content: space-between; align-items: center; padding: 0 20px; }
        .toggle { position: relative; width: 60px; height: 60px; display: flex; justify-content: center; align-items: center; font-size: 2.5rem; cursor: pointer; color: var(--black1); }

        .top-actions { display: flex; align-items: center; gap: 15px; }
        #mode-toggle { background: linear-gradient(115deg, #0a0a0a, #4e54c8); border: 2px solid rgba(255, 165, 0, 0.6); color: #ff6600; border-radius: 50%; font-size: 20px; cursor: pointer; transition: all 0.3s ease; box-shadow: 0px 5px 15px rgba(255, 165, 0, 0.5); display: flex; align-items: center; justify-content: center; width: 45px; height: 45px; }
        #mode-toggle:hover { transform: scale(1.1); }

        /* Cards Glassmorphism over 3D */
        .cardBox { position: relative; width: 100%; padding: 20px; display: grid; grid-template-columns: repeat(5, 1fr); grid-gap: 15px; }
        .cardBox .card { position: relative; background: rgba(255, 255, 255, 0.85); backdrop-filter: blur(10px); padding: 20px; border-radius: 20px; display: flex; justify-content: space-between; cursor: pointer; box-shadow: 0 7px 25px rgba(0, 0, 0, 0.08); transition: background 0.3s; border: 1px solid rgba(255,255,255,0.5);}
        .cardBox .card .numbers { position: relative; font-weight: 500; font-size: 2rem; color: var(--blue); }
        .cardBox .card .cardName { color: var(--black2); font-size: 0.95rem; margin-top: 5px; font-weight: 600; }
        .cardBox .card .iconBx { font-size: 2.5rem; color: var(--black2); transition: color 0.3s; }
        .cardBox .card:hover { background: var(--blue); border-color: var(--blue); }
        .cardBox .card:hover .numbers, .cardBox .card:hover .cardName, .cardBox .card:hover .iconBx { color: var(--white); }

        body.dark-mode .navigation { background-color: #1e1e1e; color: white; border-left-color: #1e1e1e; }
        body.dark-mode .navigation ul::-webkit-scrollbar-track { background: #1e1e1e; }
        body.dark-mode .main { background: transparent; color: white; }
        body.dark-mode .cardBox .card { background-color: rgba(22, 30, 50, 0.85); box-shadow: 0 7px 25px rgba(0, 0, 0, 0.5); border-color: rgba(255,255,255,0.1); }
        body.dark-mode .cardBox .card .cardName, body.dark-mode .cardBox .card .iconBx { color: #bbb; }
        body.dark-mode .navigation ul li:hover a::before, body.dark-mode .navigation ul li.hovered a::before { box-shadow: 35px 35px 0 10px #1e1e1e; }
        body.dark-mode .navigation ul li:hover a::after, body.dark-mode .navigation ul li.hovered a::after { box-shadow: 35px -35px 0 10px #1e1e1e; }
        body.dark-mode .toggle { color: var(--white); }

        .gallery-container { width: 100%; max-width: 1000px; margin: 30px auto; padding: 20px; position: relative; overflow: hidden; border-radius: 15px; box-shadow: 0 10px 30px rgba(0,0,0,0.1); background: rgba(255, 255, 255, 0.85); backdrop-filter: blur(10px); }
        .gallery-title { text-align: center; margin-bottom: 20px; font-size: 2rem; color: var(--blue); position: relative; font-weight: 700; }
        .gallery-title::after { content: ''; position: absolute; bottom: -10px; left: 50%; transform: translateX(-50%); width: 100px; height: 3px; background: var(--blue); }
        .single-slide { width: 100%; height: 400px; position: relative; overflow: hidden; border-radius: 10px; }
        .single-slide img { width: 100%; height: 100%; object-fit: cover; position: absolute; top: 0; left: 0; opacity: 0; transition: opacity 1s ease-in-out; border-radius: 10px; box-shadow: 0 5px 15px rgba(0,0,0,0.2); }
        .single-slide img.active { opacity: 1; }
        .slider-controls { position: absolute; bottom: 20px; left: 50%; transform: translateX(-50%); display: flex; gap: 10px; z-index: 10; }
        .slider-controls .dot { width: 12px; height: 12px; border-radius: 50%; background: rgba(255,255,255,0.5); cursor: pointer; transition: all 0.3s; }
        .slider-controls .dot.active { background: var(--blue); transform: scale(1.2); }
        body.dark-mode .gallery-container { background: rgba(22, 30, 50, 0.85); box-shadow: 0 10px 30px rgba(0,0,0,0.5); }
        body.dark-mode .gallery-title { color: #fff; }
        body.dark-mode .gallery-title::after { background: #fff; }
        body.dark-mode .slider-controls .dot { background: rgba(255,255,255,0.3); }
        body.dark-mode .slider-controls .dot.active { background: var(--white); }

        @media (max-width: 1400px) { .cardBox { grid-template-columns: repeat(3, 1fr); } }
        @media (max-width: 991px) {
            .navigation { left: -300px; }
            .navigation.active { width: 300px; left: 0; }
            .main { width: 100%; left: 0; }
            .main.active { left: 300px; }
            .cardBox { grid-template-columns: repeat(2, 1fr); }
        }
        @media (max-width: 768px) { .single-slide { height: 300px; } }
        @media (max-width: 480px) {
            .navigation { width: 100%; left: -100%; z-index: 1000; }
            .navigation.active { width: 100%; left: 0; }
            .toggle { z-index: 10001; }
            .main.active .toggle { color: #fff; position: fixed; right: 0; left: initial; }
            .cardBox { grid-template-columns: repeat(1, 1fr); }
            .gallery-title { font-size: 1.5rem; } .single-slide { height: 200px; } .slider-controls .dot { width: 10px; height: 10px; }
        }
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

    <!-- =============== Navigation ================ -->
    <div class="container">
        <div class="navigation">
            <!-- Scrollable Menu Area -->
            <ul>
                <li>
                    <a href="#">
                        <span class="icon" style="display: flex; align-items: center; justify-content: center; height: 60px;">
                            <img src="logo2.jpg" alt="Logo" style="width: 34px; height: 34px; border-radius: 50%; object-fit: cover; box-shadow: 0 2px 10px rgba(0,0,0,0.2);">
                        </span>
                        <span class="title">Library Management</span>
                    </a>
                </li>
                <li>
                    <a href="#">
                        <span class="icon"><ion-icon name="home-outline"></ion-icon></span>
                        <span class="title">Home</span>
                    </a>
                </li>
                <li>
                    <a href="Addstudent.jsp">
                        <span class="icon"><ion-icon name="people-outline"></ion-icon></span>
                        <span class="title">Manage Students</span>
                    </a>
                </li>
                <li>
                    <a href="Addbooks.jsp">
                        <span class="icon"><ion-icon name="book-outline"></ion-icon></span>
                        <span class="title">Manage Books</span>
                    </a>
                </li>
                <li>
                    <a href="Issuebooks.jsp">
                        <span class="icon"><ion-icon name="book-outline"></ion-icon></span>
                        <span class="title">Issue Books</span>
                    </a>
                </li>
                <li>
                    <a href="submittedBooks.jsp">
                        <span class="icon"><ion-icon name="cart-outline"></ion-icon></span>
                        <span class="title">Return Books</span>
                    </a>
                </li>
                <li>
                    <a href="ViewIssuedBooks.jsp">
                        <span class="icon"><ion-icon name="book-outline"></ion-icon></span>
                        <span class="title">View issued Books</span>
                    </a>
                </li>
                <li>
                    <a href="studentRecords.jsp">
                        <span class="icon"><ion-icon name="people-outline"></ion-icon></span>
                        <span class="title">View Students</span>
                    </a>
                </li>
                <li>
                    <a href="BooksRecords.jsp">
                        <span class="icon"><ion-icon name="book-outline"></ion-icon></span>
                        <span class="title">View Books Data</span>
                    </a>
                </li>
                <li>
                    <a href="AdminViewEBooks.jsp">
                        <span class="icon"><ion-icon name="cloud-upload-outline"></ion-icon></span>
                        <span class="title">Upload E-Books</span>
                    </a>
                </li>
                <li>
                    <a href="Report.jsp">
                        <span class="icon"><ion-icon name="receipt-outline"></ion-icon></span>
                        <span class="title">Reports</span>
                    </a>
                </li>
            </ul>
            
            <!-- Fixed Profile & Logout Widget at the bottom -->
            <div class="sidebar-widget">
                <div class="widget-profile-info">
                    <div class="widget-user-img">
                        <% if (profileImage != null && !profileImage.isEmpty()) { %>
                            <img src="data:image/jpeg;base64,<%= profileImage %>" alt="Profile">
                        <% } else { %>
                            <%= initials %>
                        <% } %>
                    </div>
                    <div class="widget-text">
                        <h4><%= fullName %></h4>
                        <p title="<%= email %>"><%= email %></p>
                    </div>
                </div>
                <a href="LogoutServlet" class="widget-logout-btn" title="Logout">
                    <ion-icon name="log-out-outline"></ion-icon>
                </a>
            </div>
        </div>

        <!-- ========================= Main ==================== -->
        <div class="main animate__animated animate__fadeIn">
            <div class="topbar">
                <div class="toggle">
                    <ion-icon name="menu-outline"></ion-icon>
                </div>
                <div class="top-actions">
                    <button id="mode-toggle" title="Toggle Theme">🌙</button>
                </div>
            </div>

            <!-- ======================= Cards ================== -->
            <div class="cardBox">
                <div class="card" onclick="window.location.href='studentRecords.jsp'">
                    <div>
                        <div class="numbers" id="studentCount">0</div>
                        <div class="cardName">Total Students</div>
                    </div>
                    <div class="iconBx"><ion-icon name="people-outline"></ion-icon></div>
                </div>

                <div class="card" onclick="window.location.href='BooksRecords.jsp'">
                    <div>
                        <div class="numbers" id="bookCount">0</div>
                        <div class="cardName">Total Books</div>
                    </div>
                    <div class="iconBx"><ion-icon name="book-outline"></ion-icon></div>
                </div>

                <div class="card" onclick="window.location.href='AllIssuedBooks.jsp'">
                    <div>
                        <div class="numbers" id="issuedBookCount">0</div>
                        <div class="cardName">Issued Books</div>
                    </div>
                    <div class="iconBx"><ion-icon name="book-outline"></ion-icon></div>
                </div>
                
                <div class="card" onclick="window.location.href=''">
                    <div>
                        <div class="numbers" id="availableBookCount">0</div>
                        <div class="cardName">Available Books</div>
                    </div>
                    <div class="iconBx"><ion-icon name="file-tray-full-outline"></ion-icon></div>
                </div>
                
                <div class="card" onclick="window.location.href='AdminViewEBooks.jsp'">
                    <div>
                        <div class="numbers" id="eBooksCount">0</div>
                        <div class="cardName">Total E-Books</div>
                    </div>
                    <div class="iconBx"><ion-icon name="desktop-outline"></ion-icon></div>
                </div>
            </div>

            <!-- =================== Single Image Gallery ================== -->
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

            <!-- =========== Scripts =========  -->
            <script>
    document.addEventListener("DOMContentLoaded", () => {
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

        if (localStorage.getItem("theme") === "dark") {
            body.classList.add("dark-mode");
            modeToggle.innerHTML = "☀";
        } else {
            body.classList.remove("dark-mode");
            modeToggle.innerHTML = "🌙";
        }

        modeToggle.addEventListener("click", () => {
            body.classList.toggle("dark-mode");
            if (body.classList.contains("dark-mode")) {
                modeToggle.innerHTML = "☀";
                localStorage.setItem("theme", "dark");
            } else {
                modeToggle.innerHTML = "🌙";
                localStorage.setItem("theme", "light");
            }
        });

        const toggle = document.querySelector(".toggle");
        const navigation = document.querySelector(".navigation");
        const main = document.querySelector(".main");

        if (toggle && navigation && main) {
            toggle.onclick = function() {
                navigation.classList.toggle("active");
                main.classList.toggle("active");
            };
        }
        
        // Single Image Gallery Functionality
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
    });
</script>
            <script type="module" src="https://unpkg.com/ionicons@5.5.2/dist/ionicons/ionicons.esm.js"></script>
            <script nomodule src="https://unpkg.com/ionicons@5.5.2/dist/ionicons/ionicons.js"></script>
        </div>
    </div>
    
<!-- ===== PERFECT LIVE COUNT SCRIPT ===== -->
<script>
  function fetchCountsSafely(endpoint, elementId) {
    fetch(endpoint)
      .then(response => {
          if (!response.ok) throw new Error('Fetch failed');
          return response.text();
      })
      .then(count => {
          let el = document.getElementById(elementId);
          if(el) el.innerText = count.trim() || "0";
      })
      .catch(error => {
          let el = document.getElementById(elementId);
          if(el && el.innerText === "") el.innerText = "0";
      });
  }

  function initializeCounts() {
    fetchCountsSafely('BooksCount', 'bookCount');
    fetchCountsSafely('TotalStudentCount', 'studentCount');
    fetchCountsSafely('IssuesBooksCount', 'issuedBookCount');
    fetchCountsSafely('EBookActionServlet?action=count', 'eBooksCount');

    // Dynamically Calculates Available Books instantly
    Promise.all([
        fetch('BooksCount').then(r => r.ok ? r.text() : "0"),
        fetch('IssuesBooksCount').then(r => r.ok ? r.text() : "0")
    ]).then(([total, issued]) => {
        let available = parseInt(total.trim() || 0) - parseInt(issued.trim() || 0);
        let el = document.getElementById('availableBookCount');
        if(el) el.innerText = available >= 0 ? available : 0;
    }).catch(err => {
        let el = document.getElementById('availableBookCount');
        if(el && el.innerText === "") el.innerText = "0";
    });
  }

  document.addEventListener("DOMContentLoaded", function() {
    initializeCounts();
    setInterval(initializeCounts, 60000); // Live refresh every 60s
  });
</script>

<!-- ===== AUTO LOGOUT SCRIPT ===== -->
<script>
(function() {
    const idleLimit = 10 * 60 * 1000; // 10 minutes in milliseconds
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
            window.location.href = 'LogoutServlet';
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