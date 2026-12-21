# Learnova

Learnova is a modern e-learning management platform built with Spring Boot 4, Java 21, and PostgreSQL.

---

## API Documentation

Learnova uses OpenAPI 3.1 and Swagger UI for automated and interactive REST API documentation.

When the application is running, you can access the documentation at:

| Resource | URL | Description |
| :--- | :--- | :--- |
| **Swagger UI** | [http://localhost:8080/swagger-ui.html](http://localhost:8080/swagger-ui.html) | Interactive web interface to explore and test endpoints |
| **OpenAPI Spec (JSON)** | [http://localhost:8080/v3/api-docs](http://localhost:8080/v3/api-docs) | Raw OpenAPI 3.1 JSON contract |

### Interactive Testing with Swagger UI

1. Navigate to `http://localhost:8080/swagger-ui.html` in your browser.
2. Expand the **Courses** tag to view all available course management endpoints (`GET`, `POST`, `PUT`, `DELETE`).
3. Use **Authorize** to provide a Keycloak access token with the HTTP bearer authentication scheme.
4. Click on any endpoint, select **Try it out**, fill in parameters or the sample payload, and click **Execute** to send requests to the API.
5. Inspect the expected responses and HTTP status codes (`200 OK`, `201 Created`, `400 Bad Request`, `404 Not Found`).

### Testing with Postman

Import `postman/learnova.json`. The collection uses the `learnova-postman` Keycloak client and Authorization Code with PKCE (S256); its default URLs target the local API at `http://localhost:8080` and Keycloak at `http://localhost:8081`.

1. Start the Docker Compose services and open the collection's **Authorization** tab. OAuth 2.0 Authorization Code with PKCE (S256) is preconfigured for client `learnova-postman`, the Keycloak token endpoints, and Postman's callback URL. The public client requires no client secret.
2. Select **Get New Access Token**, sign in to Keycloak with the local test account `test-student` (password: `LearnovaLocal123!`, as defined in the imported development realm), then select **Use Token**. Postman stores the token for the collection and automatically adds it to protected requests; no manual token copying is needed.
3. **Create user** is public and intentionally omits `roles`, so the API assigns the default `STUDENT` role. User-management operations and course endpoints inherit the collection's access token.

The realm import configures the Postman client for Postman's desktop (`https://oauth.pstmn.io/v1/callback`) and web (`https://oauth.pstmn.io/v1/browser-callback`) callback URLs with PKCE. The backend service account has `manage-users` to provision and enable/disable identities, plus `query-users` and `view-users` to find and read test accounts. At backend startup, enabled synchronization (`KEYCLOAK_SYNC_TEST_USERS=true`) imports Keycloak users whose usernames start with `test-` into the application database; this includes the imported `test-student` account and other test accounts created in the realm. If Keycloak reports `invalid_redirect_uri`, make sure Postman's configured callback URL exactly matches one of the configured URLs. Keycloak imports realms on first initialization; an existing persistent Keycloak database may not pick up changes to the import file. In that case update the client and its service-account role in the Keycloak Admin Console, or recreate only disposable local Keycloak data after backing up anything you need.

### Environment Configuration

Swagger UI and OpenAPI endpoints are enabled by default for development. To disable them in production environments, set the following properties in `application.yaml` or via environment variables:

```yaml
springdoc:
  api-docs:
    enabled: false
  swagger-ui:
    enabled: false
```

---

## Getting Started

### Prerequisites

- Java 21 (Eclipse Temurin recommended)
- Docker Desktop with Docker Compose v2
- PowerShell on Windows, or a POSIX-compatible shell on macOS/Linux

### 1. Configure the local environment

Create a root-level `.env` from the example if you do not already have one, then replace placeholder values with local credentials. Do not commit `.env`.

PowerShell:

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

macOS/Linux:

```bash
test -f .env || cp .env.example .env
```

Docker Compose reads this file automatically. When the backend runs on the host, the `local` Spring profile also loads the root `.env` via `../.env` from the `backend` directory.

### 2. Start the supporting services

Run PostgreSQL, Keycloak, Mailpit, RabbitMQ, Redis, and MinIO:

```bash
docker compose up -d postgres keycloak mailpit rabbitmq redis minio
```

Wait for the services with health checks to become healthy:

```bash
docker compose ps
```

### 3. Run the backend on your machine

From the `backend` directory, start Spring Boot with the `local` profile.

PowerShell:

```powershell
Set-Location backend
.\mvnw.cmd -Dspring-boot.run.profiles=local spring-boot:run
```

macOS/Linux:

```bash
cd backend
./mvnw -Dspring-boot.run.profiles=local spring-boot:run
```

The Maven wrapper downloads the required Maven version; a separate Maven installation is not needed. The backend runs on the host at `http://localhost:8080`, while its dependencies continue running in Docker.

### Run the entire stack in Docker

To build and run the backend and all supporting services as containers instead:

```bash
docker compose up -d --build
```

This uses the `docker` Spring profile and the Compose service hostnames. It does not enable the optional local test-data seed.

### Stack overview

| Component | Local address | Purpose |
| :--- | :--- | :--- |
| Spring Boot backend | `http://localhost:8080` | REST API, authentication, and application logic |
| PostgreSQL | `localhost:5432` | Learnova application database and Keycloak database |
| Keycloak | `http://localhost:8081` | Identity provider; issues JWTs used by the API |
| Mailpit | SMTP `localhost:1025`; UI `http://localhost:8025` | Captures development email without sending it externally |
| RabbitMQ | AMQP `localhost:5672`; management UI `http://localhost:15672` | Message broker for asynchronous email processing |
| Redis | `localhost:6379` | Shared rate-limit counters |
| MinIO | API `http://localhost:9000`; console `http://localhost:9001` | S3-compatible local object storage for attachments |

The backend validates Keycloak access tokens, stores application data in PostgreSQL, and uses Flyway to manage the schema. RabbitMQ and Mailpit handle development email flows, Redis stores rate-limit state, and MinIO stores uploaded files. Docker Compose provides these dependencies for both host-based backend development and the fully containerized setup.

To follow application logs in the fully containerized setup:

```bash
docker compose logs -f learnova-backend
```

---

## Database Migrations (Flyway)

Learnova uses **Flyway** for automated, version-controlled database schema migrations across development, testing, and production environments.

Hibernate is intentionally configured with `ddl-auto: validate` so that Flyway is the single source of truth for the schema, while Hibernate ensures application entity mappings stay strictly synchronized.

### Migration Script Naming Convention

Migration scripts are stored in:
`backend/src/main/resources/db/migration`

Scripts must strictly follow the Flyway versioning pattern:

```text
V<Version>__<Description>.sql
```

- **`V`**: Prefix denoting a versioned migration.
- **`<Version>`**: Numeric version (e.g. `1`, `2`, `2.1`). Flyway applies migrations in ascending version order.
- **`__`**: Exactly **two underscores** as the separator.
- **`<Description>`**: Brief description in lowercase with words separated by underscores (e.g., `create_course_table`).
- **`.sql`**: Standard SQL file extension.

*Example:* `V1__create_course_table.sql`

### How to Add a New Migration

1. Create a new `.sql` file in `backend/src/main/resources/db/migration/` using the next version number:

   ```bash
   touch backend/src/main/resources/db/migration/V2__add_instructor_column.sql
   ```

2. Write standard PostgreSQL DDL statements:

   ```sql
   ALTER TABLE course ADD COLUMN instructor VARCHAR(255);
   ```

3. Update the corresponding JPA entity class if applicable.
4. Run `./mvnw test` to verify that Flyway executes the migration against the test database and Hibernate validation succeeds.

### Tracking and Failure Handling

- **Execution Tracking:** Flyway maintains a `flyway_schema_history` table in PostgreSQL. It records the version, description, execution timestamp, and a **checksum** of each applied script. Previously applied migrations are never re-run.
- **Checksum Integrity:** Never alter an existing migration script after it has been merged or applied. Flyway compares checksums on application startup and will fail to boot if a mismatch is detected.
- **Formatting Existing Migrations:** Formatting V1–V4 changes their checksums. Databases that already applied the previous versions must have their Flyway checksums reconciled through the deployment process before starting the updated application.
- **Failure Handling:** If a migration script contains invalid SQL or fails during execution, Spring Boot immediately halts context initialization. The database will not be left in an unversioned state, and the application will not serve traffic until the migration error is resolved.

---

## Testing

Run the full test suite (including Testcontainers integration tests):

```bash
cd backend
./mvnw test
```

### Local test data

To start the local stack and populate its database, run this from the repository root:

```bash
docker compose --profile local-seed up -d
```

The `local-seed` profile starts a one-shot service that waits for the required database tables and the synchronized Keycloak accounts `test-instructor` and `test-student` before running the seed. It adds approximately 960 records across 40 courses, 240 lessons, enrollments, lesson progress, ratings, quizzes, questions, and answer options. All generated course and learning content is in English. The seed is idempotent and can be run again without duplicating those records.

The seed service is excluded from a regular `docker compose up`. It is intended for local development only and is not a Flyway migration or an application startup hook. Do not enable this profile against production data. To seed an already-running local stack manually from PowerShell, run `.\backend\scripts\seed-test-data.ps1`.

## API Rate Limiting

Requests to `/api/v1/**` are rate limited using a configurable fixed window (`RATE_LIMIT_WINDOW`, default `1m`). Authenticated requests are limited per user, public `POST /api/v1/users` registrations per client IP, and other anonymous requests per client IP. The default limits are 100, 10, and 60 requests per window respectively; configure them with `RATE_LIMIT_AUTHENTICATED_PER_MINUTE`, `RATE_LIMIT_PUBLIC_PER_MINUTE`, and `RATE_LIMIT_ANONYMOUS_PER_MINUTE`. Rejected requests receive HTTP `429 Too Many Requests` and a `Retry-After` header.

Redis is the rate-limit store in all environments and uses atomic counters so limits are consistent across application instances. The Docker Compose stack starts Redis and waits for it to be healthy before starting the backend. The rate limiter fails explicitly if Redis cannot return a decision; it does not silently bypass limits. Client IP is taken from the servlet connection, not untrusted forwarding headers; configure a trusted proxy to provide accurate client addresses behind a proxy.

All Compose image names and tags are configurable independently in `.env`, for example `KEYCLOAK_IMAGE_NAME` and `KEYCLOAK_IMAGE_VERSION`. The backend build-stage images (`MAVEN_*` and `JAVA_RUNTIME_*`) and the resulting application image (`LEARNOVA_BACKEND_*`) follow the same convention.

## Continuous Integration and Container Image

The GitHub Actions workflow runs on pushes to `main` and version tags matching `v*`. It builds and tests the backend, runs PMD checks, then publishes the Docker image to `ghcr.io/<owner>/learnova`. PMD rules are defined in `backend/config/pmd/ruleset.xml`, and any violations fail the Maven `verify` phase.

Each published image has a `sha-<commit-sha>` tag; version-tag pushes also receive the matching release tag (for example, `v1.2.3`). The workflow verifies that the image can be pulled by digest and that the registry manifest matches the generated SHA-256 digest. The tags and digest are reported in the workflow run summary.

To allow unauthenticated pulls, change the GHCR package visibility to **Public** in the package settings. Private packages remain pullable by users and workflows with package read access.

---

## Code Style & Formatting (Spotless & EditorConfig)

Learnova enforces consistent code style and formatting across all machines and IDEs using **Spotless** and **EditorConfig**.

- **`.editorconfig`**: Synchronizes basic editor rules (indentation style, tab width, trailing whitespace, line endings) across IDEs such as VS Code and IntelliJ IDEA.
- **Spotless (`spotless-maven-plugin`)**: Enforces idiomatic Java formatting (Palantir Java Format with 4-space indentation, unused import removal, and clean record/annotation layout) and formats Flyway SQL migrations with Prettier and `prettier-plugin-sql`.

### Verify Formatting (CI Check)

To verify that all files comply with the formatting rules without modifying them:

```bash
cd backend
./mvnw spotless:check
```

If any files violate the style guidelines, this command will report the discrepancies and fail the build.

### Auto-Format Codebase

To automatically format Java source files and Flyway SQL migration scripts:

```bash
cd backend
./mvnw spotless:apply
```

### Git Pre-Commit Hook (Secret Check and Formatting)

A shared Git pre-commit hook is provided in `.githooks/`. It blocks staged `.env` files (except `.env.example`) and checks staged additions for common hard-coded credential assignments and private-key markers. It then formats only staged Java and SQL files under `backend/`; unstaged edits in those files are preserved.

The hook requires Bash and the Maven wrapper. Activate it once from the project root:

```bash
git config core.hooksPath .githooks
```
