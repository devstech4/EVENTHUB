# EventHub — Event Management & Registration Platform

Full-stack web application where organizations register, create events, build custom no-code event landing pages, configure free ticket categories and dynamic registration forms, publish public event links, and manage participants from a dashboard.

## Table of Contents

- [Project Overview](#project-overview)
- [Objectives](#objectives)
- [Technology Stack](#technology-stack)
- [Core Modules](#core-modules)
- [Application Workflow](#application-workflow)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Environment Configuration](#environment-configuration)
- [Database Design](#database-design)
- [Security](#security)
- [Testing](#testing)
- [Feature Completion Checklist](#feature-completion-checklist)
- [Known Issues and Limitations](#known-issues-and-limitations)
- [Assumptions and Design Decisions](#assumptions-and-design-decisions)
- [Demo Credentials](#demo-credentials)
- [Deployment](#deployment)
- [Demo Video](#demo-video)
- [Evaluation Alignment](#evaluation-alignment)

---

## Project Overview

EventHub is an event management and registration platform. Organizations can create an account, manage their own events, configure event pages, define registration fields and free ticket categories, publish public event links, and manage participant registrations.

Visitors can open a published event page without signing in, submit the registration form, select an available ticket category, and receive a registration confirmation.

All registrations are free. Therefore, the application does not require a payment gateway.

The project is developed in response to the Addon Shareware Private Limited fresher hiring assignment. The assignment emphasizes a working end-to-end application, secure organization-level data access, a flexible landing-page builder, and a dynamic registration form builder.

## Objectives

- Provide secure registration and login for organizations.
- Keep each organization's events and participant data isolated.
- Allow organizations to create, edit, preview, publish, and manage events.
- Provide configurable event landing pages and registration forms.
- Manage free ticket categories and event capacity.
- Allow public visitors to register without creating an account.
- Give organizers tools to search, filter, review, and export participants.

## Technology Stack

| Layer | Technology | Purpose |
|---|---|---|
| Backend | Java 21 | Main application language |
| Backend framework | Spring Boot 3.5.4 | Application configuration and web development |
| Security | Spring Security | Authentication and authorization |
| Persistence | Spring Data JPA / Hibernate | Database access and ORM |
| Database | MySQL | Persistent relational data |
| Frontend | JSP, HTML, CSS, JavaScript | Server-rendered user interface |
| UI framework | Bootstrap 5 | Responsive layouts and UI components |
| Build tool | Maven | Dependency and build management |
| API / manual testing | Postman | Endpoint testing, where applicable |
| IDE | Eclipse / IntelliJ IDEA / VS Code | Development environment |

### Why this stack?

- **Java and Spring Boot:** provide a structured backend and commonly used enterprise application patterns.
- **Spring Security:** supports authentication and role-based access control.
- **Spring Data JPA and Hibernate:** reduce repetitive database code and map Java entities to relational tables.
- **MySQL:** is suitable for related data such as organizations, events, ticket categories, and registrations.
- **JSP and Bootstrap:** support server-rendered pages and responsive layouts.
- **Maven:** manages dependencies and provides repeatable project builds.

> Update this table if the actual project configuration differs. The database, framework, and library versions should match the versions in the repository.

## Core Modules

The assignment defines Modules 1–9 as core requirements. The platform-admin panel and items explicitly marked Bonus are optional.

| # | Module | Expected functionality | Priority |
|---:|---|---|---|
| 1 | Organization registration & authentication | Sign-up, login, logout, organization-specific access | Core |
| 2 | Organization dashboard | Event totals, active events, registrations, upcoming/past events, recent registrations | Core |
| 3 | Event creation | Event details, category, date/time, venue, mode, organizer and contact details, banner/logo | Core |
| 4 | Landing page builder | Page template, editable content, sections, appearance settings and preview | Core – highest emphasis |
| 5 | Dynamic registration form builder | Add/remove fields, field types, required/optional settings and validation | Core |
| 6 | Ticket categories & capacity | Free ticket categories, quantities, registration dates and remaining seats | Core |
| 7 | Publishing & public link | Unique event URL, public event page, publish/unpublish and close registration | Core |
| 8 | Participant registration | Save submitted answers, registration ID, ticket category and confirmation | Core |
| 9 | Event management dashboard | Registration statistics, participant details, search, filters and CSV export | Core |
| 10 | Platform admin panel | Manage organizations and events across the platform | Bonus |
| 11 | UI/UX | Responsive screens, validation, loading/empty/error states and clear navigation | Applies throughout |

### Landing page sections

The assignment suggests these configurable sections:

- About the Event
- Event Schedule
- Speakers / Guests
- Sponsors
- Venue Details
- FAQs
- Contact Information

Organizers should be able to add, remove, and reorder sections, customize basic colors/fonts, and preview the page before publishing.

### Registration field types

The assignment lists these field types:

- Short text
- Long text
- Email
- Phone
- Number
- Dropdown
- Radio
- Checkbox
- Date

File upload is a bonus item. Custom options should be supported for dropdown, radio, and checkbox fields.

## Application Workflow

1. An organization creates an account and signs in.
2. The organization opens its dashboard and creates an event.
3. The organizer enters event details and uploads event media.
4. The organizer configures the public landing page and previews it.
5. The organizer creates the registration form and marks fields required or optional.
6. The organizer creates free ticket categories and sets capacity and registration dates.
7. The organizer publishes the event and shares its public URL.
8. A visitor opens the public page, completes the form, selects a ticket category, and registers.
9. The application stores the registration and displays a confirmation.
10. The organizer reviews participant records and event statistics from the dashboard.

## Project Structure

The exact package and folder names may differ in the repository. A typical Spring Boot structure is:

```text
EventHub/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/eventhub/
│   │   │       ├── config/
│   │   │       ├── controller/
│   │   │       ├── dto/
│   │   │       ├── entity/
│   │   │       ├── repository/
│   │   │       ├── service/
│   │   │       └── EventHubApplication.java
│   │   └── resources/
│   │       ├── static/
│   │       │   ├── css/
│   │       │   ├── js/
│   │       │   └── images/
│   │       ├── templates/          # Use if the project uses a template engine
│   │       └── application.properties
│   └── test/
├── .env.example
├── .gitignore
├── pom.xml
└── README.md
```

Keep the README structure section synchronized with the actual source tree before submission.

## Prerequisites

Install the following software:

- JDK 21
- Maven (or use the Maven Wrapper if included)
- MySQL Server
- Git
- An IDE such as Eclipse, IntelliJ IDEA, or VS Code

Check the installations:

```bash
java -version
mvn -version
git --version
```

## Getting Started

### 1. Clone the repository

```bash
git clone <YOUR_GITHUB_REPOSITORY_URL>
cd EventHub
```

Replace the repository URL with the actual GitHub URL.

### 2. Create the database

Open MySQL Workbench or a MySQL terminal and run:

```sql
CREATE DATABASE eventhub_db;
```

If your project uses a different database name, use that name in the application configuration.

### 3. Configure database credentials

Set the database URL, username, and password in your local environment or application configuration. Do not commit real passwords or secrets.

Example Spring Boot properties:

```properties
spring.datasource.url=${DB_URL:jdbc:mysql://localhost:3306/eventhub_db}
spring.datasource.username=${DB_USERNAME:root}
spring.datasource.password=${DB_PASSWORD}
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=false
```

Use the schema-management strategy configured for your project. Do not use `ddl-auto=update` in production without reviewing the database migration approach.

### 4. Configure the application

Create your local environment configuration using the example below. If the project currently reads configuration only from `application.properties`, either configure those properties directly or add environment-variable support before relying on `.env` loading.

### 5. Build and run

Using Maven:

```bash
mvn clean install
mvn spring-boot:run
```

Or run the main Spring Boot application class from your IDE.

Open the local application at:

```text
http://localhost:8080
```

The port may differ if another port is configured in `application.properties`.

## Environment Configuration

Create a file named `.env.example` in the project root and commit that example file. Create a local `.env` file for actual values and add `.env` to `.gitignore`.

Example `.env.example`:

```dotenv
# Application
SERVER_PORT=8080

# MySQL
DB_URL=jdbc:mysql://localhost:3306/eventhub_db
DB_USERNAME=root
DB_PASSWORD=replace_with_local_password

# Email configuration (only if email confirmation is implemented)
MAIL_HOST=
MAIL_PORT=
MAIL_USERNAME=
MAIL_PASSWORD=
MAIL_FROM=

# File storage configuration (only if an external provider is used)
FILE_STORAGE_PROVIDER=local
FILE_STORAGE_LOCATION=uploads
```

**Important:** Spring Boot does not automatically load every `.env` file by default. Ensure the project or deployment environment actually loads these variables, or configure the values through `application.properties`, IDE run configuration, or deployment environment variables. Never commit real credentials.


## Database Schema (ER Diagram)
```mermaid
erDiagram
    USERS ||--o| ORGANIZATIONS : owns
    USERS ||--o{ EVENTS : organizes
    EVENTS ||--o{ EVENT_LANDING_SECTIONS : has
    EVENTS ||--o{ EVENT_FORM_FIELDS : defines
    EVENTS ||--o{ TICKET_CATEGORIES : offers
    EVENTS ||--o{ EVENT_REGISTRATIONS : receives
    TICKET_CATEGORIES ||--o{ EVENT_REGISTRATIONS : categorizes
    USERS ||--o{ EVENT_REGISTRATIONS : registers
    EVENT_REGISTRATIONS ||--o{ REGISTRATION_ANSWERS : submits
    EVENT_FORM_FIELDS ||--o{ REGISTRATION_ANSWERS : answers
```


## Database Design

The application uses a relational database because the main records have clear relationships. The following is a conceptual design based on the assignment. Adjust entity/table names and relationships to match the actual implementation.

| Entity / table | Purpose | Typical relationship |
|---|---|---|
| `organizations` | Organization profile and login details | One organization owns many events |
| `events` | Event information, dates, location, status and public slug | Belongs to one organization |
| `landing_page_sections` | Configurable content and ordering for an event page | Belongs to one event |
| `registration_fields` | Dynamic registration form field definitions | Belongs to one event |
| `ticket_categories` | Free ticket types, quantity and registration window | Belongs to one event |
| `registrations` | Participant registration and unique registration ID | Belongs to one event and one ticket category |
| `registration_answers` | Values submitted for dynamic form fields | Belongs to one registration and one form field |

### Relationship overview

```text
Organization
    |
    | 1-to-many
    v
   Event
    |
    |---- 1-to-many ---- LandingPageSection
    |
    |---- 1-to-many ---- RegistrationField
    |
    |---- 1-to-many ---- TicketCategory
    |
    |---- 1-to-many ---- Registration
                              |
                              | 1-to-many
                              v
                       RegistrationAnswer
```

Recommended data rules:

- Store passwords as secure hashes, never as plain text.
- Give each event a unique public slug.
- Give each registration a unique registration ID.
- Link every organizer-owned event to its organization.
- Check organization ownership on the server for every protected event and participant operation.
- Prevent registrations when a ticket category is full or its registration window has closed.
- Use appropriate foreign keys and indexes in the actual database schema.

## Security

Security is a core part of the assignment.

- Use Spring Security for authentication and authorization.
- Store passwords using a password encoder such as BCrypt.
- Restrict organization dashboards and management actions to authenticated users.
- Enforce organization ownership on the server, not only by hiding buttons in the UI.
- Validate user input on both client and server.
- Keep passwords, mail credentials, and other secrets outside source control.
- Ensure public visitors can access only published event pages and the intended registration flow.
- Avoid exposing private participant information through public endpoints.

## Testing

Run the project's automated tests with:

```bash
mvn test
```

Manually verify the main workflow before submission:

1. Register an organization.
2. Log in and log out.
3. Confirm that one organization cannot access another organization's events or registrations.
4. Create and edit an event.
5. Configure and preview the event landing page.
6. Add registration fields and test required-field validation.
7. Configure ticket categories, capacity, and registration dates.
8. Publish the event and open its public URL in a logged-out browser.
9. Register as a visitor and verify the confirmation.
10. Check participant details, search/filter behavior, and CSV export.

Record the actual automated tests and manual test results before submitting.

## Feature Completion Checklist

The checklist below is intentionally left unchecked until each item has been implemented and tested. Update it to reflect the real repository; do not mark a feature complete merely because its page or button exists.

### Core features

- [ ] Organization sign-up, login, and logout
- [ ] Server-side organization data isolation
- [ ] Organization dashboard and summary counts
- [ ] Event creation and editing
- [ ] Event banner and logo upload
- [ ] Landing page template and editable sections
- [ ] Landing page section add/remove/reorder
- [ ] Appearance customization and preview
- [ ] Dynamic registration form builder
- [ ] Field required/optional settings and validation
- [ ] Free ticket categories and capacity
- [ ] Registration start/end date enforcement
- [ ] Unique public event URL
- [ ] Publish, unpublish, and close registration
- [ ] Public visitor registration
- [ ] Unique registration ID and confirmation page
- [ ] Confirmation email
- [ ] Event registration statistics
- [ ] Participant list and participant details
- [ ] Participant search and filters
- [ ] CSV export
- [ ] Responsive layout and clear error/empty/loading states

### Bonus features

- [ ] Platform admin panel
- [ ] QR-code ticket
- [ ] Multiple landing page templates
- [ ] Drag-and-drop section ordering
- [ ] Registration-over-time chart
- [ ] File-upload registration field
- [ ] Automated tests for important workflows

## Known Issues and Limitations

Update this section with issues that are still present in the current build. Do not leave known problems undocumented.

- Add any unresolved authentication, authorization, or redirect issues here.
- Add any incomplete modules or validation limitations here.
- Add any deployment, email, or file-upload limitations here.
- If there are no known issues after testing, write: `No known issues at the time of submission.`

## Assumptions and Design Decisions

The following assumptions follow the assignment brief. Change them if the implementation makes a different choice.

1. All event registrations are free; no payment gateway is included.
2. Public visitors do not need an account to register for an event.
3. Only published events are available through public event links.
4. Each organization can manage only its own events and registrations.
5. Ticket categories are used to organize registrations and enforce capacity, not to collect payments.
6. The platform-admin panel and explicitly marked bonus items are optional.
7. Registration availability is controlled by ticket capacity and the configured registration start/end dates.
8. The relational database is MySQL for this implementation.

## Demo Credentials

Provide test credentials for the reviewer after creating dedicated demo accounts. Do not publish personal accounts or real user passwords.

| Account | Email / Username | Password |
|---|---|---|
| Organization demo | `<ADD_DEMO_ORGANIZATION_EMAIL>` | `<ADD_DEMO_PASSWORD>` |
| Platform admin (if implemented) | `<ADD_ADMIN_EMAIL>` | `<ADD_ADMIN_PASSWORD>` |

If the admin panel is not implemented, state `Not implemented`.

## Deployment

Add the deployed application URL after deployment:

**Live URL:** `<ADD_DEPLOYED_APPLICATION_URL>`

Before sharing the deployment:

- Configure production database credentials as environment variables.
- Configure email and file storage settings if those features are enabled.
- Confirm that secrets are not committed to Git.
- Test sign-up, login, event publishing, public registration, and organization-level access control on the deployed application.

## Demo Video

**Demo video:** `<ADD_UNLISTED_YOUTUBE_OR_LOOM_URL>`

The assignment requests a 3–5 minute walkthrough covering:

1. Organization sign-up
2. Create an event
3. Build and preview the landing page
4. Build the registration form
5. Configure ticket categories
6. Publish the event
7. Register as a public visitor
8. View participants and export the participant list

## Evaluation Alignment

The assignment evaluates the project out of 100 points, with up to 10 bonus points.

| Evaluation area | Weight |
|---|---:|
| Core functionality – Modules 1–9 | 40 |
| Landing page and form builder | 20 |
| Security and data handling | 10 |
| Code quality | 10 |
| Database design | 10 |
| UI/UX | 5 |
| Documentation and Git history | 5 |
| Bonus features | Up to +10 |

The assignment emphasizes that a smaller, reliable end-to-end implementation is better than a larger application with unfinished or broken features.

---

## Submission Notes

Before submitting the repository:

- [ ] Replace all placeholders in this README.
- [ ] Confirm the technology versions against `pom.xml` and the installed JDK.
- [ ] Update the project structure to match the real folders and packages.
- [ ] Update the database design to match the actual entities and relationships.
- [ ] Mark only implemented and tested features as complete.
- [ ] Add working demo credentials.
- [ ] Add the live deployment URL, if deployed.
- [ ] Add the 3–5 minute demo video URL.
- [ ] Commit `.env.example`, but never commit `.env` or real secrets.
- [ ] Make meaningful Git commits and provide reviewer access to the repository if it is private.

"""


