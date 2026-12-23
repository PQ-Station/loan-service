<%@ page contentType="text/html;charset=UTF-8" session="false" %>
<%@ page import="fixtures.loan.controller.AppBootstrap, fixtures.loan.model.Loan, fixtures.loan.model.LoanStatus, fixtures.loan.service.LoanService, fixtures.loan.service.LoanService.ValidationException" %>
<%@ include file="/WEB-INF/jspf/crypto.jspf" %>
<%
    // Crypto step of "decide": check the old tag, then re-tag the row with its new status.
    Loan loan = (Loan) request.getAttribute("loan");
    if (!verify(application, loan.signedPayload(), loan.tag())) {
        response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Record failed its integrity check.");
        return;
    }
    LoanStatus next = Boolean.TRUE.equals(request.getAttribute("approve")) ? LoanStatus.APPROVED : LoanStatus.REJECTED;
    String tag = sign(application, loan.withStatus(next, "").signedPayload());
    LoanService service = (LoanService) application.getAttribute(AppBootstrap.SERVICE_ATTR);
    try {
        service.decide(loan.id(), next, tag);
        response.sendRedirect(request.getContextPath() + "/loans/view?id=" + loan.id());
    } catch (ValidationException e) {
        response.sendError(HttpServletResponse.SC_CONFLICT, e.getMessage());
    }
%>
