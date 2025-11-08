<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.eventhub.dao.UserDAO,com.eventhub.model.User" %>
<%
  boolean submitted = "POST".equalsIgnoreCase(request.getMethod());
  boolean success = false;
  String error = null;
  if (submitted) {
    String email = request.getParameter("email");
    String pass = request.getParameter("password");
    if (email == null || email.isEmpty() || pass == null || pass.isEmpty()) {
      error = "Please enter email and password.";
    } else {
      try {
        UserDAO dao = new UserDAO();
        User u = dao.authenticate(email, pass);
        if (u != null) {
          session.setAttribute("userId", u.getId());
          session.setAttribute("userName", u.getName());
          session.setAttribute("userEmail", u.getEmail());
          success = true;
        } else {
          error = "Invalid email or password.";
        }
      } catch (Exception ex) {
        error = "Login failed. Please try again.";
      }
    }
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Login - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <section class="section">
    <div class="container">
      <h1 class="section-title">Login</h1>

      <% if (submitted && success) { %>
        <div class="card" style="padding:16px">
          <h3>Welcome back</h3>
          <p>You are now logged in as <strong><%= session.getAttribute("userName") %></strong>.</p>
          <a class="btn btn-primary" href="<%= request.getContextPath() %>/index.jsp">Continue</a>
        </div>
      <% } else { %>
        <% if (error != null) { %>
          <div class="card" style="padding:16px"><p><%= error %></p></div>
        <% } %>
        <form class="form" method="post">
          <div class="row">
            <div>
              <label>Email
                <input required type="email" name="email" placeholder="you@example.com">
              </label>
            </div>
            <div>
              <label>Password
                <input required type="password" name="password" placeholder="••••••••">
              </label>
            </div>
          </div>
          <button class="btn btn-primary" type="submit">Login</button>
          <a class="btn btn-ghost" href="<%= request.getContextPath() %>/signup.jsp">Sign Up</a>
          <a class="btn btn-ghost" href="<%= request.getContextPath() %>/forgot.jsp">Forgot Password?</a>
        </form>
      <% } %>
    </div>
  </section>
</body>
</html>
