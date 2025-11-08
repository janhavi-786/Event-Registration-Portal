<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
  boolean submitted = "POST".equalsIgnoreCase(request.getMethod());
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Forgot Password - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <section class="section">
    <div class="container">
      <h1 class="section-title">Forgot Password</h1>

      <% if (submitted) { %>
        <div class="card" style="padding:16px">
          <p>If an account exists for <strong><%= request.getParameter("email") %></strong>, a reset link has been sent.</p>
          <a class="btn btn-primary" href="<%= request.getContextPath() %>/login.jsp">Back to Login</a>
        </div>
      <% } else { %>
        <form class="form" method="post">
          <label>Email
            <input required type="email" name="email" placeholder="you@example.com">
          </label>
          <button class="btn btn-primary" type="submit">Send Reset Link</button>
        </form>
      <% } %>
    </div>
  </section>

  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
