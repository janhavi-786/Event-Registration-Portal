<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.eventhub.dao.EventDAO,com.eventhub.model.Event,com.eventhub.dao.RegistrationDAO" %>
<%
  boolean submitted = "POST".equalsIgnoreCase(request.getMethod());
  String regCode = null;
  String error = null;
  List<Event> events = java.util.Collections.emptyList();
  try { events = new EventDAO().list(null, null, null); } catch (Exception ignore) {}
  if (submitted) {
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String mobile = request.getParameter("mobile");
    String college = request.getParameter("college");
    String notes = request.getParameter("notes");
    String eventIdStr = request.getParameter("eventId");
    Long userId = null;
    Object uidObj = session.getAttribute("userId");
    if (uidObj instanceof Long) userId = (Long) uidObj; else if (uidObj instanceof Integer) userId = ((Integer)uidObj).longValue();
    try {
      long eventId = Long.parseLong(eventIdStr);
      RegistrationDAO dao = new RegistrationDAO();
      regCode = dao.create(eventId, userId, name, email, mobile, college, notes);
      request.setAttribute("regCode", regCode);
    } catch (Exception ex) {
      error = "Registration failed. Please try again.";
    }
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Register - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <section class="section">
    <div class="container">
      <h1 class="section-title">Event Registration</h1>

      <% if (submitted && request.getAttribute("regCode") != null) { %>
        <div class="card" style="padding:16px">
          <h3>Registration Successful</h3>
          <p>Your Registration ID: <strong><%= request.getAttribute("regCode") %></strong></p>
          <p>A confirmation will be sent to your email. Keep this ID for future reference.</p>
          <div class="actions">
            <a class="btn btn-ghost" href="<%= request.getContextPath() %>/events.jsp">Browse More Events</a>
            <a class="btn btn-primary" href="<%= request.getContextPath() %>/index.jsp">Go Home</a>
          </div>
        </div>
      <% } %>

      <% if (error != null) { %>
        <div class="card" style="padding:16px"><p><%= error %></p></div>
      <% } %>

      <form class="form" method="post" action="register.jsp" style="margin-top:16px">
        <div class="row">
          <div>
            <label>Full Name
              <input required name="name" placeholder="Your full name" value="<%= session.getAttribute("userName")!=null?session.getAttribute("userName"):"" %>">
            </label>
          </div>
          <div>
            <label>Email
              <input required type="email" name="email" placeholder="you@example.com" value="<%= session.getAttribute("userEmail")!=null?session.getAttribute("userEmail"):"" %>">
            </label>
          </div>
          <div>
            <label>Mobile
              <input required name="mobile" placeholder="10-digit mobile">
            </label>
          </div>
          <div>
            <label>College/Organization
              <input name="college" placeholder="Your college / organization">
            </label>
          </div>
          <div>
            <label>Event
              <select required name="eventId">
                <option value="">Select an event</option>
                <%
                  String sel = request.getParameter("eventId");
                  if (events != null) {
                    for (Event e : events) {
                %>
                  <option value="<%= e.getId() %>" <%= (sel != null && sel.equals(String.valueOf(e.getId())))?"selected":"" %>><%= e.getTitle() %></option>
                <%
                    }
                  }
                %>
              </select>
            </label>
          </div>
          <div>
            <label>Notes (optional)
              <input name="notes" placeholder="Any specific needs/questions">
            </label>
          </div>
        </div>
        <button class="btn btn-primary" type="submit">Submit Registration</button>
      </form>
    </div>
  </section>

  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
