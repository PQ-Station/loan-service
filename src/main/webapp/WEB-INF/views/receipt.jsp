<%@ page contentType="text/html;charset=UTF-8" session="false" %>
<%@ page import="java.nio.charset.StandardCharsets, java.security.GeneralSecurityException, java.security.KeyPair, java.security.KeyPairGenerator, java.security.MessageDigest, java.security.SecureRandom, java.security.Signature, java.security.spec.ECGenParameterSpec, java.util.Base64, java.util.HexFormat, fixtures.loan.model.Loan" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%!
    private static final String RECEIPT_KEYS_ATTR = "receiptKeys";
    private static final int NONCE_BYTES = 16;

    /** One EC P-256 key pair for the app's life; the public half is printed so a receipt can be checked elsewhere. */
    private static KeyPair receiptKeys(jakarta.servlet.ServletContext app) throws GeneralSecurityException {
        synchronized (app) {
            KeyPair cached = (KeyPair) app.getAttribute(RECEIPT_KEYS_ATTR);
            if (cached != null) {
                return cached;
            }
            KeyPairGenerator generator = KeyPairGenerator.getInstance("EC");
            generator.initialize(new ECGenParameterSpec("secp256r1"));
            KeyPair pair = generator.generateKeyPair();
            app.setAttribute(RECEIPT_KEYS_ATTR, pair);
            return pair;
        }
    }
%>
<%
    Loan loan = (Loan) request.getAttribute("loan");

    byte[] nonce = new byte[NONCE_BYTES];
    new SecureRandom().nextBytes(nonce);
    String receipt = "loan=" + loan.id() + "|amount=" + loan.amount().toPlainString()
            + "|status=" + loan.status() + "|nonce=" + HexFormat.of().formatHex(nonce);
    byte[] body = receipt.getBytes(StandardCharsets.UTF_8);

    KeyPair pair = receiptKeys(application);
    Signature signer = Signature.getInstance("SHA256withECDSA");
    signer.initSign(pair.getPrivate());
    signer.update(body);
    byte[] signature = signer.sign();

    Signature checker = Signature.getInstance("SHA256withECDSA");
    checker.initVerify(pair.getPublic());
    checker.update(body);

    pageContext.setAttribute("receipt", receipt);
    pageContext.setAttribute("digest", HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(body)));
    pageContext.setAttribute("signature", Base64.getEncoder().encodeToString(signature));
    pageContext.setAttribute("publicKey", Base64.getEncoder().encodeToString(pair.getPublic().getEncoded()));
    pageContext.setAttribute("valid", checker.verify(signature));
%>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Receipt for loan ${loan.id}</title></head>
<body>
  <h1>Receipt for loan ${loan.id}</h1>
  <table border="1" cellpadding="4">
    <tr><th>Receipt</th><td><code><c:out value="${receipt}"/></code></td></tr>
    <tr><th>SHA-256</th><td><code>${digest}</code></td></tr>
    <tr><th>ECDSA signature (P-256)</th><td><code style="word-break:break-all">${signature}</code></td></tr>
    <tr><th>Public key (X.509, base64)</th><td><code style="word-break:break-all">${publicKey}</code></td></tr>
    <tr><th>Signature check</th><td>${valid ? 'valid' : 'INVALID'}</td></tr>
  </table>
  <p><a href="<c:url value='/loans/view'><c:param name='id' value='${loan.id}'/></c:url>">Back to loan</a></p>
</body>
</html>
