<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Apply for a loan</title></head>
<body>
  <h1>Apply for a loan</h1>
  <c:if test="${not empty error}"><p style="color:#b00"><c:out value="${error}"/></p></c:if>
  <form method="post" action="<c:url value='/loans/apply'/>">
    <p><label>Name <input name="applicant" maxlength="100" value="<c:out value='${param.applicant}'/>" required></label></p>
    <p><label>National id (9 digits) <input name="nationalId" pattern="\d{9}" required></label></p>
    <p><label>Amount <input name="amount" value="<c:out value='${param.amount}'/>" required></label></p>
    <p><label>Term (months) <input name="termMonths" type="number" min="6" max="360" value="<c:out value='${param.termMonths}'/>" required></label></p>
    <p><button type="submit">Submit</button> <a href="<c:url value='/loans'/>">Cancel</a></p>
  </form>
</body>
</html>
