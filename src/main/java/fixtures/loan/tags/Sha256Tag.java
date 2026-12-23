package fixtures.loan.tags;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.SimpleTagSupport;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.util.HexFormat;

/** Tag handler whose source is in the repo: the scan finds its SHA-256 as an ordinary Java file. */
public class Sha256Tag extends SimpleTagSupport {
    /** Bytes of the digest that are printed. */
    private static final int SHOWN_BYTES = 8;

    private String value;

    public void setValue(String value) {
        this.value = value;
    }

    @Override
    public void doTag() throws JspException, IOException {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8));
            getJspContext().getOut().write(HexFormat.of().formatHex(digest, 0, SHOWN_BYTES));
        } catch (GeneralSecurityException e) {
            throw new JspException(e);
        }
    }
}
