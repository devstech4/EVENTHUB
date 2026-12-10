# EventHub — Event Management & Registration Platform

Full-stack web application where organizations register, create events, build custom no-code event landing pages, configure free ticket categories and dynamic registration forms, publish public event links, and manage participants from a dashboard.

## Tech Stack & Rationale
- **Backend:** Java 21, Spring Boot 3.5.4 (Spring MVC, Spring Security 6, Spring Data JPA / Hibernate) — enforces server-side RBAC, CSRF protection, BCrypt password hashing, transactional capacity locking, and clean MVC separation.
- **Database:** MySQL (`eventhub_db`) — relational integrity across organizations, users, events, landing page sections, dynamic form fields, ticket categories, registrations, and submitted answers.
- **Frontend / Views:** JSP, JSTL, Bootstrap 5.3, Bootstrap Icons, Chart.js, QRCode.js — responsive multi-device UI rendered server-side with interactive drag-and-drop and live charts.
- **Email & Storage:** Spring Mail (Gmail SMTP / sandbox) with graceful fallback when unconfigured; local image upload storage under `uploads/` served via `/uploads/**`.

## Setup Steps (Local)
1. Create or ensure MySQL is running on port `3307` (see `src/main/resources/application.properties` or set `DB_USERNAME` / `DB_PASSWORD` from `.env.example`).
2. Copy `.env.example` values into your environment / IDE run configuration (optional `MAIL_USERNAME` and `MAIL_PASSWORD` for confirmation emails).
3. Run via Eclipse (`Tomcat v10.1 Server at localhost`, context root `/EventHub`) or Maven (`./mvnw spring-boot:run`).
4. Access the app at `http://localhost:8080/EventHub/`.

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

## Implemented Modules
1. **Organization Registration & Auth (`/organization/register`, `/login`, `/logout`):** Sign up with organization name, contact name, email, phone, password, logo upload, website, address, and description. Server-side ownership checks isolate each organization's events and registrations.
2. **Organization Dashboard (`/organization/dashboard`):** Total events created, active published events, total/active registrations, upcoming & past events, recent registrations table, chart, and quick Create Event button.
3. **Event Creation & Editing (`/organization/create-event`, `/organization/edit-event/{id}`):** Title, description, category, date, start/end time, mode (`ONLINE`/`OFFLINE`/`HYBRID`), venue/link, capacity, registration window, contact info, banner & logo uploads.
4. **No-Code Landing Page Builder & Preview (`/organization/events/{id}/landing-page`, `.../preview`):** 3 templates (`CLASSIC`, `MODERN`, `MINIMAL`), primary/accent colors, font selector, custom hero heading/highlights, banner/logo upload, add/edit/remove/show-hide sections (`About`, `Schedule`, `Speakers`, `Sponsors`, `Venue`, `FAQs`, `Contact`), up/down buttons + drag-and-drop reordering, and live preview before publishing.
5. **Dynamic Registration Form Builder (`/organization/events/{id}/form-builder`):** Add/edit/delete fields (`TEXT`, `TEXTAREA`, `EMAIL`, `PHONE`, `NUMBER`, `DROPDOWN`, `RADIO`, `CHECKBOX`, `DATE`), mandatory/optional toggle, custom options, client + server validation, embedded automatically on the public landing page.
6. **Ticket Categories & Capacity (`/organization/events/{id}/tickets`):** Multiple free ticket tiers (`General`, `Student Pass`, `VIP`), per-tier quantity, overall event limit, registration start/end dates, manual close toggle, and automatic lock/stop when sold out or expired.
7. **Publishing & Public Link (`/event/{slug}` and `/events/page/{slug}`):** Readable public URLs open to visitors without login; publish/unpublish and close/reopen registration controls.
8. **Participant Registration & QR Pass (`/events/{id}/register-custom`, `/registration-success/{id}`):** Persists chosen ticket category + all dynamic answers, generates unique `EH-...` registration code, sends confirmation email (when SMTP configured), supports guest 24-hour cancellation token links, and renders a downloadable QR code pass.
9. **Event Management Dashboard & CSV Export (`/organization/event-registrations/{id}`):** Per-event and per-ticket-category seat stats, registrations-over-time chart, search by name/email/phone/code, filter by ticket category & date, view answers, and export CSV.
10. **Admin Panel (`/admin/dashboard`, `/admin/users`, `/admin/events`, `/admin/pending-events`):** Platform-wide stats, user activation/deactivation, and event moderation.

## Test Credentials & Assumptions
- Register a new organization directly at `/organization/register`, or an attendee at `/register`.
- To test the Admin panel, update a user's role in MySQL: `UPDATE users SET role = 'ADMIN' WHERE email = 'your-email';`.
- **Assumptions:** All events are free (no payment gateway). Newly created events are approved immediately and published so organizers can share them right away while still allowing unpublish/close controls. If SMTP credentials (`MAIL_USERNAME` / `MAIL_PASSWORD`) are omitted locally, registrations complete normally and email dispatch is safely skipped.
