package fixtures.loan.controller;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet({"/loans", "/loans/audit"})
public class LoanListServlet extends HttpServlet {
    private static final String AUDIT_PATH = "/loans/audit";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("loans", AppBootstrap.service(getServletContext()).list());
        String view = AUDIT_PATH.equals(req.getServletPath()) ? "audit" : "list";
        req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
    }
}
