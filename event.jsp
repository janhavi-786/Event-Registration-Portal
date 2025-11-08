<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.eventhub.dao.EventDAO,com.eventhub.model.Event" %>
<%
  String idStr = request.getParameter("id");
  Event ev = null;
  if (idStr != null && !idStr.isEmpty()) {
    try { ev = new EventDAO().get(Long.parseLong(idStr)); } catch (Exception ignore) {}
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Event Details - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <section class="section">
    <div class="container">
      <h1 class="section-title">Event Details</h1>
      <% if (ev == null) { %>
        <div class="card" style="padding:16px">Event not found.</div>
      <% } else { %>
        <div class="card" style="overflow:hidden">
          <img src="<%= ev.getImageUrl() != null ? ev.getImageUrl() : ("https://picsum.photos/seed/evd"+ev.getId()+"/1200/500") %>" alt="">
          <div class="card-body">
            <span class="badge"><%= ev.getCategory() %></span>
            <h3><%= ev.getTitle() %></h3>
            <div class="meta">Date: <%= ev.getEventDate() %><% if (ev.getEventTime()!=null) { %>, <%= ev.getEventTime() %><% } %> • Venue: <%= ev.getVenue() %></div>
            <p style="margin:12px 0"><%= ev.getDescription() %></p>
            <div class="actions">
              <a class="btn btn-primary" href="<%= request.getContextPath() %>/register.jsp?eventId=<%= ev.getId() %>">Register</a>
              <a class="btn btn-ghost" href="<%= request.getContextPath() %>/events.jsp">Back to Events</a>
            </div>
          </div>
        </div>
      <% } %>
    </div>
  </section>

  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
