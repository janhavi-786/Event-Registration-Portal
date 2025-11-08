<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.eventhub.config.DB,java.sql.*,java.util.*" %>
<%
  Boolean isAdmin = (Boolean) session.getAttribute("isAdmin");
  if (isAdmin == null || !isAdmin) { response.sendRedirect(request.getContextPath()+"/admin/login.jsp"); return; }
  request.setCharacterEncoding("UTF-8");
  List<Map<String,Object>> events = new ArrayList<>();
  try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement("SELECT id,title FROM events ORDER BY title ASC")) {
    try (ResultSet rs = ps.executeQuery()) { while (rs.next()) { Map<String,Object> m = new HashMap<>(); m.put("id", rs.getLong(1)); m.put("title", rs.getString(2)); events.add(m);} }
  } catch (Exception ignore) {}
  String eventId = request.getParameter("eventId");
  String subject = request.getParameter("subject");
  String body = request.getParameter("body");
  boolean submitted = "POST".equalsIgnoreCase(request.getMethod());
  List<String> recipients = new ArrayList<>();
  String msg = null, err = null;
  if (submitted) {
    if (eventId == null || eventId.isEmpty() || subject == null || subject.isEmpty() || body == null || body.isEmpty()) {
      err = "Please fill all fields.";
    } else {
      try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement("SELECT DISTINCT email FROM registrations WHERE event_id=? AND email IS NOT NULL AND email<>''")) {
        ps.setLong(1, Long.parseLong(eventId));
        try (ResultSet rs = ps.executeQuery()) { while (rs.next()) recipients.add(rs.getString(1)); }
      } catch (Exception e) { err = "Failed to load recipients."; }
      if (err == null) {
        msg = "Prepared to send to "+recipients.size()+" recipients.";
      }
    }
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Notify Participants - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>
  <section class="section">
    <div class="container">
      <div class="grid" style="grid-template-columns:240px 1fr;gap:16px">
        <aside class="card" style="padding:16px">
          <h3 style="margin-top:0">Admin Panel</h3>
          <div style="display:grid;gap:8px">
            <a href="<%= request.getContextPath() %>/admin/dashboard.jsp">Dashboard</a>
            <a href="<%= request.getContextPath() %>/admin/events.jsp">Manage Events</a>
            <a href="<%= request.getContextPath() %>/admin/registrations.jsp">View Registrations</a>
            <a href="<%= request.getContextPath() %>/admin/notify.jsp">Notify Participants</a>
            <a href="<%= request.getContextPath() %>/logout.jsp">Logout</a>
          </div>
        </aside>
        <main>
          <h1 class="section-title">Notify Participants</h1>
          <% if (msg != null) { %><div class="card" style="padding:16px"><%= msg %></div><% } %>
          <% if (err != null) { %><div class="card" style="padding:16px"><%= err %></div><% } %>
          <form class="form" method="post" action="notify.jsp" style="margin-bottom:16px">
            <div class="row">
              <div>
                <label>Event
                  <select required name="eventId">
                    <option value="">Select an event</option>
                    <% for (Map<String,Object> e : events) { String id = String.valueOf(e.get("id")); %>
                      <option value="<%= id %>" <%= id.equals(eventId)?"selected":"" %>><%= e.get("title") %></option>
                    <% } %>
                  </select>
                </label>
              </div>
              <div style="grid-column:1 / -1">
                <label>Subject
                  <input required name="subject" value="<%= subject!=null?subject:"" %>">
                </label>
              </div>
              <div style="grid-column:1 / -1">
                <label>Message
                  <textarea required name="body" rows="5"><%= body!=null?body:"" %></textarea>
                </label>
              </div>
            </div>
            <button class="btn btn-primary" type="submit">Prepare Send</button>
          </form>
          <% if (submitted && err == null) { %>
            <div class="card" style="padding:16px">
              <h3 style="margin-top:0">Recipients</h3>
              <ul>
                <% for (String r : recipients) { %>
                  <li><%= r %></li>
                <% } %>
              </ul>
            </div>
          <% } %>
        </main>
      </div>
    </div>
  </section>
  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
