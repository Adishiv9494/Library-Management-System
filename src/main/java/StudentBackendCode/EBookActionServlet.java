package StudentBackendCode;

import BackendCode.DatabaseConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.sql.*;
import java.util.UUID;

@WebServlet(urlPatterns = {"/EBookActionServlet", "/ebook_uploads/*"})
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 50L * 1024 * 1024,
                 maxRequestSize = 55L * 1024 * 1024)
public class EBookActionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String UPLOAD_DIR = "ebook_uploads";

    private java.nio.file.Path storage() throws IOException {
        return Files.createDirectories(java.nio.file.Paths.get(System.getenv().getOrDefault("LIB_EBOOK_DIR", System.getProperty("user.home") + File.separator + "LibraryEBooks")));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if ("/ebook_uploads".equals(request.getServletPath())) {
            HttpSession session = request.getSession(false);
            if (session == null || (session.getAttribute("user_id") == null && session.getAttribute("crn") == null)) {
                response.sendError(403); return;
            }
            String name = request.getPathInfo();
            if (name == null || !name.matches("/[^/\\\\]+[.]([pP][dD][fF])") || name.contains("..")) {
                response.sendError(400); return;
            }
            java.nio.file.Path file = storage().resolve(name.substring(1));
            if (!Files.isRegularFile(file)) {
                String legacy = getServletContext().getRealPath("/ebook_uploads" + name);
                if (legacy != null) file = java.nio.file.Paths.get(legacy);
            }
            if (!Files.isRegularFile(file)) { response.sendError(404, "PDF file missing. Ask the librarian to restore it."); return; }
            response.setContentType("application/pdf");
            response.setHeader("X-Content-Type-Options", "nosniff");
            response.setContentLengthLong(Files.size(file));
            Files.copy(file, response.getOutputStream());
            return;
        }
        response.setContentType("text/plain");
        response.setCharacterEncoding("UTF-8");
        if (!"count".equals(request.getParameter("action"))) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        try (Connection con = DatabaseConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM ebooks")) {
            response.getWriter().print(rs.next() ? rs.getInt(1) : 0);
        } catch (Exception e) {
            log("Unable to count e-books", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user_id") == null) {
            response.setStatus(403);
            response.getWriter().write("{\"status\":\"error\",\"message\":\"Please log in as administrator.\"}");
            return;
        }
        try {
            request.setCharacterEncoding("UTF-8");
            String action = request.getParameter("action");
            if ("upload".equals(action)) upload(request, response);
            else if ("delete".equals(action)) delete(request, response);
            else response.getWriter().write("{\"status\":\"error\",\"message\":\"Invalid action\"}");
        } catch (Exception e) {
            log("E-book action failed", e);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"status\":\"error\",\"message\":\"E-book operation failed. Check server log.\"}");
        }
    }

    private void upload(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String title = clean(request.getParameter("title"));
        String author = clean(request.getParameter("author"));
        String edition = clean(request.getParameter("edition"));
        String description = clean(request.getParameter("description"));
        Part part = request.getPart("pdfFile");
        if (title == null || author == null || part == null || part.getSize() == 0) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"status\":\"error\",\"message\":\"Title, author and PDF file are required.\"}");
            return;
        }
        String submitted = part.getSubmittedFileName();
        if (submitted == null || !submitted.toLowerCase().endsWith(".pdf")) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"status\":\"error\",\"message\":\"Only PDF files are allowed.\"}");
            return;
        }
        byte[] signature = new byte[5];
        try (java.io.InputStream input = part.getInputStream()) {
            if (input.readNBytes(signature, 0, 5) != 5 ||
                    !new String(signature, java.nio.charset.StandardCharsets.US_ASCII).equals("%PDF-")) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"status\":\"error\",\"message\":\"The selected file is not a valid PDF.\"}");
                return;
            }
        }
        String fileName = UUID.randomUUID().toString().replace("-", "") + ".pdf";
        File destination = storage().resolve(fileName).toFile();
        try (java.io.InputStream input = part.getInputStream()) {
            Files.copy(input, destination.toPath());
        }
        String relativeUrl = UPLOAD_DIR + "/" + fileName;
        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                 "INSERT INTO ebooks (title, author, edition, description, pdf_url) VALUES (?, ?, ?, ?, ?)")) {
            ps.setString(1, title);
            ps.setString(2, author);
            ps.setString(3, edition);
            ps.setString(4, description);
            ps.setString(5, relativeUrl);
            ps.executeUpdate();
        } catch (Exception e) {
            Files.deleteIfExists(destination.toPath());
            throw e;
        }
        response.getWriter().write("{\"status\":\"success\"}");
    }

    private void delete(HttpServletRequest request, HttpServletResponse response) throws Exception {
        int id;
        try { id = Integer.parseInt(request.getParameter("id")); }
        catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"status\":\"error\",\"message\":\"Invalid e-book ID\"}");
            return;
        }
        String path = null;
        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement find = con.prepareStatement("SELECT pdf_url FROM ebooks WHERE id=?")) {
            find.setInt(1, id);
            try (ResultSet rs = find.executeQuery()) { if (rs.next()) path = rs.getString(1); }
            if (path == null) {
                response.getWriter().write("{\"status\":\"error\",\"message\":\"E-book not found\"}");
                return;
            }
            try (PreparedStatement del = con.prepareStatement("DELETE FROM ebooks WHERE id=?")) {
                del.setInt(1, id);
                del.executeUpdate();
            }
        }
        // Keep physical files so existing student download records remain usable.

        response.getWriter().write("{\"status\":\"success\"}");
    }

    private String clean(String value) {
        if (value == null) return null;
        String v = value.trim();
        return v.isEmpty() ? null : v;
    }
}
