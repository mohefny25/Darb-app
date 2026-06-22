<!--
SYNC IMPACT REPORT
==================
Version change: [TEMPLATE] → 1.0.0 (initial ratification — all placeholders filled)
Modified principles: N/A (first authored version)
Added sections:
  - Core Principles (5 principles defined)
  - Technology Stack & Constraints
  - Development Workflow
  - Governance
Templates requiring updates:
  - .specify/templates/plan-template.md ✅ Constitution Check section is generic and compatible
  - .specify/templates/spec-template.md ✅ No constitution-specific references; compatible as-is
  - .specify/templates/tasks-template.md ✅ Path conventions reference mobile — compatible as-is
Follow-up TODOs:
  - None — all placeholders resolved from codebase context
-->

# Darb App Constitution

## Core Principles

### I. Feature-First Clean Architecture

Each user-facing domain (auth, rides, payments, ratings, profile) MUST live under
`lib/features/<domain>/` and be subdivided into `data/`, `domain/`, and `presentation/`
layers. Cross-feature direct imports are PROHIBITED — features communicate only through
shared `lib/core/` utilities or via navigation. Every new feature MUST include its own
models, repository interface, repository implementation, cubit, and screens before it
is considered shippable.

**Rationale**: The ride-hailing domain has tightly coupled user journeys (auth → ride →
payment → rating) that will otherwise collapse into a monolith. Layer separation keeps
each feature independently testable and replaceable.

### II. Functional Error Handling — No Naked Throws Above Data Layer

All repository methods MUST return `Either<Failure, T>` (dartz). Exceptions are caught
exclusively at the data-layer boundary (`*_repo_impl.dart`) and converted to typed
`Failure` subclasses (`AuthFailure`, `ServerFailure`, `NetworkFailure`, `CacheFailure`,
`UnknownFailure`). Domain and presentation layers MUST NOT catch raw exceptions — they
MUST handle `Failure` types only. Adding a new exception type requires a corresponding
`Failure` subclass.

**Rationale**: Unhandled exceptions in a ride-hailing app cause silent failures at
critical moments (e.g., payment processing). The Either pattern makes all error paths
explicit and forces the presenter to handle every failure case.

### III. BLoC/Cubit for All Business State — No setState for Logic

All business logic and UI state MUST flow through a `Cubit` (or `Bloc` for event-heavy
flows). `setState()` is permitted only for purely local widget-level concerns (e.g.,
a text field focus toggle). Each screen MUST receive its Cubit via `BlocProvider` wired
in the router, not inside the widget tree. Cubits MUST NOT import other Cubits directly.

**Rationale**: Predictable state is safety-critical in ride flows. Cubit enforces a
single source of truth and makes state transitions auditable.

### IV. Supabase as the Sole Backend

All data persistence, authentication, real-time subscriptions, and file storage MUST
use Supabase. No additional backend services, direct REST calls to third-party data
APIs, or local SQLite databases may be introduced without a constitution amendment.
Supabase credentials MUST be loaded from `.env` via `flutter_dotenv` and MUST NOT be
hardcoded. The `.env` file MUST be in `.gitignore`.

**Rationale**: A single backend reduces operational surface area for a solo or small
team building an MVP ride-hailing app. Supabase provides auth, DB, and real-time in one
managed service.

### V. Bilingual-First — Arabic as Default Locale

Arabic (`ar`) is the primary locale and MUST be the app default. All user-visible
strings MUST be defined in the localization system (`AppLocalizations`). Hardcoding
strings directly in widget files is PROHIBITED. Any new screen or widget that adds
user-visible text MUST supply both `ar` and `en` translations before the feature is
merged. RTL layout MUST be validated for every new screen.

**Rationale**: Darb App targets Arabic-speaking markets. An English-only or mixed
localization strategy produces a broken experience for the primary audience.

## Technology Stack & Constraints

- **Language/Runtime**: Dart 3.x / Flutter (latest stable)
- **Backend**: Supabase (auth, PostgreSQL, real-time, storage)
- **State Management**: flutter_bloc (Cubit pattern)
- **Navigation**: go_router (named routes, typed extras)
- **Functional Programming**: dartz (`Either`, `Option`)
- **Localization**: flutter_localizations + custom `AppLocalizations` delegate
- **Environment Config**: flutter_dotenv (`.env` file, never committed)
- **Target Platforms**: Android, iOS (mobile-first; web/desktop out of scope for v1)
- **Performance Goal**: Auth flows MUST complete round-trips in under 3 seconds on a
  standard 4G connection
- **Minimum Deployment**: Android API 21+, iOS 13+

## Development Workflow

- Feature branches MUST follow `<type>/<short-description>` naming
  (e.g., `feat/ride-booking`, `fix/otp-timeout`).
- Every PR MUST include at least one widget test or unit test for new business logic.
- The `main` branch MUST always build and pass `flutter analyze` with zero errors.
- Breaking changes to shared `lib/core/` contracts (Failure types, route names, theme
  tokens) MUST be discussed and approved before implementation.
- `flutter_dotenv` secrets MUST never appear in commits; pre-commit checks are
  recommended.
- New Supabase table schemas MUST be documented in `specs/<feature>/data-model.md`
  before implementation begins.

## Governance

This constitution supersedes all informal conventions and undocumented patterns in the
codebase. Amendments require:
1. A written rationale describing what changed and why.
2. A version bump following semantic versioning (see below).
3. An update to `LAST_AMENDED_DATE`.
4. Propagation of any principle changes to affected templates under `.specify/templates/`.

**Versioning policy**:
- MAJOR: Removal or redefinition of a principle, or a change that invalidates existing
  feature implementations.
- MINOR: New principle added, or material expansion of existing guidance.
- PATCH: Clarification, wording fix, or non-semantic refinement.

All PRs and spec reviews MUST verify compliance with the principles above before merge.
Complexity violations (e.g., cross-feature imports, hardcoded strings) MUST be
documented in the plan's Complexity Tracking table with explicit justification.

**Version**: 1.0.0 | **Ratified**: 2026-06-20 | **Last Amended**: 2026-06-20
