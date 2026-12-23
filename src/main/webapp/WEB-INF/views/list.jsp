<%@ page contentType="text/html;charset=UTF-8" session="false" %>
<%@ page import="fixtures.loan.model.Loan" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/WEB-INF/jspf/crypto.jspf" %>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Loans</title></head>
<body>
  <h1>Loans</h1>
  <p><a href="<c:url value='/loans/apply'/>">Apply for a loan</a> | <a href="<c:url value='/loans/audit'/>">Audit</a></p>
  <table border="1" cellpadding="4">
    <tr><th>ID</th><th>Applicant</th><th>Amount</th><th>Term (months)</th><th>Status</th><th>Integrity (HMAC)</th></tr>
    <c:forEach var="loan" items="${loans}">
      <%
          Loan row = (Loan) pageContext.getAttribute("loan");
          pageContext.setAttribute("intact", verify(application, row.signedPayload(), row.tag()));
      %>
      <tr>
        <td><a href="<c:url value='/loans/view'><c:param name='id' value='${loan.id}'/></c:url>">${loan.id}</a></td>
        <td><c:out value="${loan.applicant}"/></td>
        <td>${loan.amount}</td>
        <td>${loan.termMonths}</td>
        <td>${loan.status}</td>
        <td>${intact ? 'ok' : 'FAILED'}</td>
      </tr>
    </c:forEach>
  </table>
</body>
</html>
