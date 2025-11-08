<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.eventhub.config.DB,java.sql.*,java.security.MessageDigest" %>
<%
  Object uidObj = session.getAttribute("userId");
  if (uidObj == null) { response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
  long userId = (uidObj instanceof Long)?(Long)uidObj: (uidObj instanceof Integer? ((Integer)uidObj).longValue(): 0L);
  request.setCharacterEncoding("UTF-8");
  String pmsg = null, perr = null;
  String action = request.getParameter("action");
  String name = null; String email = null;
  try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement("SELECT name,email FROM users WHERE id=?")) {
    ps.setLong(1, userId);
    try (ResultSet rs = ps.executeQuery()) { if (rs.next()) { name = rs.getString(1); email = rs.getString(2);} }
  } catch (Exception ignore) {}
  if ("update-profile".equals(action)) {
    String newName = request.getParameter("name");
    if (newName == null || newName.isEmpty()) { perr = "Name is required."; }
    else {
      try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement("UPDATE users SET name=? WHERE id=?")) {
        ps.setString(1, newName); ps.setLong(2, userId); ps.executeUpdate(); pmsg = "Profile updated."; name = newName; session.setAttribute("userName", newName);
      } catch (Exception e) { perr = "Update failed."; }
    }
  } else if ("change-password".equals(action)) {
    String current = request.getParameter("currentPassword");
    String npass = request.getParameter("newPassword");
    String confirm = request.getParameter("confirm");
    if (current==null||npass==null||confirm==null||current.isEmpty()||npass.isEmpty()||confirm.isEmpty()) perr = "Fill all password fields.";
    else if (!npass.equals(confirm)) perr = "New passwords do not match.";
    else {
      String curHash = null;
      try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement("SELECT password_hash FROM users WHERE id=?")) {
        ps.setLong(1, userId); try (ResultSet rs = ps.executeQuery()) { if (rs.next()) curHash = rs.getString(1); }
      } catch (Exception ignore) {}
      String calcCur = null;
      try { MessageDigest md = MessageDigest.getInstance("SHA-256"); byte[] digest = md.digest(current.getBytes("UTF-8"));
        StringBuilder sb = new StringBuilder(); for (byte b: digest) sb.append(String.format("%02x", b)); calcCur = sb.toString(); } catch (Exception ex) {}
      if (curHash == null || !curHash.equals(calcCur)) { perr = "Current password is incorrect."; }
      else {
        String newHash = null;
        try { MessageDigest md = MessageDigest.getInstance("SHA-256"); byte[] digest = md.digest(npass.getBytes("UTF-8"));
          StringBuilder sb = new StringBuilder(); for (byte b: digest) sb.append(String.format("%02x", b)); newHash = sb.toString(); } catch (Exception ex) {}
        if (newHash == null) { perr = "Password change failed."; }
        else {
          try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement("UPDATE users SET password_hash=? WHERE id=?")) {
            ps.setString(1, newHash); ps.setLong(2, userId); ps.executeUpdate(); pmsg = "Password changed.";
          } catch (Exception e) { perr = "Password change failed."; }
        }
      }
    }
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <%@ include file="/WEB-INF/jspf/head.jspf" %>
  <title>Profile - EventHub</title>
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>
  <section class="section">
    <div class="container">
      <h1 class="section-title">My Profile</h1>
      <% if (pmsg != null) { %><div class="card" style="padding:16px"><%= pmsg %></div><% } %>
      <% if (perr != null) { %><div class="card" style="padding:16px"><%= perr %></div><% } %>
      <div class="grid" style="grid-template-columns:1fr 1fr;gap:16px">
        <div class="card" style="padding:16px">
          <h3 style="margin-top:0">Update Profile</h3>
          <form class="form" method="post" action="profile.jsp">
            <input type="hidden" name="action" value="update-profile">
            <label>Full Name
              <input required name="name" value="<%= name!=null?name:"" %>">
            </label>
            <label>Email
              <input disabled value="<%= email!=null?email:"" %>">
            </label>
            <button class="btn btn-primary" type="submit">Save</button>
          </form>
        </div>
        <div class="card" style="padding:16px">
          <h3 style="margin-top:0">Change Password</h3>
          <form class="form" method="post" action="profile.jsp">
            <input type="hidden" name="action" value="change-password">
            <label>Current Password
              <input required type="password" name="currentPassword" placeholder="••••••••">
            </label>
            <label>New Password
              <input required type="password" name="newPassword" placeholder="••••••••">
            </label>
            <label>Confirm New Password
              <input required type="password" name="confirm" placeholder="••••••••">
            </label>
            <button class="btn btn-primary" type="submit">Change Password</button>
          </form>
        </div>
      </div>
    </div>
  </section>
  <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
