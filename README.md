# PyLearn - تعلّم لغة بايثون

An Arabic mobile application that teaches the Python programming language through short lessons, code examples and quizzes, with progress tracking for students and a management side for admins.

**Course:** CS 526 - Mobile Application Programming
**University:** Imam Abdulrahman Bin Faisal University (IAU), College of Computer Science and Information Technology (CCSIT)
**Instructor:** Amal Alhajri
**Section:** 9FS1, Group 3

## Team

| Student | Part |
|---|---|
| Dima | Quizzes, results and progress |
| Welaya | User home and Python lessons |
| Zahra | Login, sign up and account screens |
| Fatimah | Admin users and reports |
| Kawthar | Notifications and seed data |

## Features

**Student side**
- Sign up, log in, forgot/change password, edit profile, settings (notifications, dark mode), help and support, log out, delete (deactivate) account
- Browse Python lessons by category, view lesson details and code examples, favorites, mark lessons as completed
- Take quizzes, see the score, review correct and incorrect answers
- Track learning progress: completed lessons, average score, latest attempts
- Receive in-app notifications when new lessons or quizzes are published

**Admin side**
- Dashboard with statistics
- User management: search, filter, sort and deactivate accounts
- Reports with a selectable period (today, last 7 days, last 30 days, all time), summary cards, an activity chart and quiz/lesson statistics
- Manage categories, lessons, quizzes and quiz questions, publish content, review and delete sent notifications

## Technologies

- Flutter and Dart
- SQLite through the `sqflite` package (`sqflite_common_ffi_web` for web)
- Password hashing with Argon2id (`cryptography` package)
- `shared_preferences` for local settings (dark mode, notifications)
- `material_ui` for the interface (Arabic, right-to-left)

## Repository structure

```
pylearn/
├─ lib/
│  ├─ main.dart                      App entry point: opens the database and runs the app
│  ├─ app_theme.dart                 Light and dark mode, saved with shared_preferences
│  │
│  ├─ database/
│  │   ├─ database_helper.dart       The single SQLite database (pylearn.db, version 2): creates the
│  │   │                             11 tables, default admin accounts and user operations
│  │   └─ seed_service.dart          Loads the starter data from assets/pylearn_seed.json on first launch
│  │
│  ├─ auth/                          Accounts and personal settings
│  │   ├─ welcome_page.dart          First screen: login or sign up
│  │   ├─ login_page.dart            Login for students and admins
│  │   ├─ signup_page.dart           Student registration
│  │   ├─ forgot_password_page.dart  Password recovery
│  │   ├─ profile_page.dart          Student profile and menu
│  │   ├─ edit_profile_page.dart     Edit name and email
│  │   ├─ change_password_page.dart  Change password
│  │   ├─ settings_page.dart         Notifications, dark mode, privacy, about, delete account
│  │   ├─ help_support_page.dart     FAQs and contact form
│  │   └─ services/
│  │       ├─ auth_service.dart      Register and login logic
│  │       └─ password_service.dart  Argon2id hashing and verification
│  │
│  ├─ lessons/                       User home and Python lessons
│  │   ├─ student_home_page.dart             Student home and navigation
│  │   ├─ student_categories_page.dart       Lesson categories
│  │   ├─ student_lessons_page.dart          Lessons of a category
│  │   ├─ student_lesson_details_page.dart   Lesson details, code example, favorite, mark as completed
│  │   ├─ student_favorites_page.dart        Favorite lessons
│  │   └─ student_progress_page.dart         Completed lessons
│  │
│  ├─ quiz/                          Quizzes, scores and progress
│  │   ├─ quiz_models.dart           QuizItem, QuizQuestion, Attempt, AnswerReview, ProgressSummary
│  │   ├─ quiz_repository.dart       SQLite operations: load quizzes and questions, save an attempt
│  │   │                             (in a transaction), review and progress
│  │   ├─ quiz_list_screen.dart      List of published quizzes
│  │   ├─ quiz_screen.dart           Questions and answer selection
│  │   ├─ result_screen.dart         Score and percentage
│  │   ├─ review_screen.dart         Correct and incorrect answers
│  │   └─ progress_screen.dart       Completed lessons, average score, latest attempts
│  │
│  ├─ notifications/                 Student notifications
│  │   ├─ notifications_repository.dart   Loads notifications and marks them as read
│  │   └─ student_notifications_page.dart Notifications screen
│  │
│  ├─ admin/                         Admin dashboard, users and reports
│  │   ├─ admin_dashboard.dart       Dashboard with statistics and navigation
│  │   ├─ users_page.dart            User management (search, filter, sort, deactivate)
│  │   ├─ reports_page.dart          Reports, summary cards and activity chart
│  │   └─ reports_repository.dart    Calculates the report statistics for the selected period
│  │
│  └─ admin_content/                 Admin content management
│      ├─ models.dart                LessonCategory, Lesson, Quiz, Question
│      ├─ content_repository.dart    SQLite operations for categories, lessons, quizzes, questions,
│      │                             notifications and the student side (favorites, completed lessons)
│      ├─ common.dart                Shared colors and widgets for the admin screens
│      ├─ categories_page.dart       Manage lesson categories
│      ├─ lessons_pages.dart         Add, edit, delete and publish lessons
│      ├─ quizzes_pages.dart         Create, edit, delete and publish quizzes
│      ├─ questions_pages.dart       Add, edit and delete quiz questions
│      └─ notification_page.dart     Review and delete sent notifications
│
├─ assets/pylearn_seed.json          Starter data: categories, lessons, quizzes, questions,
│                                    notifications and a demo student account
├─ test/                             Widget tests
├─ android/                          Android platform files (generated by Flutter)
├─ pubspec.yaml                      Packages and project settings
├─ analysis_options.yaml             Dart lint rules
└─ README.md                         This file
```

