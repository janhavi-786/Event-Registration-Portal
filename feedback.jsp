<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.eventhub.config.DB,java.sql.*,java.util.*" %>
<%
  Object uidObj = session.getAttribute("userId");
  if (uidObj == null) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
  long userId = (uidObj instanceof Long)?(Long)uidObj: (uidObj instanceof Integer? ((Integer)uidObj).longValue(): 0L);
  request.setCharacterEncoding("UTF-8");
  String regCode = request.getParameter("regCode");
  String eventId = request.getParameter("eventId");
  boolean submitted = "POST".equalsIgnoreCase(request.getMethod());
  String msg = null, err = null;
  Map<String,Object> reg = null;
  if (regCode != null && !regCode.isEmpty()) {
    try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement(
      "SELECT r.reg_code, r.event_id, e.title FROM registrations r JOIN events e ON r.event_id=e.id WHERE r.reg_code=? AND (r.user_id IS NULL OR r.user_id=?)")) {
      ps.setString(1, regCode); ps.setLong(2, userId);
      try (ResultSet rs = ps.executeQuery()) { if (rs.next()) { reg = new HashMap<>(); reg.put("reg_code", rs.getString(1)); reg.put("event_id", rs.getLong(2)); reg.put("title", rs.getString(3)); } }
    } catch (Exception ignore) {}
  }
  if (submitted) {
    String ratingStr = request.getParameter("rating");
    String comments = request.getParameter("comments");
    if (reg == null) { err = "Invalid registration code."; }
    else {
      try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement(
        "INSERT INTO feedback(reg_code,event_id,user_id,rating,comments) VALUES(?,?,?,?,?)")) {
        ps.setString(1, String.valueOf(reg.get("reg_code")));
        ps.setLong(2, (Long)reg.get("event_id"));
        ps.setLong(3, userId);
        if (ratingStr!=null && !ratingStr.isEmpty()) ps.setInt(4, Integer.parseInt(ratingStr)); else ps.setNull(4, java.sql.Types.INTEGER);
        ps.setString(5, comments);
        ps.executeUpdate();
        msg = "Feedback submitted. Thank you!";
      } catch (java.sql.SQLIntegrityConstraintViolationException dup) { err = "Feedback already submitted for this registration."; }
      catch (Exception e) { err = "Failed to submit feedback."; }
    }
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Feedback - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>
  <section class="section">
    <div class="container">
      <h1 class="section-title">Submit Feedback</h1>
      <% if (msg != null) { %><div class="card" style="padding:16px"><%= msg %></div><% } %>
      <% if (err != null) { %><div class="card" style="padding:16px"><%= err %></div><% } %>
      <div class="card" style="padding:16px">
        <form class="form" method="post" action="feedback.jsp">
          <div class="row">
            <div>
              <label>Registration Code
                <input required name="regCode" value="<%= regCode!=null?regCode:(reg!=null?reg.get("reg_code"):"") %>" placeholder="e.g., REGABC1234">
              </label>
            </div>
            <div>
              <label>Rating
                <select name="rating">
                  <option value="">Select</option>
                  <option>1</option>
                  <option>2</option>
                  <option>3</option>
                  <option>4</option>
                  <option>5</option>
                </select>
              </label>
            </div>
          </div>
          <label>Comments
            <textarea name="comments" rows="4" placeholder="Share your experience..."></textarea>
          </label>
          <button class="btn btn-primary" type="submit">Submit</button>
        </form>
      </div>
    </div>
  </section>
  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
