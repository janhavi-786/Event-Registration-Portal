<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
  boolean submitted = "POST".equalsIgnoreCase(request.getMethod());
  String error = null;
  if (submitted) {
    String email = request.getParameter("email");
    String password = request.getParameter("password");
    if (email != null) email = email.trim().toLowerCase();
    if (password != null) password = password.trim();
    if ("admin@example.com".equals(email) && "admin123".equals(password)) {
      session.setAttribute("isAdmin", true);
      response.sendRedirect(request.getContextPath() + "/admin/dashboard.jsp");
      return;
    } else {
      error = "Invalid admin credentials.";
    }
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Admin Login - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <section class="section">
    <div class="container">
      <h1 class="section-title">Admin Login</h1>
      <% if (error != null) { %>
        <div class="card" style="padding:16px"><p><%= error %></p></div>
      <% } %>
      <form class="form" method="post">
        <div class="row">
          <div>
            <label>Email
              <input required type="email" name="email" placeholder="admin@example.com">
            </label>
          </div>
          <div>
            <label>Password
              <input required type="password" name="password" placeholder="••••••••">
            </label>
          </div>
        </div>
        <button class="btn btn-primary" type="submit">Login</button>
      </form>
    </div>
  </section>

  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
