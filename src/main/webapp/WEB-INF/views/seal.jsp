<%@ page contentType="text/html;charset=UTF-8" session="false" %>
<%@ page import="fixtures.loan.controller.AppBootstrap, fixtures.loan.model.Loan, fixtures.loan.model.LoanApplication, fixtures.loan.model.LoanStatus, fixtures.loan.service.LoanService" %>
<%@ include file="/WEB-INF/jspf/crypto.jspf" %>
<%
    // Crypto step of "apply": encrypt the national id (AES-GCM), tag the row (HMAC-SHA256), store, redirect.
    LoanApplication app = (LoanApplication) request.getAttribute("loanApplication");
    Loan draft = new Loan(0, app.applicant(), encrypt(application, app.nationalId()),
            app.amount(), app.termMonths(), LoanStatus.PENDING, "");
    Loan sealed = draft.withStatus(LoanStatus.PENDING, sign(application, draft.signedPayload()));
    LoanService service = (LoanService) application.getAttribute(AppBootstrap.SERVICE_ATTR);
    Loan stored = service.store(sealed);
    response.sendRedirect(request.getContextPath() + "/loans/view?id=" + stored.id());
%>
