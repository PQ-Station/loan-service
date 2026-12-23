package fixtures.loan.controller;

import java.io.IOException;

import fixtures.loan.service.LoanService.ValidationException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/loans/apply")
public class LoanApplyServlet extends HttpServlet {
    private static final String FORM_VIEW = "/WEB-INF/views/apply.jsp";
    private static final String SEAL_VIEW = "/WEB-INF/views/seal.jsp";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher(FORM_VIEW).forward(req, resp);
    }

    /** Validates, then hands the plain application to seal.jsp, which encrypts, stores and redirects. */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("loanApplication", AppBootstrap.service(getServletContext()).validate(
                    req.getParameter("applicant"), req.getParameter("nationalId"),
                    req.getParameter("amount"), req.getParameter("termMonths")));
            req.getRequestDispatcher(SEAL_VIEW).forward(req, resp);
        } catch (ValidationException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher(FORM_VIEW).forward(req, resp);
        }
    }
}
