<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.eventhub.config.DB,java.sql.*,java.util.*" %>
<%
  Object uidObj = session.getAttribute("userId");
  if (uidObj == null) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
  long userId = (uidObj instanceof Long)?(Long)uidObj: (uidObj instanceof Integer? ((Integer)uidObj).longValue(): 0L);
  List<Map<String,Object>> rows = new ArrayList<>();
  try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement(
      "SELECT r.reg_code, r.created_at, e.id AS event_id, e.title, e.event_date, e.event_time, e.venue " +
      "FROM registrations r JOIN events e ON r.event_id = e.id WHERE r.user_id=? ORDER BY r.created_at DESC")) {
    ps.setLong(1, userId);
    try (ResultSet rs = ps.executeQuery()) {
      while (rs.next()) {
        Map<String,Object> m = new HashMap<>();
        m.put("reg_code", rs.getString("reg_code"));
        m.put("created_at", rs.getTimestamp("created_at"));
        m.put("event_id", rs.getLong("event_id"));
        m.put("title", rs.getString("title"));
        m.put("event_date", rs.getDate("event_date"));
        m.put("event_time", rs.getTime("event_time"));
        m.put("venue", rs.getString("venue"));
        rows.add(m);
      }
    }
  } catch (Exception ignore) {}
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>My Registrations - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>
  <section class="section">
    <div class="container">
      <h1 class="section-title">My Registered Events</h1>
      <div class="card" style="padding:16px">
        <div style="overflow:auto">
          <table style="width:100%;border-collapse:collapse">
            <thead>
              <tr>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Reg ID</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Event</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Date</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Venue</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Status</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Actions</th>
              </tr>
            </thead>
            <tbody>
              <%
                java.time.LocalDate today = java.time.LocalDate.now();
                for (Map<String,Object> r : rows) {
                  java.sql.Date d = (java.sql.Date) r.get("event_date");
                  String status = (d != null && d.toLocalDate().isBefore(today)) ? "Completed" : "Upcoming";
              %>
                <tr>
                  <td style="padding:8px"><%= r.get("reg_code") %></td>
                  <td style="padding:8px"><a href="<%= request.getContextPath() %>/event.jsp?id=<%= r.get("event_id") %>"><%= r.get("title") %></a></td>
                  <td style="padding:8px"><%= r.get("event_date") %><% if (r.get("event_time") != null) { %> • <%= r.get("event_time") %><% } %></td>
                  <td style="padding:8px"><%= r.get("venue") %></td>
                  <td style="padding:8px"><%= status %></td>
                  <td style="padding:8px">
                    <% if ("Completed".equals(status)) { %>
                      <a href="<%= request.getContextPath() %>/feedback.jsp?eventId=<%= r.get("event_id") %>&regCode=<%= r.get("reg_code") %>">Give Feedback</a>
                    <% } else { %>
                      —
                    <% } %>
                  </td>
                </tr>
              <%
                }
                if (rows.isEmpty()) {
              %>
                <tr><td colspan="6" style="padding:8px">No registrations yet.</td></tr>
              <%
                }
              %>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </section>
  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
