<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.time.LocalDate, java.time.temporal.ChronoUnit" %>
<%
    String crn = request.getParameter("crn");
    if (crn == null || crn.trim().isEmpty()) {
        out.print("{\"status\":\"error\", \"message\":\"CRN is required\"}");
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://library-db-service-adihpcl9598-1e40.k.aivencloud.com:18683/defaultdb?useSSL=true&requireSSL=true&autoReconnect=true&serverTimezone=UTC", "avnadmin", "AVNS_M_y84BDpUY38oAAS0w1");

        // Select all active issues
        String query = "SELECT due_date, status " +
                       "FROM book_issues " +
                       "WHERE crn = ? AND status != 'RETURNED'";
        
        pstmt = conn.prepareStatement(query);
        pstmt.setString(1, crn);
        rs = pstmt.executeQuery();

        boolean isDefaulter = false;
        long totalPendingFine = 0;
        LocalDate today = LocalDate.now();

        while (rs.next()) {
            Date sqlDueDate = rs.getDate("due_date");
            String status = rs.getString("status");
            
            if (sqlDueDate != null) {
                LocalDate dueDate = sqlDueDate.toLocalDate();
                long daysLate = ChronoUnit.DAYS.between(dueDate, today);
                
                if (daysLate > 0) {
                    // EXACTLY ₹5 per day calculation matching all other servlets
                    totalPendingFine += (daysLate * 5); 
                    
                    // 15 Days Threshold for Defaulter
                    if (daysLate >= 15 || "DEFAULTER".equalsIgnoreCase(status)) {
                        isDefaulter = true;
                    }
                } else if ("DEFAULTER".equalsIgnoreCase(status)) {
                    isDefaulter = true;
                }
            }
        }

        out.print("{\"status\":\"success\", \"isDefaulter\":" + isDefaulter + ", \"totalFine\":" + totalPendingFine + "}");

    } catch (Exception e) {
        out.print("{\"status\":\"error\", \"message\":\"Database Error: " + e.getMessage() + "\"}");
    } finally {
        try { if (rs != null) rs.close(); } catch (SQLException e) { }
        try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { }
        try { if (conn != null) conn.close(); } catch (SQLException e) { }
    }
%>