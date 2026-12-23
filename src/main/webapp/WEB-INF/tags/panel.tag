<%@ tag body-content="scriptless" import="java.nio.charset.StandardCharsets, java.security.MessageDigest, java.util.HexFormat" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ attribute name="title" required="true" %>
<%
    // Tag file with its own crypto call, to see whether the scanner reads .tag files at all.
    byte[] id = MessageDigest.getInstance("SHA-224").digest(title.getBytes(StandardCharsets.UTF_8));
    jspContext.setAttribute("anchor", HexFormat.of().formatHex(id, 0, 4));
%>
<section id="panel-${anchor}">
  <h2><c:out value="${title}"/></h2>
  <jsp:doBody/>
</section>
