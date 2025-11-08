<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.eventhub.config.DB,java.sql.*,java.util.*" %>
<%
  Boolean isAdmin = (Boolean) session.getAttribute("isAdmin");
  if (isAdmin == null || !isAdmin) { response.sendRedirect(request.getContextPath()+"/admin/login.jsp"); return; }
  request.setCharacterEncoding("UTF-8");
  // Load events for filter dropdown
  List<Map<String,Object>> events = new ArrayList<>();
  try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement("SELECT id,title FROM events ORDER BY title ASC")) {
    try (ResultSet rs = ps.executeQuery()) { while (rs.next()) { Map<String,Object> m = new HashMap<>(); m.put("id", rs.getLong(1)); m.put("title", rs.getString(2)); events.add(m);} }
  } catch (Exception ignore) {}
  String eventId = request.getParameter("eventId");
  String export = request.getParameter("export");
  String sql = "SELECT r.reg_code, r.created_at, r.name, r.email, r.mobile, r.college, e.title AS event_title, e.id AS event_id FROM registrations r JOIN events e ON r.event_id=e.id" +
               (eventId!=null && !eventId.isEmpty()? " WHERE e.id=?":"") + " ORDER BY r.created_at DESC";
  List<Map<String,Object>> rows = new ArrayList<>();
  try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
    if (eventId!=null && !eventId.isEmpty()) ps.setLong(1, Long.parseLong(eventId));
    try (ResultSet rs = ps.executeQuery()) {
      while (rs.next()) {
        Map<String,Object> m = new HashMap<>();
        m.put("reg_code", rs.getString("reg_code"));
        m.put("created_at", rs.getTimestamp("created_at"));
        m.put("name", rs.getString("name"));
        m.put("email", rs.getString("email"));
        m.put("mobile", rs.getString("mobile"));
        m.put("college", rs.getString("college"));
        m.put("event_title", rs.getString("event_title"));
        m.put("event_id", rs.getLong("event_id"));
        rows.add(m);
      }
    }
  } catch (Exception ignore) {}
  if ("csv".equalsIgnoreCase(export)) {
    response.setContentType("text/csv;charset=UTF-8");
    response.setHeader("Content-Disposition","attachment; filename=registrations.csv");
    java.io.PrintWriter pw = response.getWriter();
    pw.println("Reg Code,Event,Name,Email,Mobile,College,Created At");
    for (Map<String,Object> r : rows) {
      pw.printf("%s,%s,%s,%s,%s,%s,%s\n",
        r.get("reg_code"),
        ('"'+String.valueOf(r.get("event_title")).replace("\"","'")+'"'),
        ('"'+String.valueOf(r.get("name")).replace("\"","'")+'"'),
        r.get("email"),
        r.get("mobile"),
        ('"'+String.valueOf(r.get("college"))+'"'),
        r.get("created_at")
      );
    }
    pw.flush();
    return;
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Registrations - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>
  <section class="section">
    <div class="container">
      <h1 class="section-title">Registrations</h1>
      <form class="toolbar" method="get" action="registrations.jsp" style="margin-bottom:12px">
        <label>Event
          <select name="eventId">
            <option value="">All</option>
            <% for (Map<String,Object> e : events) { String id = String.valueOf(e.get("id")); %>
              <option value="<%= id %>" <%= id.equals(eventId)?"selected":"" %>><%= e.get("title") %></option>
            <% } %>
          </select>
        </label>
        <button class="btn btn-primary" type="submit">Filter</button>
        <a class="btn btn-ghost" href="<%= request.getContextPath() %>/admin/registrations.jsp<%= (eventId!=null && !eventId.isEmpty())?("?eventId="+eventId):"" %>&export=csv">Export CSV</a>
      </form>
      <div class="card" style="padding:16px">
        <div style="overflow:auto">
          <table style="width:100%;border-collapse:collapse">
            <thead>
              <tr>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Reg ID</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Event</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Name</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Email</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Mobile</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">College</th>
                <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Created</th>
              </tr>
            </thead>
            <tbody>
              <% if (rows != null && !rows.isEmpty()) { for (Map<String,Object> r : rows) { %>
                <tr>
                  <td style="padding:8px"><%= r.get("reg_code") %></td>
                  <td style="padding:8px"><a href="<%= request.getContextPath() %>/event.jsp?id=<%= r.get("event_id") %>"><%= r.get("event_title") %></a></td>
                  <td style="padding:8px"><%= r.get("name") %></td>
                  <td style="padding:8px"><%= r.get("email") %></td>
                  <td style="padding:8px"><%= r.get("mobile") %></td>
                  <td style="padding:8px"><%= r.get("college") %></td>
                  <td style="padding:8px"><%= r.get("created_at") %></td>
                </tr>
              <% } } else { %>
                <tr><td colspan="7" style="padding:8px">No registrations found.</td></tr>
              <% } %>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </section>
  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
