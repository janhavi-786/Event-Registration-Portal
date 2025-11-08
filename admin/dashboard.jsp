<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.eventhub.config.DB,java.sql.*,java.util.*" %>
<%
  Boolean isAdmin = (Boolean) session.getAttribute("isAdmin");
  if (isAdmin == null || !isAdmin) {
    response.sendRedirect(request.getContextPath() + "/admin/login.jsp");
    return;
  }
  long eventsCount = 0, regsCount = 0, usersCount = 0, upcomingCount = 0;
  List<Map<String,Object>> upcoming = new ArrayList<>();
  try (Connection c = DB.getConnection()) {
    try (Statement st = c.createStatement()) {
      try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM events")) { if (rs.next()) eventsCount = rs.getLong(1); }
      try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM registrations")) { if (rs.next()) regsCount = rs.getLong(1); }
      try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM users")) { if (rs.next()) usersCount = rs.getLong(1); }
      try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM events WHERE event_date >= CURDATE()")) { if (rs.next()) upcomingCount = rs.getLong(1); }
    }
    try (PreparedStatement ps = c.prepareStatement("SELECT id,title,event_date FROM events WHERE event_date >= CURDATE() ORDER BY event_date ASC LIMIT 5")) {
      try (ResultSet rs = ps.executeQuery()) {
        while (rs.next()) { Map<String,Object> m = new HashMap<>(); m.put("id", rs.getLong(1)); m.put("title", rs.getString(2)); m.put("date", rs.getDate(3)); upcoming.add(m);} }
    }
  } catch (Exception ignore) {}
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Admin Dashboard - EventHub</title>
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
            <a href="<%= request.getContextPath() %>/logout.jsp">Logout</a>
          </div>
        </aside>
        <main>
          <h1 class="section-title">Dashboard</h1>
          <div class="grid grid-3">
            <div class="card" style="padding:16px">
              <div class="meta">Total Events</div>
              <h2 style="margin:8px 0 0"><%= eventsCount %></h2>
            </div>
            <div class="card" style="padding:16px">
              <div class="meta">Total Registrations</div>
              <h2 style="margin:8px 0 0"><%= regsCount %></h2>
            </div>
            <div class="card" style="padding:16px">
              <div class="meta">Total Users</div>
              <h2 style="margin:8px 0 0"><%= usersCount %></h2>
            </div>
            <div class="card" style="padding:16px">
              <div class="meta">Upcoming Events</div>
              <h2 style="margin:8px 0 0"><%= upcomingCount %></h2>
            </div>
          </div>

          <div class="card" style="padding:16px;margin-top:16px">
            <h3 style="margin-top:0">Upcoming</h3>
            <div style="display:grid;gap:8px">
              <% if (!upcoming.isEmpty()) { for (Map<String,Object> e : upcoming) { %>
                <div style="display:flex;justify-content:space-between">
                  <a href="<%= request.getContextPath() %>/event.jsp?id=<%= e.get("id") %>"><%= e.get("title") %></a>
                  <span><%= e.get("date") %></span>
                </div>
              <% } } else { %>
                <div>No upcoming events.</div>
              <% } %>
            </div>
          </div>
        </main>
      </div>
    </div>
  </section>

  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
