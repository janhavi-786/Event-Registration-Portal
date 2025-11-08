<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.eventhub.dao.UserDAO" %>
<%
  boolean submitted = "POST".equalsIgnoreCase(request.getMethod());
  boolean success = false;
  String error = null;
  if (submitted) {
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String password = request.getParameter("password");
    String confirm = request.getParameter("confirm");
    if (name == null || name.isEmpty() || email == null || email.isEmpty() || password == null || password.isEmpty()) {
      error = "Please fill all required fields.";
    } else if (!password.equals(confirm)) {
      error = "Passwords do not match.";
    } else {
      try {
        UserDAO dao = new UserDAO();
        long id = dao.create(name, email, password);
        if (id > 0) {
          session.setAttribute("userId", id);
          session.setAttribute("userName", name);
          session.setAttribute("userEmail", email);
          success = true;
        } else {
          error = "Account creation failed. Please try again.";
        }
      } catch (java.sql.SQLIntegrityConstraintViolationException dup) {
        error = "An account with this email already exists.";
      } catch (Exception ex) {
        error = "Account creation failed. Please try again.";
      }
    }
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Sign Up - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <section class="section">
    <div class="container">
      <h1 class="section-title">Create Account</h1>

      <% if (submitted && success) { %>
        <div class="card" style="padding:16px">
          <h3>Account created</h3>
          <p>Welcome, <strong><%= session.getAttribute("userName") %></strong>. You can now register for events.</p>
          <a class="btn btn-primary" href="<%= request.getContextPath() %>/index.jsp">Continue</a>
        </div>
      <% } else { %>
        <% if (error != null) { %>
          <div class="card" style="padding:16px"><p><%= error %></p></div>
        <% } %>
        <form class="form" method="post">
          <div class="row">
            <div>
              <label>Full Name
                <input required name="name" placeholder="Your full name">
              </label>
            </div>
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
            <div>
              <label>Confirm Password
                <input required type="password" name="confirm" placeholder="••••••••">
              </label>
            </div>
          </div>
          <button class="btn btn-primary" type="submit">Create Account</button>
          <a class="btn btn-ghost" href="<%= request.getContextPath() %>/login.jsp">Back to Login</a>
        </form>
      <% } %>
    </div>
  </section>
</body>
</html>
