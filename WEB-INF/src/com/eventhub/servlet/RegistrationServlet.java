package com.eventhub.servlet;

import com.eventhub.dao.RegistrationDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "RegistrationServlet", urlPatterns = {"/register-submit"})
public class RegistrationServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String mobile = req.getParameter("mobile");
        String college = req.getParameter("college");
        String notes = req.getParameter("notes");
        String eventIdStr = req.getParameter("eventId");
        String regCode = null;
        try {
            long eventId = Long.parseLong(eventIdStr);
            RegistrationDAO dao = new RegistrationDAO();
            regCode = dao.create(eventId, null, name, email, mobile, college, notes);
        } catch (Exception e) {
        }
        req.setAttribute("regCode", regCode);
        try {
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        } catch (Exception ex) {
            resp.sendRedirect(req.getContextPath() + "/register.jsp" + (regCode!=null?("?code="+regCode):""));
        }
    }
}