### Root folders and files

| Folder / file | What it is |
|---|---|
| `lib/` | All the application code. |
| `assets/` | The seed data file loaded on the first launch. |
| `pubspec.yaml`, `pubspec.lock` | Packages, project settings and locked package versions. |
| `android/` | Android platform files, needed to run on an emulator or phone. |
| `linux/`, `macos/`, `web/` | Platform folders created by Flutter. The app is developed and tested on Android only. |
| `test/` | Tests. |
| `analysis_options.yaml` | Code style (lint) rules. |
| `.gitignore` | Tells Git which generated files are not uploaded. |

## Database (SQLite)

One database, `pylearn.db` (version 2), opened by `DatabaseHelper.instance` with foreign keys enabled. Tables:

`users`, `categories`, `lessons`, `quizzes`, `questions`, `notifications`, `user_notifications`, `favorites`, `progress`, `results`, `result_answers`

On the first launch, when the database is empty, `SeedService` loads the starter content from `assets/pylearn_seed.json`, so every device begins with the same lessons and quizzes. The data is stored locally on each device, so changes made on one device do not appear on another.

## How to run the app

Requirements: Flutter and VS Code with the Flutter extension (check with `flutter doctor`), and an Android emulator from Android Studio (**Device Manager**) or an Android phone with USB debugging.

1. Clone the repository (`Ctrl+Shift+P` in VS Code, then **Git: Clone**) and open the folder.
2. Open a terminal and install the packages:

```
flutter pub get
```

3. Start the emulator, then run:

```
flutter run
```

4. While the app runs, press `r` for Hot Reload or `R` for a full restart.

To start again from a clean database, use **Wipe Data** for the emulator in Device Manager. The starter data is loaded again on the next launch.

## Working with Git

1. Do not work directly on `main`. Create a branch for your part (`Ctrl+Shift+P`, then **Git: Create Branch**), for example `feature/quiz`.
2. Work only in your own folder under `lib/`.
3. Commit small changes often with clear messages, then **Publish Branch** or **Sync Changes**.
4. Open a Pull Request on GitHub. Another team member reviews it and clicks **Merge**.
5. Every day, update `main` first (**Sync Changes**) and merge it into your branch before you continue.

### Rules
- Shared files (`lib/main.dart`, `pubspec.yaml`, `lib/database/database_helper.dart`) are edited by one person only. Ask her if you need a change there.
- Tell the team before adding a package, then run `flutter pub add <package>`.
- If you need a new table or column, ask the person responsible for the database file so everyone uses the same schema.
- Do not commit generated files or folders such as `build/`, `.dart_tool/` or `ephemeral/`. Do not commit local settings such as the NDK version in `android/app/build.gradle.kts`.

### If you get a merge conflict
VS Code shows the conflict with the options **Accept Current Change**, **Accept Incoming Change** or **Accept Both**. Choose the correct one, save the file, commit, and ask the team if you are not sure.
