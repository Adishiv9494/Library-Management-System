<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="BackendCode.DatabaseConnection" %>
<%@ page import="java.sql.*" %>
<%
    String studentEmail = (String) session.getAttribute("email");
    if (studentEmail == null || studentEmail.trim().isEmpty()) {
        response.sendRedirect("StudentSignup.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en" data-bs-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="icon" type="image/x-icon" href="logo2.jpg">
    <title>Available Books Library</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.5/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        @import url("https://fonts.googleapis.com/css2?family=Ubuntu:wght@300;400;500;700&display=swap");
        body { font-family: 'Ubuntu', sans-serif; background-color: #f8f9fa; transition: all 0.3s ease; }
        [data-bs-theme="dark"] body { background-color: #1a1a2e; color: #f8f9fa; }
        .card { border-radius: 15px; border: none; box-shadow: 0 5px 15px rgba(0,0,0,0.05); }
        [data-bs-theme="dark"] .card { background-color: #16213e; }
        .back-btn { transition: all 0.3s ease; }
        .back-btn:hover { transform: translateX(-3px); }
        .table-light th { background-color: rgba(28, 200, 138, 0.1); color: #1cc88a; text-transform: uppercase; font-size: 0.8rem; letter-spacing: 0.05em; border-top: none; }
        [data-bs-theme="dark"] .table-light th { background-color: rgba(28, 200, 138, 0.2); }
        .dataTables_wrapper .dataTables_filter input { border-radius: 8px; border: 1px solid #ddd; padding: 5px 10px; }
        [data-bs-theme="dark"] .dataTables_wrapper .dataTables_filter input { background-color: #222; color: #fff; border-color: #444; }
    </style>
</head>
<body>
    <div class="container-fluid py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <button class="btn btn-outline-success back-btn" onclick="window.location.href='StudentDashboard.jsp'">
                <i class="fas fa-arrow-left me-2"></i>Dashboard
            </button>
            <h2 class="mb-0 fw-bold" style="color: #1cc88a;">
                <i class="fas fa-file-tray-full me-2"></i>Available Books
            </h2>
            <button class="btn btn-outline-secondary rounded-circle" onclick="toggleTheme()"><i class="fas fa-moon" id="themeIcon"></i></button>
        </div>

        <div class="card p-4">
            <div class="table-responsive">
                <table id="booksTable" class="table table-hover align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>S.No.</th>
                            <th>Accession No.</th>
                            <th>Book Title</th>
                            <th>Author</th>
                            <th>Publisher</th>
                            <th>Edition</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
<% boolean loadFailed = false; %>
                        <%
                            Connection conn = null;
                            PreparedStatement pstmt = null;
                            ResultSet rs = null;
                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                conn = DatabaseConnection.getConnection();
                                
                                // EXPLICIT FILTER: Only load books that are NOT currently checked out
                                String query = "SELECT b.* FROM booksdata b WHERE NOT EXISTS (SELECT 1 FROM book_issues i WHERE i.accession_number = b.accession_number AND COALESCE(i.status, '') <> 'RETURNED') ORDER BY b.accession_number ASC";
                                pstmt = conn.prepareStatement(query);
                                rs = pstmt.executeQuery();
                                
                                int count = 1;
                                while (rs.next()) {
                        %>
                        <tr>
                            <td class="text-muted fw-bold"><%= count++ %></td>
                            <td><span class="badge bg-secondary fs-6"><%= rs.getInt("accession_number") %></span></td>
                            <td class="fw-bold"><%= rs.getString("book_name") %></td>
                            <td><%= rs.getString("author") %></td>
                            <td><%= rs.getString("publisher") %></td>
                            <td><%= rs.getString("edition") %></td>
                            <td><span class="badge bg-success"><i class="fas fa-check-circle me-1"></i>Available</span></td>
                        </tr>
                        <%
                                }
                            } catch (Exception e) {
                                loadFailed = true;
                                application.log("AvailableBooks.jsp database query failed", e);
                            } finally {
                                try { if (rs != null) rs.close(); } catch (SQLException e) { }
                                try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { }
                                try { if (conn != null) conn.close(); } catch (SQLException e) { }
                            }
                        %>
                    </tbody>
                </table>
                <% if (loadFailed) { %>
                <div class="alert alert-danger" role="alert">Unable to load records. Check the Tomcat Console for the database error.</div>
                <% } %>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.5/js/jquery.dataTables.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.5/js/dataTables.bootstrap5.min.js"></script>
    <script>
        $(document).ready(function() {
            $('#booksTable').DataTable({ "pageLength": 15, "ordering": true, "language": { "emptyTable": "No records available" } });
            
            if (localStorage.getItem('theme') === 'dark') { 
                document.documentElement.setAttribute('data-bs-theme', 'dark'); 
                document.getElementById('themeIcon').classList.replace('fa-moon', 'fa-sun');
            }
        });

        function toggleTheme() {
            const root = document.documentElement;
            const icon = document.getElementById('themeIcon');
            if (root.getAttribute('data-bs-theme') === 'dark') {
                root.setAttribute('data-bs-theme', 'light');
                localStorage.setItem('theme', 'light');
                icon.classList.replace('fa-sun', 'fa-moon');
            } else {
                root.setAttribute('data-bs-theme', 'dark');
                localStorage.setItem('theme', 'dark');
                icon.classList.replace('fa-moon', 'fa-sun');
            }
        }
    </script>
</body>
</html>