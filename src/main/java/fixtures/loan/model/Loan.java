package fixtures.loan.model;

import java.math.BigDecimal;

/** Immutable loan row. {@code nationalIdEnc} is ciphertext; {@code tag} is the integrity MAC. */
public record Loan(
        long id,
        String applicant,
        String nationalIdEnc,
        BigDecimal amount,
        int termMonths,
        LoanStatus status,
        String tag) {

    public Loan withStatus(LoanStatus newStatus, String newTag) {
        return new Loan(id, applicant, nationalIdEnc, amount, termMonths, newStatus, newTag);
    }

    public Loan withId(long newId) {
        return new Loan(newId, applicant, nationalIdEnc, amount, termMonths, status, tag);
    }

    /** Fields covered by the integrity tag. The id is left out: it is assigned after insert. */
    public String signedPayload() {
        return String.join("|", applicant, nationalIdEnc, amount.toPlainString(),
                Integer.toString(termMonths), status.name());
    }

    // JSP EL reads bean-style getters, not record accessors.
    public long getId() { return id; }
    public String getApplicant() { return applicant; }
    public BigDecimal getAmount() { return amount; }
    public int getTermMonths() { return termMonths; }
    public LoanStatus getStatus() { return status; }
}
