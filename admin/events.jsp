<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.eventhub.config.DB,java.sql.*,java.util.*" %>
<%
  Boolean isAdmin = (Boolean) session.getAttribute("isAdmin");
  if (isAdmin == null || !isAdmin) { response.sendRedirect(request.getContextPath()+"/admin/login.jsp"); return; }
  request.setCharacterEncoding("UTF-8");
  String action = request.getParameter("action");
  String message = null; String error = null;
  if ("delete".equals(action)) {
    String idStr = request.getParameter("id");
    try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement("DELETE FROM events WHERE id=?")) {
      ps.setLong(1, Long.parseLong(idStr)); ps.executeUpdate(); message = "Event deleted.";
    } catch (Exception e) { error = "Delete failed."; }
  } else if ("create".equals(action) || "update".equals(action)) {
    String idStr = request.getParameter("id");
    String title = request.getParameter("title");
    String category = request.getParameter("category");
    String date = request.getParameter("date");
    String time = request.getParameter("time");
    String venue = request.getParameter("venue");
    String price = request.getParameter("price");
    String description = request.getParameter("description");
    String imageUrl = request.getParameter("imageUrl");
    try (Connection c = DB.getConnection()) {
      if ("update".equals(action)) {
        try (PreparedStatement ps = c.prepareStatement("UPDATE events SET title=?, category=?, description=?, event_date=?, event_time=?, venue=?, price=?, image_url=? WHERE id=?")) {
          ps.setString(1, title);
          ps.setString(2, category);
          ps.setString(3, description);
          ps.setDate(4, java.sql.Date.valueOf(date));
          if (time!=null && !time.isEmpty()) ps.setTime(5, java.sql.Time.valueOf(time+":00")); else ps.setNull(5, java.sql.Types.TIME);
          ps.setString(6, venue);
          if (price!=null && !price.isEmpty()) ps.setBigDecimal(7, new java.math.BigDecimal(price)); else ps.setBigDecimal(7, java.math.BigDecimal.ZERO);
          ps.setString(8, imageUrl);
          ps.setLong(9, Long.parseLong(idStr));
          ps.executeUpdate();
          message = "Event updated.";
        }
      } else {
        try (PreparedStatement ps = c.prepareStatement("INSERT INTO events(title,category,description,event_date,event_time,venue,price,image_url) VALUES(?,?,?,?,?,?,?,?)")) {
          ps.setString(1, title);
          ps.setString(2, category);
          ps.setString(3, description);
          ps.setDate(4, java.sql.Date.valueOf(date));
          if (time!=null && !time.isEmpty()) ps.setTime(5, java.sql.Time.valueOf(time+":00")); else ps.setNull(5, java.sql.Types.TIME);
          ps.setString(6, venue);
          if (price!=null && !price.isEmpty()) ps.setBigDecimal(7, new java.math.BigDecimal(price)); else ps.setBigDecimal(7, java.math.BigDecimal.ZERO);
          ps.setString(8, imageUrl);
          ps.executeUpdate();
          message = "Event created.";
        }
      }
    } catch (Exception e) { error = "Save failed."; }
  }
  String editId = request.getParameter("editId");
  Map<String,Object> edit = null;
  if (editId != null && !editId.isEmpty()) {
    try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement("SELECT id,title,category,description,event_date,event_time,venue,price,image_url FROM events WHERE id=?")) {
      ps.setLong(1, Long.parseLong(editId));
      try (ResultSet rs = ps.executeQuery()) { if (rs.next()) {
        edit = new HashMap<>();
        edit.put("id", rs.getLong("id"));
        edit.put("title", rs.getString("title"));
        edit.put("category", rs.getString("category"));
        edit.put("description", rs.getString("description"));
        edit.put("date", rs.getDate("event_date"));
        edit.put("time", rs.getTime("event_time"));
        edit.put("venue", rs.getString("venue"));
        edit.put("price", rs.getBigDecimal("price"));
        edit.put("imageUrl", rs.getString("image_url"));
      }}
    } catch (Exception ignore) {}
  }
  List<Map<String,Object>> list = new ArrayList<>();
  try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement("SELECT id,title,category,event_date,venue FROM events ORDER BY event_date ASC, event_time ASC")) {
    try (ResultSet rs = ps.executeQuery()) { while (rs.next()) {
      Map<String,Object> m = new HashMap<>();
      m.put("id", rs.getLong("id")); m.put("title", rs.getString("title")); m.put("category", rs.getString("category")); m.put("date", rs.getDate("event_date")); m.put("venue", rs.getString("venue")); list.add(m);
    } }
  } catch (Exception ignore) {}
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Manage Events - EventHub</title>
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
          <h1 class="section-title">Manage Events</h1>

          <% if (message != null) { %>
            <div class="card" style="padding:16px;margin-bottom:16px"><%= message %></div>
          <% } %>
          <% if (error != null) { %>
            <div class="card" style="padding:16px;margin-bottom:16px"><%= error %></div>
          <% } %>

          <form class="form" method="post" action="events.jsp" style="margin-bottom:16px">
            <input type="hidden" name="action" value="<%= (edit!=null?"update":"create") %>">
            <% if (edit != null) { %>
              <input type="hidden" name="id" value="<%= edit.get("id") %>">
            <% } %>
            <div class="row">
              <div>
                <label>Title
                  <input required name="title" value="<%= edit!=null?String.valueOf(edit.get("title")):"" %>">
                </label>
              </div>
              <div>
                <label>Category
                  <select name="category" required>
                    <option <%= (edit!=null && "Workshop".equals(String.valueOf(edit.get("category"))))?"selected":"" %>>Workshop</option>
                    <option <%= (edit!=null && "Seminar".equals(String.valueOf(edit.get("category"))))?"selected":"" %>>Seminar</option>
                    <option <%= (edit!=null && "Competition".equals(String.valueOf(edit.get("category"))))?"selected":"" %>>Competition</option>
                  </select>
                </label>
              </div>
              <div>
                <label>Date
                  <input type="date" name="date" required value="<%= edit!=null && edit.get("date")!=null? String.valueOf(((java.sql.Date)edit.get("date")).toLocalDate()):"" %>">
                </label>
              </div>
              <div>
                <label>Time
                  <input type="time" name="time" value="<%= edit!=null && edit.get("time")!=null? String.valueOf(((java.sql.Time)edit.get("time")).toLocalTime()).substring(0,5):"" %>">
                </label>
              </div>
              <div>
                <label>Venue
                  <input name="venue" value="<%= edit!=null?String.valueOf(edit.get("venue")):"" %>">
                </label>
              </div>
              <div>
                <label>Price
                  <input type="number" step="0.01" name="price" value="<%= edit!=null && edit.get("price")!=null? edit.get("price"): "0" %>">
                </label>
              </div>
              <div style="grid-column:1 / -1">
                <label>Description
                  <textarea name="description" rows="3"><%= edit!=null?String.valueOf(edit.get("description")):"" %></textarea>
                </label>
              </div>
              <div style="grid-column:1 / -1">
                <label>Image URL
                  <input name="imageUrl" placeholder="https://..." value="<%= edit!=null && edit.get("imageUrl")!=null? String.valueOf(edit.get("imageUrl")) : "" %>">
                </label>
              </div>
            </div>
            <button class="btn btn-primary" type="submit"><%= edit!=null?"Update Event":"Add Event" %></button>
            <% if (edit != null) { %>
              <a class="btn btn-ghost" href="<%= request.getContextPath() %>/admin/events.jsp">Cancel Edit</a>
            <% } %>
          </form>

          <div class="card" style="padding:16px">
            <h3 style="margin-top:0">Events</h3>
            <div style="overflow:auto">
              <table style="width:100%;border-collapse:collapse">
                <thead>
                  <tr>
                    <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Title</th>
                    <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Category</th>
                    <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Date</th>
                    <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Venue</th>
                    <th style="text-align:left;border-bottom:1px solid #eee;padding:8px">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  <% if (list != null && !list.isEmpty()) { for (Map<String,Object> e : list) { %>
                    <tr>
                      <td style="padding:8px"><%= e.get("title") %></td>
                      <td style="padding:8px"><%= e.get("category") %></td>
                      <td style="padding:8px"><%= e.get("date") %></td>
                      <td style="padding:8px"><%= e.get("venue") %></td>
                      <td style="padding:8px">
                        <a href="<%= request.getContextPath() %>/admin/events.jsp?editId=<%= e.get("id") %>">Edit</a> •
                        <a href="<%= request.getContextPath() %>/admin/events.jsp?action=delete&id=<%= e.get("id") %>" onclick="return confirm('Delete this event?');">Delete</a>
                      </td>
                    </tr>
                  <% } } else { %>
                    <tr><td colspan="5" style="padding:8px">No events.</td></tr>
                  <% } %>
                </tbody>
              </table>
            </div>
          </div>
        </main>
      </div>
    </div>
  </section>

  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
