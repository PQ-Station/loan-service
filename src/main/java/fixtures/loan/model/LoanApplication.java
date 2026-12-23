package fixtures.loan.model;

import java.math.BigDecimal;

/** A validated application with the national id still in plain text; seal.jsp encrypts it. */
public record LoanApplication(String applicant, String nationalId, BigDecimal amount, int termMonths) {
    // JSP EL reads bean-style getters, not record accessors.
    public String getApplicant() { return applicant; }
    public String getNationalId() { return nationalId; }
    public BigDecimal getAmount() { return amount; }
    public int getTermMonths() { return termMonths; }
}
