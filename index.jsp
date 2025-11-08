<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.eventhub.dao.EventDAO,com.eventhub.model.Event" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Home - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <section class="hero">
    <div class="container hero-wrap">
      <div>
        <h1>Register for Exciting Events Easily and Quickly!</h1>
        <p>Discover workshops, seminars, and competitions happening around you.</p>
        <a class="btn btn-primary" href="<%= request.getContextPath() %>/events.jsp">View Events</a>
        <a class="btn btn-ghost" href="<%= request.getContextPath() %>/register.jsp">Register Now</a>
      </div>
      <div class="hero-card">
        <h3 class="section-title">Upcoming Highlights</h3>
        <div style="display:grid;gap:10px">
          <div style="display:flex;justify-content:space-between"><span>Tech Workshop</span><span>Oct 31</span></div>
          <div style="display:flex;justify-content:space-between"><span>Design Sprint</span><span>Nov 04</span></div>
          <div style="display:flex;justify-content:space-between"><span>Startup Pitch</span><span>Nov 12</span></div>
        </div>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <h2 class="section-title">Upcoming Events</h2>
      <div class="grid grid-3">
        <% 
          List<Event> events = java.util.Collections.emptyList();
          try {
            EventDAO dao = new EventDAO();
            // Get top 3 upcoming events
            events = dao.list(null, null, null);
            if (events.size() > 3) events = events.subList(0, 3);
          } catch (Exception e) { }
        %>
        <% if (events != null && !events.isEmpty()) { for (Event e : events) { %>
          <div class="card">
            <img src="<%= e.getImageUrl() != null ? e.getImageUrl() : ("https://picsum.photos/seed/ev"+e.getId()+"/800/400") %>" alt="">
            <div class="card-body">
              <span class="badge"><%= e.getCategory() %></span>
              <h3><%= e.getTitle() %></h3>
              <div class="meta"><%= e.getEventDate() %><% if (e.getEventTime()!=null) { %> • <%= e.getEventTime() %><% } %> • <%= e.getVenue() %></div>
              <div class="actions">
                <a class="btn btn-ghost" href="<%= request.getContextPath() %>/event.jsp?id=<%= e.getId() %>">Know More</a>
                <a class="btn btn-primary" href="<%= request.getContextPath() %>/register.jsp?eventId=<%= e.getId() %>">Register</a>
              </div>
            </div>
          </div>
        <% } } else { %>
          <div class="card" style="grid-column:1 / -1;padding:16px">No events found.</div>
        <% } %>
      </div>
      <div style="margin-top:16px">
        <a class="btn btn-ghost" href="<%= request.getContextPath() %>/events.jsp">Browse all events</a>
      </div>
    </div>
  </section>

  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
