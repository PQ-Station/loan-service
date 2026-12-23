<%@ page contentType="text/html;charset=UTF-8" session="false" %>
<%@ page import="java.nio.charset.StandardCharsets, java.security.MessageDigest, java.util.HexFormat, fixtures.loan.model.Loan" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="my" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="h" uri="https://example.com/tags/hash" %>
<%@ taglib prefix="hj" uri="https://example.com/tags/hashjar" %>
<%!
    /** Bytes of each digest that are shown. */
    private static final int SHOWN_BYTES = 8;
%>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Loan audit</title></head>
<body>
  <%-- Crypto at several tag depths, to see what the scanner reads: a custom tag attribute, then
       forEach > (scriptlet), choose > when > if > (scriptlet), choose > otherwise > (scriptlet). --%>
  <my:panel title='<%= "Audit, " + MessageDigest.getInstance("SHA3-256").getAlgorithm() + " panel" %>'>
    Digests per loan, from the signed record.
  </my:panel>

  <%-- Crypto behind a taglib: h:sha256 has its source in the repo, hj:sha3 exists only as a compiled class
       in WEB-INF/lib/hash-tags.jar. Neither call shows in this page's Java. --%>
  <p>Tag with source in the repo: <h:sha256 value="audit"/> | tag only in a jar: <hj:sha3 value="audit"/></p>

  <c:forEach var="loan" items="${loans}">
    <%
        Loan row = (Loan) pageContext.getAttribute("loan");
        byte[] fingerprint = MessageDigest.getInstance("SHA-256")
                .digest(row.signedPayload().getBytes(StandardCharsets.UTF_8));
        pageContext.setAttribute("fingerprint", HexFormat.of().formatHex(fingerprint, 0, SHOWN_BYTES));
    %>
    <c:choose>
      <c:when test="${loan.status == 'APPROVED'}">
        <c:if test="${not empty loan.applicant}">
          <%
              byte[] applicantHash = MessageDigest.getInstance("SHA-512")
                      .digest(row.applicant().getBytes(StandardCharsets.UTF_8));
              pageContext.setAttribute("applicantHash", HexFormat.of().formatHex(applicantHash, 0, SHOWN_BYTES));
          %>
          <p>Loan ${loan.id} approved: fingerprint ${fingerprint}, applicant hash ${applicantHash}</p>
        </c:if>
      </c:when>
      <c:otherwise>
        <%
            byte[] statusHash = MessageDigest.getInstance("SHA-384")
                    .digest(row.status().name().getBytes(StandardCharsets.UTF_8));
            pageContext.setAttribute("statusHash", HexFormat.of().formatHex(statusHash, 0, SHOWN_BYTES));
        %>
        <p>Loan ${loan.id} ${loan.status}: fingerprint ${fingerprint}, status hash ${statusHash}</p>
      </c:otherwise>
    </c:choose>
  </c:forEach>

  <p><a href="<c:url value='/loans'/>">Back to list</a></p>
</body>
</html>
