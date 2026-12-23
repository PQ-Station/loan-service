package fixtures.loan.controller;

import java.io.IOException;

import fixtures.loan.service.LoanService;
import fixtures.loan.service.LoanService.NotFoundException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** Loads a loan; view.jsp opens it (decrypt, verify) and receipt.jsp signs a receipt for it. */
@WebServlet({"/loans/view", "/loans/receipt"})
public class LoanViewServlet extends HttpServlet {
    private static final String RECEIPT_PATH = "/loans/receipt";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            var loan = AppBootstrap.service(getServletContext()).find(Long.parseLong(req.getParameter("id")));
            req.setAttribute("loan", loan);
            req.setAttribute("monthlyPayment", LoanService.monthlyPayment(loan));
            String view = RECEIPT_PATH.equals(req.getServletPath()) ? "receipt" : "view";
            req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "id must be a number");
        } catch (NotFoundException e) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, e.getMessage());
        }
    }
}
