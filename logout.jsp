<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
  session.invalidate();
  response.sendRedirect(request.getContextPath() + "/index.jsp");
%>
<%@ include file="/WEB-INF/jspf/footer.jspf" %>
