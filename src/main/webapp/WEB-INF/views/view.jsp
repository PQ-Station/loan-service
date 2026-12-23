<%@ page contentType="text/html;charset=UTF-8" session="false" %>
<%@ page import="java.nio.charset.StandardCharsets, java.security.MessageDigest, java.util.HexFormat, fixtures.loan.model.Loan" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/WEB-INF/jspf/crypto.jspf" %>
<%!
    private static final int VISIBLE_ID_DIGITS = 4;
    /** Bytes of the SHA-256 shown as the record fingerprint. */
    private static final int FINGERPRINT_BYTES = 8;
%>
<%
    Loan loan = (Loan) request.getAttribute("loan");

    // Open the record: check its HMAC tag, and only then AES-GCM decrypt the national id.
    boolean intact = verify(application, loan.signedPayload(), loan.tag());
    String nationalId = intact ? decrypt(application, loan.nationalIdEnc()) : "";
    int hidden = Math.max(0, nationalId.length() - VISIBLE_ID_DIGITS);

    byte[] digest = MessageDigest.getInstance("SHA-256").digest(loan.signedPayload().getBytes(StandardCharsets.UTF_8));
    pageContext.setAttribute("intact", intact);
    pageContext.setAttribute("maskedNationalId", "*".repeat(hidden) + nationalId.substring(hidden));
    pageContext.setAttribute("fingerprint", HexFormat.of().formatHex(digest, 0, FINGERPRINT_BYTES));
%>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Loan ${loan.id}</title></head>
<body>
  <h1>Loan ${loan.id}</h1>
  <c:if test="${not intact}"><p style="color:#b00">This record failed its integrity check and is not shown.</p></c:if>
  <c:if test="${intact}">
    <table border="1" cellpadding="4">
      <tr><th>Applicant</th><td><c:out value="${loan.applicant}"/></td></tr>
      <tr><th>National id</th><td>${maskedNationalId}</td></tr>
      <tr><th>Amount</th><td>${loan.amount}</td></tr>
      <tr><th>Term (months)</th><td>${loan.termMonths}</td></tr>
      <tr><th>Monthly payment</th><td>${monthlyPayment}</td></tr>
      <tr><th>Status</th><td>${loan.status}</td></tr>
      <tr><th>Fingerprint (SHA-256)</th><td><code>${fingerprint}</code></td></tr>
    </table>
    <c:if test="${loan.status == 'PENDING'}">
      <form method="post" action="<c:url value='/loans/decision'/>">
        <input type="hidden" name="id" value="${loan.id}">
        <button name="action" value="approve">Approve</button>
        <button name="action" value="reject">Reject</button>
      </form>
    </c:if>
    <p><a href="<c:url value='/loans/receipt'><c:param name='id' value='${loan.id}'/></c:url>">Signed receipt</a></p>
  </c:if>
  <p><a href="<c:url value='/loans'/>">Back to list</a></p>
</body>
</html>
