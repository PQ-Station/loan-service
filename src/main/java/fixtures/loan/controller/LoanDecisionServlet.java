package fixtures.loan.controller;

import java.io.IOException;

import fixtures.loan.service.LoanService.NotFoundException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** No login or CSRF token: a real service must put both in front of this. */
@WebServlet("/loans/decision")
public class LoanDecisionServlet extends HttpServlet {
    private static final String APPROVE = "approve";
    private static final String REJECT = "reject";

    /** Loads the loan, then hands it to reseal.jsp, which checks its tag, re-tags it and saves the decision. */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        if (!APPROVE.equals(action) && !REJECT.equals(action)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "action must be approve or reject");
            return;
        }
        try {
            req.setAttribute("loan", AppBootstrap.service(getServletContext()).find(Long.parseLong(req.getParameter("id"))));
            req.setAttribute("approve", APPROVE.equals(action));
            req.getRequestDispatcher("/WEB-INF/views/reseal.jsp").forward(req, resp);
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "id must be a number");
        } catch (NotFoundException e) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, e.getMessage());
        }
    }
}
