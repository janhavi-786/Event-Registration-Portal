<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
  boolean submitted = "POST".equalsIgnoreCase(request.getMethod());
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Contact - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <section class="section">
    <div class="container">
      <h1 class="section-title">Contact Us</h1>

      <% if (submitted) { %>
        <div class="card" style="padding:16px">
          <h3>Message sent</h3>
          <p>Thanks for reaching out. We'll get back to you soon.</p>
        </div>
      <% } %>

      <form class="form" method="post" style="margin-top:16px">
        <div class="row">
          <div>
            <label>Name
              <input required name="name" placeholder="Your name">
            </label>
          </div>
          <div>
            <label>Email
              <input required type="email" name="email" placeholder="you@example.com">
            </label>
          </div>
          <div style="grid-column:1 / -1">
            <label>Subject
              <input required name="subject" placeholder="Subject">
            </label>
          </div>
          <div style="grid-column:1 / -1">
            <label>Message
              <textarea required name="message" rows="4" placeholder="Type your message..."></textarea>
            </label>
          </div>
        </div>
        <button class="btn btn-primary" type="submit">Send Message</button>
      </form>
    </div>
  </section>

  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
