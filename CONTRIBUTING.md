# Git Strategy & Conventions - Start Imo CB

## 1. Branching Strategy

- **`main` (Protected)**: Production Branch. It only contains stable, tested,
and deployable code. Direct pushes to `main` are strictly forbidden.
- **`feature/<short-name>`**: New features.
- **`fix/<short-name>`**: Bug fixes.
- **`chore/<short-name>`**: Tooling, configuration, CI/CD, dependencies.
- **`refactor/<short-name>`**: Technical refactoring.

---

## 2. Commit Message Convention

Required format: `<type>(<optional scope>): <short imperative description>`

- **`feat:`** Add a business feature (e.g., `feat(leases): add creation form for
furnished rentals`)
- **`fix:`** Fix a bug (e.g., `fix(payments): handle partial payment allocation`)
- **`chore:`** Tooling, configuration, CI/CD, dependencies (e.g., `chore(ci): add
lint and build workflow`)
- **`docs:`** Documentation (`README.md`, `CONTRIBUTING.md`, diagrams) (e.g.,
docs: document git workflow and commit convention`)
- **`test:`** Add or update Vitest / Playwright tests (e.g., `test(rent): add
unit tests for monthly charges`)
- **`refactor:`** Restructure code without changing behavior (e.g.,
`refactor(auth): extract server role guard`)
