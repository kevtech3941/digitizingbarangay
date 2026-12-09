# Digitizing Barangay Governance

A web-based system for planning, approving, monitoring and publishing a barangay's
programs, infrastructure projects, budgets and citizen feedback. Officials manage the
work; contractors report progress on their assigned projects; residents follow
projects, submit feedback and read announcements; the public sees approved projects
and spending on the Transparency Portal.

## Features

| Area | What it does |
|---|---|
| Programs & projects | Create, edit and track programs and projects; captain approval before they go live |
| Activities | Project milestones with photo documentation, daily accomplishment reports, weekly reports |
| Deadlines | Daily check that notifies owners and captains of due-soon and overdue items and marks overdue work *Delayed* |
| Budget | Budget lines per project/program; obligations, disbursements and reversals with limit checks |
| Documents | Validated uploads (resolutions, MOAs, purchase orders, reports) per project |
| GIS map | Projects plotted on a Leaflet map |
| Citizen feedback | Residents report issues; officials assign, reply and resolve; residents are notified |
| Barangay Official Website | Public website of the barangay, opened at the site's main address by anyone not signed in (also `/updates`; no account needed): announcements, projects, programs and on-site work in a social-media style; reactions (👍 ❤️ 🤗 😆 😮 😢) and resident comments that appear right away, with official replies and hiding by staff on *Resident Comments*; English / Filipino, bigger text, search, share. **About** page (`/about`): overview, history, location with map and boundaries, barangay officials, mission & vision, contact details and emergency hotlines, edited by staff on *About the Barangay* |
| Transparency Portal | Public, no sign-in: approved projects, programs, budgets and documents |
| Reports | Print-ready reports (projects, accomplishments, programs, documents, executive summary, budget, transactions, monthly finance, feedback) |
| Notifications | In-app notifications with an unread badge |
| Audit trail | Who did what, when and from where — every change, approval, sign-in, denied access and download. Entries are signed and chained, the database refuses edits and deletions, and a daily check detects any tampering |
| Announcements | Staff publish, edit, hide and archive notices that residents read on the Resident Portal (not managed by the administrator) |
| Administration | Users and roles, system settings, database backup/restore, error log |
| Error handling | One central handler: friendly error pages (404, 403, 500, 503…) with a reference code, JSON errors for API calls, every failure logged and searchable by the administrator; no technical details shown to users |

## Roles

Administrator · Barangay Captain · Secretary · Treasurer · Kagawad · Staff · Contractor · Resident.
What each role may do is stored in the `role_permissions` table — see
[docs/reference/PERMISSIONS.md](docs/reference/PERMISSIONS.md).

## Technology

- **Backend:** PHP 8 (no framework) — small MVC core in `app/Core`, PDO prepared statements
- **Database:** MySQL 5.7+ / MariaDB 10.4+
- **Web server:** Apache with `mod_rewrite` (XAMPP on Windows for development)
- **Frontend:** AdminLTE 3.2, Bootstrap 5.3, jQuery 3.7, Chart.js 4, DataTables 1.13, Leaflet 1.9, Font Awesome 6 (CDN)

## Quick start (XAMPP on Windows)

1. Copy the project to `C:\xampp\htdocs\DigitizingBarangayGovernance`.
2. Start **Apache** and **MySQL** in the XAMPP Control Panel.
3. Copy `.env.example` to `.env` and adjust the database settings if needed.
4. Run `setup.bat` (migrations, accounts with random passwords, sample data, folders).
5. Open <http://localhost/DigitizingBarangayGovernance/> and sign in with a credential from
   `storage\logs\seed_credentials.log`, then **delete that file**.

Full instructions, production deployment and scheduled tasks: [docs/INSTALLATION.md](docs/INSTALLATION.md).

## Deploying to a server

```
php scripts\package_release.php     build release\DigitizingBarangayGovernance-<date>.zip
php scripts\preflight.php           on the server: PASS / WARN / FAIL readiness check
```

The package leaves out `.env`, logs, backups, the audit key and development files. Follow
[docs/INSTALLATION.md §4](docs/INSTALLATION.md#4-production-deployment) and go live when the
preflight check shows no FAIL.

**cPanel hosting:** upload a `--flat` package with File Manager and import the database with
phpMyAdmin; no command line needed on the server. See [docs/DEPLOY-CPANEL.md](docs/DEPLOY-CPANEL.md).

**Vercel:** the `Dockerfile` runs the system on Vercel's Container Runtime, with a hosted MySQL
database and Vercel Blob for uploads. See [docs/DEPLOY-VERCEL.md](docs/DEPLOY-VERCEL.md).

## Documentation

| Document | Contents |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Layers, request lifecycle, folder structure, design decisions |
| [docs/MODULES.md](docs/MODULES.md) | Every module, its workflow and business rules |
| [docs/INSTALLATION.md](docs/INSTALLATION.md) | Installation, configuration, deployment, backups, scheduled tasks, troubleshooting |
| [docs/DEPLOY-CPANEL.md](docs/DEPLOY-CPANEL.md) | Deploying to cPanel shared hosting (File Manager, phpMyAdmin, cron) |
| [docs/DEPLOY-VERCEL.md](docs/DEPLOY-VERCEL.md) | Deploying to Vercel (container, hosted MySQL, Vercel Blob) |
| [docs/SECURITY.md](docs/SECURITY.md) | Authentication, authorization, input/output handling, uploads, audit |
| [docs/CODING-STANDARDS.md](docs/CODING-STANDARDS.md) | Conventions every change must follow, with a review checklist |
| [docs/CODE-REVIEW.md](docs/CODE-REVIEW.md) | Code review findings, what was fixed, and open recommendations |
| [docs/reference/ROUTES.md](docs/reference/ROUTES.md) | Every URL, its controller action and access rule *(generated)* |
| [docs/reference/DATABASE.md](docs/reference/DATABASE.md) | Every table and column *(generated)* |
| [docs/reference/PERMISSIONS.md](docs/reference/PERMISSIONS.md) | Role × module permission matrix *(generated)* |
| `docs/System-Architecture.docx`, `docs/Data-Flow-Diagrams.docx`, `docs/architecture-diagrams/` | Diagrams |
| `docs/Technical-Documentation.docx` | All of the above as one Word document |

Regenerate the three reference files after changing routes, controllers, migrations or permissions:

```
php scripts\generate_docs.php
```

## Project layout

```
app/
  Core/         Router, base Controller, Database (PDO), base Model
  Controllers/  One controller per module
  Helpers/      Auth, Audit, Notification, DeadlineMonitor, Upload, DatabaseBackup, Paginator, functions.php
  Views/        PHP templates (layouts/ + one folder per module)
assets/         CSS, JS, images
config/         app.php, database.php (read values from .env)
database/       migrations/, seeds/, migration runner, account tools
docs/           Documentation
routes/web.php  All routes
scripts/        CLI tools (deadline check, audit verification, documentation generator,
                asset build, image optimizer, deployment preflight, release package)
storage/        logs/, backups/ (not web-accessible)
uploads/        User uploads (scripts cannot execute here)
index.php       Front controller
```
