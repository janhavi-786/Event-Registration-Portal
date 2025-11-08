<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.eventhub.dao.EventDAO,com.eventhub.model.Event" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Events - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <section class="section">
    <div class="container">
      <h1 class="section-title">Events</h1>
      <%
        String q = request.getParameter("q");
        String category = request.getParameter("category");
        String date = request.getParameter("date");
        List<Event> events = java.util.Collections.emptyList();
        try {
          EventDAO dao = new EventDAO();
          events = dao.list(q, category, date);
        } catch (Exception e) { }
      %>

      <form class="toolbar" action="events.jsp" method="get">
        <div class="searchbar">
          <input type="text" name="q" value="<%= request.getParameter("q") != null ? request.getParameter("q") : "" %>" placeholder="Search by name...">
          <select name="category">
            <option value="">All categories</option>
            <option <%= "Workshop".equals(request.getParameter("category"))?"selected":"" %>>Workshop</option>
            <option <%= "Seminar".equals(request.getParameter("category"))?"selected":"" %>>Seminar</option>
            <option <%= "Competition".equals(request.getParameter("category"))?"selected":"" %>>Competition</option>
          </select>
          <input type="date" name="date" value="<%= request.getParameter("date")!=null?request.getParameter("date"):"" %>">
        </div>
        <button class="btn btn-primary" type="submit">Search</button>
      </form>

      <div class="grid grid-3">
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

    </div>
  </section>

  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
