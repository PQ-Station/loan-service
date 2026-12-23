# loan-service: a JSP test repo for the sdm scanner

A toy loan service (apply, approve, view, receipt, audit) written as Servlets plus JSP pages. All
crypto sits in the `.jsp` files on purpose, so the scanner's JSP support gets exercised.
**It contains deliberate test situations. It is not an example to copy.**

## Table of Contents

- [Architecture](#architecture)
- [Layout](#layout)
- [Run it](#run-it)
- [Situations we tried](#situations-we-tried)
- [Checklist for the next JSP test repo](#checklist-for-the-next-jsp-test-repo)
- [Scanning it](#scanning-it)
- [Scanner behaviour we found](#scanner-behaviour-we-found)
- [Not tested yet](#not-tested-yet)

## Architecture

Servlets validate and load data, then forward to a JSP that does the crypto.

```mermaid
flowchart LR
    B["Browser"] --> C["Servlets<br/>controller/"]
    C --> S["LoanService"]
    S --> D["LoanDao<br/>JDBC"]
    D --> H[("H2 in memory")]
    C -- forward --> J["JSP pages<br/>WEB-INF/views/"]
    J -- include --> K["crypto.jspf<br/>AES-GCM, HMAC"]
    J -- use --> T["panel.tag<br/>custom tag"]
```

What the scanner does with a repo like this:

```mermaid
flowchart LR
    R["repo checkout<br/>(last commit)"] --> CL["throwaway clone"]
    CL --> BL["blank every<br/>taglib line"]
    BL --> JA["Jasper:<br/>JSP to Java + line map"]
    JA --> SC["crypto scan of<br/>generated Java"]
    SC --> MP["map findings back<br/>to repo-relative .jsp"]
    MP --> Q["rows to QVision<br/>(covered unless partial)"]
```

## Layout

```text
src/main/java/fixtures/loan/
  controller/   4 servlets + AppBootstrap (wires DAO and service)
  service/      LoanService: validation, payment maths, no crypto
  db/           LoanDao: JDBC over H2
  model/        Loan, LoanStatus, LoanApplication
src/main/webapp/
  index.jsp
  WEB-INF/views/   apply, list, view, seal, reseal, receipt, audit
  WEB-INF/jspf/    crypto.jspf (shared AES-GCM and HMAC helpers)
  WEB-INF/tags/    panel.tag (custom tag file)
```

No Java file has a crypto call. No unit tests, by design: this repo exists to be scanned.

## Run it

```bash
mvn jetty:run -Djetty.http.port=8089     # then open http://localhost:8089/loans
```

- Optional: `LOAN_MASTER_KEY` (base64, 32 bytes). Without it a random key is used per start.
- Pages: `/loans`, `/loans/apply`, `/loans/view?id=1`, `/loans/receipt?id=1`, `/loans/audit`.

## Situations we tried

Result column is what the scanner reported after the fixes described below.

| # | Situation | Where | Result |
|---|---|---|---|
| 1 | Crypto in a scriptlet (`<% ... %>`) | `receipt.jsp`: EC key, ECDSA, SHA-256, SecureRandom | Found, 7 rows |
| 2 | Crypto in a declaration (`<%! ... %>`) in a shared include | `crypto.jspf`: AES-GCM, HMAC | Found, but reported under the include file, once per page that includes it (4 pages x 6 = 24 rows) |
| 3 | Crypto in an expression (`<%= ... %>`) in a tag attribute | `audit.jsp`: SHA3-256 | Found |
| 4 | Static include (`<%@ include file=... %>`) | `seal`, `reseal`, `view`, `list` | Works; see row 2 |
| 5 | JSTL tags with the new Jakarta URI (`jakarta.tags.core`) | every page | **Whole page failed** before taglib blanking (5 of 7 pages); fine after |
| 6 | JSTL with the old URI (`java.sun.com/jsp/jstl/core`) | scratch repo only | Fine, same result as the new URI |
| 7 | Nested JSTL tags with scriptlets at each depth: `forEach > choose > when > if`, and `otherwise` | `audit.jsp` | All 4 found; a scratch page nested 5 deep gave 5 of 5 |
| 8 | Custom tag file used from a page (`<my:panel>`) | `audit.jsp` + `panel.tag` | Page scanned; the tag file itself is **not** scanned |
| 9 | Custom taglib whose TLD does not exist, and a taglib directive spanning 2 lines | scratch repo | Fine after blanking; line numbers still correct |
| 10 | Finding paths and lines | all pages | Wrong path at first (see next section), lines matched the source |
| 11 | A JSP that Jasper cannot translate | scratch repo (unterminated `<%`) | Scan now marked partial |
| 12 | Scan without the two JSTL jars in the scanner | same repo | Identical rows (37 for this repo) |
| 13 | Java fixture beside the JSP code | `java/j01-aes-ecb-control` | Found, 1 row |
| 14 | Custom tag whose handler source is in the repo (`h:sha256`, SHA-256) | `Sha256Tag.java`, `hash.tld`, used in `audit.jsp` | Found as a row in `Sha256Tag.java`, not linked to the page |
| 15 | Custom tag whose handler exists only compiled in a jar (`hj:sha3`, SHA3-512) | `WEB-INF/lib/hash-tags.jar`, used in `audit.jsp` | **Not found**: the scanner does not open jars |

## Checklist for the next JSP test repo

Build one page or file for each line, then scan and compare with the expected result.

| Build this | Expect |
|---|---|
| Scriptlet crypto call | row at that line |
| Declaration, expression, directive-only page | declaration and expression rows; directive-only page no row |
| Static include of a fragment with crypto | rows under the fragment path, repeated per includer |
| Page that uses JSTL with the Jakarta URI and with the old URI | both scanned |
| Nested tags 4+ deep, scriptlet at each level and in an attribute | every call found |
| Custom taglib: tag file, TLD in repo, third-party jar | page scanned; `.tag` content not scanned |
| Crypto only inside EL (`${...}`) | not found; EL is out of v1 scope (ADR-0012), so the scan can still be `covered` (untested, see below) |
| A page with an unterminated `<%` | scan partial, page named in a warning |
| App not at the repo root (`src/main/webapp/...`) | row path exists in the commit |
| Commit first, push, then scan | `covered` only when the branch matches `origin` |

After every scan, check that each reported path exists in the scanned commit:
`git cat-file -e <commit>:<path>`.

## Scanning it

The scan reads the **last commit** of the checked-out branch. Untracked or edited files are not scanned.

```bash
# dry run: nothing is uploaded, the scan itself still runs and writes ssl-outputs/code-output.json
QVISION_CONFIG_SCANNER_TOKEN=<token> sdm --scan all --repo-path <this repo> --server http://127.0.0.1:9

# real scan: needs qvision.toml in the working directory or --server
QVISION_CONFIG_SCANNER_TOKEN=<token> sdm --scan all --repo-path <this repo> --server <backend url>
```

- `--repo-path` is the checkout to scan. `--server` overrides the backend address in `qvision.toml`.
- Rebuild both halves after a scanner change: the Rust binary, the Java `cbom-scanner.jar`, and
  refresh `lib/` beside them (copying only the jar leaves stale libraries).
- To see why Jasper rejects a page, `--log-level debug` is not enough. Point the jar's logging at a
  config that enables `org.apache.jasper` and `org.sonar.java.jsp` DEBUG, through
  `JAVA_OPTS=-Dlogback.configurationFile=<file>`.

## Scanner behaviour we found

| Finding | Status |
|---|---|
| Any page with a `<%@ taglib %>` the scanner cannot resolve was dropped whole, scriptlets included. The bundled JSTL is the old `javax` one, so Jakarta-style URIs, third-party and custom taglibs all failed | Fixed: every taglib line is blanked to a same-height comment before translating |
| Finding paths were relative to the folder holding `WEB-INF`, so dashboard links to GitHub were 404 (`WEB-INF/views/x.jsp`) | Fixed: paths are prefixed back to the repo root |
| A page Jasper dropped only produced a log warning, so the scan still claimed `covered` | Fixed: such pages mark the scan partial. It reports as failed language `JAVA`, which is slightly misleading |
| `.tag` files are never scanned (only files ending `.jsp`) | Open |
| Findings in an included fragment are reported under the fragment, not the page | By design; expect duplicates |
| The two JSTL jars are no longer needed once taglibs are blanked | Removed from the scanner `pom.xml` |

## Not tested yet

- Crypto written only in EL (`${...}`): expected not found, with the scan still `covered` (EL is out of v1 scope in ADR-0012). Not run.
- `.jspx` pages and `.tagx` tag files (assumed skipped like `.tag`).
- Several web apps in one repo: covered by [`../two-web-apps`](../two-web-apps/), which checks that
  a page at the same path in two apps keeps both findings.
- Custom taglibs shipped as third-party jars.
- JSP under `vendor/` or `src/test/` (the scanner skips them by rule).
