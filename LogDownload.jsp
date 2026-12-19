<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ page import="BackendCode.DatabaseConnection,java.sql.*" %>
<%
    response.setHeader("Cache-Control", "no-store");
    if (!"POST".equals(request.getMethod())) { response.setStatus(405); out.print("error"); return; }
    Object student = session.getAttribute("crn");
    if (student == null || student.toString().trim().isEmpty()) { response.setStatus(401); out.print("error"); return; }
    String crn = student.toString().trim();
    int ebookId;
    try {
        ebookId = Integer.parseInt(request.getParameter("ebookId"));
        if (ebookId <= 0) throw new NumberFormatException();
    } catch (NumberFormatException e) { response.setStatus(400); out.print("error"); return; }
    try (Connection conn = DatabaseConnection.getConnection()) {
        String sql = "INSERT INTO downloaded_ebooks (crn, ebook_id, title, author, pdf_url, download_date) "
                   + "SELECT ?, e.id, e.title, e.author, e.pdf_url, NOW() FROM ebooks e WHERE e.id = ? "
                   + "AND NOT EXISTS (SELECT 1 FROM downloaded_ebooks d WHERE d.crn = ? AND d.ebook_id = e.id)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, crn);
            ps.setInt(2, ebookId);
            ps.setString(3, crn);
            if (ps.executeUpdate() > 0) { out.print("success"); return; }
        }
        try (PreparedStatement ps = conn.prepareStatement("SELECT id FROM ebooks WHERE id = ?")) {
            ps.setInt(1, ebookId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) { out.print("exists"); }
                else { response.setStatus(404); out.print("error"); }
            }
        }
    } catch (Exception e) {
        application.log("LogDownload.jsp: unable to save e-book", e);
        response.setStatus(500);
        out.print("error");
    }
%>
