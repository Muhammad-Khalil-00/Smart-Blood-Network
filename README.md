#  Smart Blood & Emergency Donor Network

A production-oriented Flutter mobile application that connects blood donors, patients, hospitals, and emergency responders through a real-time, location-based platform. Built with **Flutter** + **Supabase** (Postgres, Auth, Realtime, Storage).

---

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Supabase Setup](#supabase-setup)
- [Environment Variables](#environment-variables)
- [Running the App](#running-the-app)
- [Database Schema](#database-schema)
- [Security](#security)
- [Roadmap / Bonus Features](#roadmap--bonus-features)

---

## Overview

Timely access to blood donors can be the difference between life and death during medical emergencies. This app gives patients and hospitals a centralized, real-time, location-aware way to find eligible donors, raise emergency requests, and manage the full donor lifecycle — registration, eligibility, donation history, and notifications.

## Features

###  Implemented (all core/required features)
- **Authentication** — Email/password sign up, login, logout, forgot password, session persistence (Supabase Auth)
- **Profile Management** — Edit full name & phone (`features/profile`)
- **Donor Registration** — Blood group, age, gender, city, GPS location, contact info, last donation date, availability toggle, medical eligibility
- **Emergency Blood Requests** — Blood group, units required, hospital details, notes, urgency level, live location sharing
- **Nearby Donor Search** — Filter by blood group + radius (km), sorted by distance (Haversine)
- **Hospital & Blood Bank Directory** — Browse, view contact info, save favorites
- **Donation History** — Past donations, next eligibility date (90-day rule), total count, achievement badges, **Log a Donation** form
- **Notifications** — In-app notification center + local push alerts; realtime subscription fires an alert whenever a new emergency request is inserted
- **User Dashboard** — Colorful gradient header, quick actions, active requests
- **Settings** — Notification preferences, dark mode, privacy toggle, availability toggle, **Change Password**, **Delete Account** (soft-delete request), Logout

###  Design
Every feature has its own accent color so the app doesn't feel monochrome while staying anchored to the blood-red brand: Donor = blue, Emergency = orange, Search = teal, Hospitals = purple, History = amber, Notifications = indigo, Settings/Account = grey. Login/Register use a gradient header with a frosted card form.

###  Bonus (intentionally skipped per project scope)
QR donor ID, AI-based matching, eligibility checker, offline support, multi-language, donation camp announcements.

## Tech Stack

| Layer            | Technology                                  |
|-------------------|----------------------------------------------|
| Framework         | Flutter 3.x (Dart 3.x)                        |
| Backend           | Supabase (PostgreSQL, Auth, Realtime)         |
| State Management  | Riverpod                                      |
| Location          | `geolocator`, `geocoding`, Google Maps        |
| Push Notifications| Firebase Cloud Messaging + `flutter_local_notifications` |
| Local Storage     | `shared_preferences`, `sqflite`               |
| Env Config        | `flutter_dotenv`                              |

## Architecture

The app follows a **feature-first clean architecture**:

```
Presentation (screens/widgets)
        ↓
   Providers (Riverpod)
        ↓
 Repositories / Services  →  Supabase (Postgres + Auth + Realtime)
        ↓
     Models
```

- **`core/services`** — Thin, testable wrappers around Supabase, GPS, and notifications. No UI logic lives here.
- **`core/services/*_repository.dart`** — One repository per domain entity (donor, request). Screens never call Supabase directly.
- **`providers/`** — Riverpod providers exposing streams/futures to the UI, so widgets stay declarative.
- **`models/`** — Plain Dart classes with `fromMap` / `toMap`, no Supabase types leak into the UI layer.
- **`features/`** — One folder per feature/screen group, so the codebase scales without a giant `screens/` dumping ground.

## Project Structure

```
lib/
├── core/
│   ├── constants/app_constants.dart      # table names, enums, app-wide values
│   ├── services/
│   │   ├── supabase_service.dart         # Supabase client singleton
│   │   ├── auth_service.dart             # sign up / in / out / reset
│   │   ├── location_service.dart         # GPS + distance calculation
│   │   ├── notification_service.dart     # local + stored notifications
│   │   ├── donor_repository.dart
│   │   └── request_repository.dart
│   └── theme/app_theme.dart
├── models/                               # UserProfile, Donor, BloodRequest, ...
├── providers/                            # Riverpod providers
├── features/
│   ├── splash/
│   ├── auth/screens/                     # login, register, forgot password
│   ├── dashboard/
│   ├── donor/                            # donor registration
│   ├── emergency_request/
│   ├── nearby_donors/
│   ├── hospitals/
│   ├── donation_history/
│   ├── notifications/
│   └── settings/
└── main.dart

supabase/
└── migrations/001_initial_schema.sql     # full schema + RLS policies
```

## Getting Started

### Prerequisites
- Flutter SDK ≥ 3.3
- A Supabase project (free tier is enough)
- Android Studio / Xcode for platform builds

### Installation

```bash
flutter pub get
```

## Supabase Setup

1. Create a project at [supabase.com](https://supabase.com).
2. Go to **SQL Editor** and run, in order:
   - `supabase/migrations/001_initial_schema.sql` — creates all tables, indexes, triggers, and Row Level Security policies
   - `supabase/migrations/002_account_deletion.sql` — adds the `deletion_requested` flag used by Settings → Delete Account
3. Go to **Settings → API Keys** and copy:
   - **Project URL**
   - **Publishable (anon) key**
4. (Optional) Enable **Authentication → Providers** for email confirmation settings.
5. (Optional) Create a **Storage** bucket named `avatars` if you want profile picture uploads.

## Environment Variables

Copy the example file and fill in your own project's values:

```bash
cp .env.example .env
```

```env
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your_publishable_key_here
```

>  **Never commit `.env`** (it's already in `.gitignore`) and **never** put the Supabase **secret key** in this file or anywhere in the Flutter app. The secret key bypasses Row Level Security and belongs only on a trusted server (e.g. a Supabase Edge Function), never in a mobile client.

## Running the App

```bash
flutter run
```

To build a release APK:

```bash
flutter build apk --release
```

## Database Schema

| Table               | Purpose                                              |
|---------------------|-------------------------------------------------------|
| `profiles`           | 1:1 with `auth.users`, holds name/email/role         |
| `donors`             | Donor-specific fields (blood group, eligibility, GPS)|
| `blood_requests`     | Emergency requests raised by patients/hospitals      |
| `request_responses`  | Which donor accepted/declined which request          |
| `donations`          | Donation history per donor                            |
| `hospitals` / `blood_banks` | Directory data                                 |
| `favorites`          | User-saved hospitals/blood banks                     |
| `notifications`      | In-app notification feed                              |

Full DDL, indexes, and RLS policies live in [`supabase/migrations/001_initial_schema.sql`](./supabase/migrations/001_initial_schema.sql).

## Security

- **Row Level Security (RLS)** is enabled on every table. The Flutter app authenticates end users via Supabase Auth and only ever uses the **anon/publishable key** — it can never read or write data a policy doesn't explicitly allow.
- Donor personal data (contact number, exact GPS) is only readable by other **authenticated** users, never anonymous/public traffic.
- Password reset uses Supabase's built-in secure email flow — no custom token handling.
- Sensitive config (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) is loaded from `.env` at runtime and excluded from version control.

## Roadmap / Bonus Features

- [ ] AI-based donor-request matching (score by distance + recency + eligibility)
- [ ] QR-code donor ID card for quick hospital verification
- [ ] Blood donation eligibility checker (questionnaire-based)
- [ ] Offline-first request queue via `sqflite`
- [ ] Multi-language UI (Urdu/English toggle)
- [ ] Blood donation camp announcements feed

---

Built with  using Flutter & Supabase.
