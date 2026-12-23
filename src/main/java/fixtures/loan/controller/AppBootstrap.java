package fixtures.loan.controller;

import fixtures.loan.db.LoanDao;
import fixtures.loan.service.LoanService;
import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/** Wires DAO and service once at startup; servlets and JSPs fetch the service from the context. */
@WebListener
public class AppBootstrap implements ServletContextListener {
    public static final String SERVICE_ATTR = "loanService";

    @Override
    public void contextInitialized(ServletContextEvent event) {
        event.getServletContext().setAttribute(SERVICE_ATTR, new LoanService(new LoanDao(LoanDao.DEFAULT_URL)));
    }

    static LoanService service(ServletContext context) {
        return (LoanService) context.getAttribute(SERVICE_ATTR);
    }
}
