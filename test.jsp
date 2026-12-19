<%@ page contentType="text/html;charset=UTF-8"
    language="java" %>

<!DOCTYPE html>
<html>
<head>
    <title>Library System Test</title>
</head>
<body>

    <h1>Library Management System is Working!</h1>

    <h3>Tomcat JSP Test Successful</h3>

    <p>Context Path:
        <%= request.getContextPath() %>
    </p>

    <p>Server:
        <%= application.getServerInfo() %>
    </p>

</body>
</html>