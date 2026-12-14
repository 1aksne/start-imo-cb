# Contributing — START IMMO CB

## 1. Branching Strategy

- **`main` (protected)**: production branch. Only stable, tested, deployable
  code. Direct pushes are forbidden: every change goes through a pull request.
- **`feature/<short-name>`**: new features.
- **`fix/<short-name>`**: bug fixes.
- **`chore/<short-name>`**: tooling, configuration, CI/CD, dependencies.
- **`docs/<short-name>`**: documentation only.
- **`refactor/<short-name>`**: technical refactoring.
- **`test/<short-name>`**: tests only.

One branch = one Trello card = one pull request.

## 2. Commit Message Convention

Commits follow [Conventional Commits](https://www.conventionalcommits.org/)
and are checked by `commitlint` on every commit.

Format: `<type>(<optional scope>): <short imperative description>`

| Type       | Usage                                          | Example                                                 |
| ---------- | ---------------------------------------------- | ------------------------------------------------------- |
| `feat`     | Business feature                               | `feat(leases): add creation form for furnished rentals` |
| `fix`      | Bug fix                                        | `fix(payments): handle partial payment allocation`      |
| `chore`    | Tooling, configuration, CI/CD, dependencies    | `chore(ci): add lint and build workflow`                |
| `docs`     | Documentation (README, CONTRIBUTING, diagrams) | `docs: document git workflow`                           |
| `test`     | Vitest / Playwright tests                      | `test(rent): add unit tests for monthly charges`        |
| `refactor` | Restructure code without changing behavior     | `refactor(auth): extract server role guard`             |

## 3. Git Hooks

Installed automatically by `npm install` (Husky):

- **pre-commit**: `lint-staged` runs ESLint and Prettier on staged files.
- **commit-msg**: `commitlint` rejects messages that do not follow the
  convention above.

## 4. Secrets

Never commit secrets, private keys, passwords or real personal data.
Use `.env.local` (git-ignored) and keep `.env.example` up to date with
variable **names** only.
