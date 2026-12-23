package fixtures.loan.db;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import fixtures.loan.model.Loan;
import fixtures.loan.model.LoanStatus;

/** Plain JDBC over H2. One connection per call: fine for a toy, use a pool for real. */
public final class LoanDao {
    public static final String DEFAULT_URL = "jdbc:h2:mem:loans;DB_CLOSE_DELAY=-1";

    private static final String SCHEMA = """
            CREATE TABLE IF NOT EXISTS loan (
              id BIGINT AUTO_INCREMENT PRIMARY KEY,
              applicant VARCHAR(100) NOT NULL,
              national_id_enc VARCHAR(255) NOT NULL,
              amount DECIMAL(12,2) NOT NULL,
              term_months INT NOT NULL,
              status VARCHAR(16) NOT NULL,
              tag VARCHAR(64) NOT NULL
            )""";
    private static final String COLUMNS = "id, applicant, national_id_enc, amount, term_months, status, tag";

    private final String url;

    public LoanDao(String url) {
        this.url = url;
        try (Connection c = open(); Statement s = c.createStatement()) {
            s.execute(SCHEMA);
        } catch (SQLException e) {
            throw new IllegalStateException("schema init failed", e);
        }
    }

    public Loan insert(Loan loan) {
        String sql = "INSERT INTO loan (applicant, national_id_enc, amount, term_months, status, tag) VALUES (?,?,?,?,?,?)";
        try (Connection c = open(); PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, loan.applicant());
            ps.setString(2, loan.nationalIdEnc());
            ps.setBigDecimal(3, loan.amount());
            ps.setInt(4, loan.termMonths());
            ps.setString(5, loan.status().name());
            ps.setString(6, loan.tag());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                keys.next();
                return loan.withId(keys.getLong(1));
            }
        } catch (SQLException e) {
            throw new IllegalStateException("insert failed", e);
        }
    }

    public Optional<Loan> find(long id) {
        try (Connection c = open(); PreparedStatement ps = c.prepareStatement("SELECT " + COLUMNS + " FROM loan WHERE id = ?")) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? Optional.of(map(rs)) : Optional.empty();
            }
        } catch (SQLException e) {
            throw new IllegalStateException("find failed", e);
        }
    }

    public List<Loan> findAll() {
        List<Loan> out = new ArrayList<>();
        try (Connection c = open(); Statement s = c.createStatement();
             ResultSet rs = s.executeQuery("SELECT " + COLUMNS + " FROM loan ORDER BY id")) {
            while (rs.next()) {
                out.add(map(rs));
            }
            return out;
        } catch (SQLException e) {
            throw new IllegalStateException("list failed", e);
        }
    }

    /** Moves a PENDING loan to a new status. Returns false when it was not pending. */
    public boolean decide(long id, LoanStatus status, String tag) {
        String sql = "UPDATE loan SET status = ?, tag = ? WHERE id = ? AND status = 'PENDING'";
        try (Connection c = open(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, status.name());
            ps.setString(2, tag);
            ps.setLong(3, id);
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            throw new IllegalStateException("decide failed", e);
        }
    }

    private Connection open() throws SQLException {
        return DriverManager.getConnection(url);
    }

    private static Loan map(ResultSet rs) throws SQLException {
        return new Loan(rs.getLong("id"), rs.getString("applicant"), rs.getString("national_id_enc"),
                rs.getBigDecimal("amount"), rs.getInt("term_months"),
                LoanStatus.valueOf(rs.getString("status")), rs.getString("tag"));
    }
}
