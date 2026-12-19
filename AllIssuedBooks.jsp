<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="BackendCode.DatabaseConnection" %>
<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<%
    String adminEmail = (String) session.getAttribute("email");
    if (adminEmail == null || adminEmail.trim().isEmpty()) {
        response.sendRedirect("Login.jsp");
        return;
    }
%>
<%!
    private String html(String value) {
        return value == null ? "" : value.replace("&", "&amp;")
            .replace("<", "&lt;").replace(">", "&gt;")
            .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<!DOCTYPE html>
<html lang="en" data-bs-theme="light">
<head>
    <meta charset="UTF-8">
    <title>All Issued Books</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.5/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script>
        document.documentElement.setAttribute('data-bs-theme',
            localStorage.getItem('theme') === 'dark' ? 'dark' : 'light');
    </script>
</head>
<body>
    <div class="container py-4">
        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
            <a href="<%= request.getContextPath() %>/Dashboard.jsp" class="btn btn-outline-primary"><i class="fas fa-arrow-left me-2"></i>Back</a>
            <h2 class="mb-0 text-primary"><i class="fas fa-book-reader me-2"></i>All Issued Books</h2>
            <button id="themeToggle" type="button" class="btn btn-outline-secondary" aria-label="Toggle light and dark mode"><i id="themeIcon" class="fas fa-moon"></i></button>
        </div>
        <div class="card shadow-sm p-4">
            <div class="table-responsive">
            <table id="allIssuedTable" class="table table-hover align-middle">
                <thead>
                    <tr>
                        <!-- 8 HEADERS -->
                        <th>Issue ID</th>
                        <th>CRN</th>
                        <th>Student Name</th>
                        <th>Accession No</th>
                        <th>Book Title</th>
                        <th>Issue Date</th>
                        <th>Due Date</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        boolean loadFailed = false;
                        Connection conn = null;
                        PreparedStatement pstmt = null;
                        ResultSet rs = null;
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            conn = DatabaseConnection.getConnection();
                            
                            String query = "SELECT issue_id, crn, student_name, accession_number, book_title, issue_date, due_date, status FROM book_issues WHERE return_date IS NULL AND UPPER(TRIM(COALESCE(status, 'ISSUED'))) <> 'RETURNED' ORDER BY issue_date DESC, issue_id DESC";
                            pstmt = conn.prepareStatement(query);
                            rs = pstmt.executeQuery();
                            
                            SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");
                            while (rs.next()) {
                                Date issueDate = rs.getDate("issue_date");
                                Date dueDate = rs.getDate("due_date");
                                String status = rs.getString("status");
                                if (status == null || status.trim().isEmpty()) status = "ISSUED";
                                
                                String badgeClass = "bg-warning text-dark"; 
                                if ("RETURNED".equalsIgnoreCase(status)) badgeClass = "bg-success";
                                else if ("OVERDUE".equalsIgnoreCase(status) || "DEFAULTER".equalsIgnoreCase(status)) badgeClass = "bg-danger";
                                else if ("ON DUE".equalsIgnoreCase(status)) badgeClass = "bg-info";
                    %>
                    <tr>
                        <!-- 8 DATA CELLS -->
                        <td>#<%= rs.getInt("issue_id") %></td>
                        <td><%= html(rs.getString("crn")) %></td>
                        <td><%= html(rs.getString("student_name")) %></td>
                        <td><%= html(rs.getString("accession_number")) %></td>
                        <td><%= html(rs.getString("book_title")) %></td>
                        <td><%= issueDate != null ? sdf.format(issueDate) : "N/A" %></td>
                        <td><%= dueDate != null ? sdf.format(dueDate) : "N/A" %></td>
                        <td><span class="badge <%= badgeClass %>"><%= html(status) %></span></td>
                    </tr>
                    <%
                            }
                        } catch (Exception e) {
                            loadFailed = true;
                            application.log("AllIssuedBooks: unable to load active issues", e);
                        } finally {
                            try { if (rs != null) rs.close(); } catch (Exception e) {}
                            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
                            try { if (conn != null) conn.close(); } catch (Exception e) {}
                        }
                    %>
                </tbody>
            </table>
            </div>
            <% if (loadFailed) { %>
                <div class="alert alert-danger mt-3" role="alert">Unable to load issued books. Check the Tomcat Console and verify that book_issues exists in lib_mng_db.</div>
            <% } %>
        </div>
    </div>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.5/js/jquery.dataTables.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.5/js/dataTables.bootstrap5.min.js"></script>
    <script>
        function updateThemeIcon() {
            const dark = document.documentElement.getAttribute('data-bs-theme') === 'dark';
            document.getElementById('themeIcon').className = dark ? 'fas fa-sun' : 'fas fa-moon';
            document.getElementById('themeToggle').title = dark ? 'Switch to light mode' : 'Switch to dark mode';
        }
        updateThemeIcon();
        document.getElementById('themeToggle').addEventListener('click', function() {
            const next = document.documentElement.getAttribute('data-bs-theme') === 'dark' ? 'light' : 'dark';
            document.documentElement.setAttribute('data-bs-theme', next);
            localStorage.setItem('theme', next);
            updateThemeIcon();
        });
        $(document).ready(function() {
            $('#allIssuedTable').DataTable({
                "pageLength": 10, "ordering": true, "order": [[0, "desc"]], "language": { "emptyTable": "No currently issued books found." }
            });
        });
    </script>
</body>
</html>