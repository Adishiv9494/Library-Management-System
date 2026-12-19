<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="BackendCode.DatabaseConnection" %>
<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<%
    String studentEmail = (String) session.getAttribute("email");
    String rollNo = (String) session.getAttribute("crn"); 
    if (studentEmail == null || studentEmail.trim().isEmpty() || rollNo == null) {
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
    <title>My Issued Books</title>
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
        .table-light th { background-color: rgba(78, 115, 223, 0.1); color: #4e73df; text-transform: uppercase; font-size: 0.8rem; letter-spacing: 0.05em; border-top: none; }
        [data-bs-theme="dark"] .table-light th { background-color: rgba(78, 115, 223, 0.2); }
    </style>
</head>
<body>
    <div class="container-fluid py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <button class="btn btn-outline-primary back-btn" onclick="window.location.href='StudentDashboard.jsp'">
                <i class="fas fa-arrow-left me-2"></i>Dashboard
            </button>
            <h2 class="mb-0 fw-bold" style="color: #4e73df;">
                <i class="fas fa-book-reader me-2"></i>My Issued Books
            </h2>
            <button class="btn btn-outline-secondary rounded-circle" onclick="toggleTheme()"><i class="fas fa-moon" id="themeIcon"></i></button>
        </div>

        <div class="card p-4">
            <div class="table-responsive">
                <table id="issuedTable" class="table table-hover align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>S.No.</th>
                            <th>Accession No.</th>
                            <th>Book Title</th>
                            <th>Author</th>
                            <th>Issue Date</th>
                            <th>Due Date</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            boolean issuedBooksLoadFailed = false;
                            Connection conn = null;
                            PreparedStatement pstmt = null;
                            ResultSet rs = null;
                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                conn = DatabaseConnection.getConnection();
                                
                                // STRICT FILTER: Pull all books tied to this CRN that have not been returned
                                String query = "SELECT accession_number, book_title, author, issue_date, due_date FROM book_issues WHERE crn = ? AND status != 'RETURNED' ORDER BY due_date ASC";
                                pstmt = conn.prepareStatement(query);
                                pstmt.setString(1, rollNo);
                                rs = pstmt.executeQuery();
                                
                                SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");
                                java.time.LocalDate today = java.time.LocalDate.now();
                                int count = 1;
                                
                                while (rs.next()) {
                                    Date issueDate = rs.getDate("issue_date");
                                    Date dueDate = rs.getDate("due_date");
                                    
                                    // Just mark overdue dates in red, but don't show the fine amount
                                    boolean isOverdue = (dueDate != null && dueDate.toLocalDate().isBefore(today));
                        %>
                        <tr>
                            <td class="text-muted fw-bold"><%= count++ %></td>
                            <td><span class="badge bg-secondary fs-6"><%= rs.getInt("accession_number") %></span></td>
                            <td class="fw-bold"><%= rs.getString("book_title") %></td>
                            <td><%= rs.getString("author") %></td>
                            <td><%= issueDate != null ? sdf.format(issueDate) : "N/A" %></td>
                            <td class="<%= isOverdue ? "text-danger fw-bold" : "" %>"><%= dueDate != null ? sdf.format(dueDate) : "N/A" %></td>
                        </tr>
                        <%
                                }
                            } catch (Exception e) {
                                issuedBooksLoadFailed = true;
                                application.log("StudentIssuedBooks: unable to load issued books", e);
                            } finally {
                                try { if (rs != null) rs.close(); } catch (SQLException e) { }
                                try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { }
                                try { if (conn != null) conn.close(); } catch (SQLException e) { }
                            }
                        %>
                    </tbody>
                </table>
                <% if (issuedBooksLoadFailed) { %>
                <div class="alert alert-danger mt-3" role="alert">Unable to load issued books. Please check the server console.</div>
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
            $('#issuedTable').DataTable({ "pageLength": 10, "ordering": true, "responsive": true, "language": { "emptyTable": "<%= issuedBooksLoadFailed ? "Issued books could not be loaded." : "No issued books found." %>" } });
            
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