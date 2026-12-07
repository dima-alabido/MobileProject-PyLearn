# PyLearn - تعلّم لغة بايثون

An Arabic mobile application that teaches the Python programming language through short lessons, code examples and quizzes, with progress tracking for students and a management side for admins.

**Course:** CS 526 - Mobile Application Programming
**University:** Imam Abdulrahman Bin Faisal University (IAU), College of Computer Science and Information Technology (CCSIT)
**Instructor:** Amal Alhajri
**Repository:** https://github.com/dima-alabido/MobileProject-PyLearn

## Team

| Student | Part |
|---|---|
| Zahra | Accounts and personal settings |
| Welaya | User home and Python lessons |
| Dima | Quizzes, scores and progress |
| Fatimah | Admin dashboard, users and reports |
| Kawthar | Admin content management |

## Features

**Student side**
- Sign up, log in, forgot/change password, edit profile, settings, help and support, log out
- Browse Python lessons by category, view lesson details and code examples, favorites, mark lessons as completed
- Take quizzes, see the score, review correct and incorrect answers
- Track learning progress: completed lessons, average score, latest attempts

**Admin side**
- Dashboard with statistics, user management (activate/deactivate accounts), reports
- Manage categories, lessons, quizzes and quiz questions, publish content, send notifications

## Technologies

- Flutter and Dart
- SQLite through the `sqflite` package (`sqflite_common_ffi_web` for web)
- Password hashing with Argon2id (`cryptography` package)
- `material_ui` for the interface (Arabic, right-to-left)

## Repository structure

```
pylearn/
├─ lib/
│  ├─ main.dart                     App entry point: initializes SQLite (web too) and runs the app
│  │
│  ├─ database/
│  │   └─ database_helper.dart      The single SQLite database (pylearn.db): creates the 11 tables,
│  │                                default admin accounts, and user operations
│  │
│  ├─ auth/                         Accounts and personal settings (Zahra)
│  │   ├─ welcome_page.dart         First screen: login or sign up
│  │   ├─ login_page.dart           Login for students and admins
│  │   ├─ signup_page.dart          Student registration
│  │   ├─ forgot_password_page.dart Password recovery
│  │   ├─ profile_page.dart         Student profile and menu
│  │   ├─ edit_profile_page.dart    Edit name and email
│  │   ├─ change_password_page.dart Change password
│  │   ├─ settings_page.dart        App settings
│  │   ├─ help_support_page.dart    Help and support
│  │   └─ services/
│  │       ├─ auth_service.dart     Register and login logic
│  │       └─ password_service.dart Argon2id hashing and verification
│  │
│  ├─ lessons/                      User home and Python lessons (Welaya)
│  │   ├─ student_home_page.dart          Student home: dashboard, quick cards, bottom navigation
│  │   │                                  (also opens the quizzes and quiz progress)
│  │   ├─ student_categories_page.dart    Lesson categories
│  │   ├─ student_lessons_page.dart       Lessons of a category
│  │   ├─ student_lesson_details_page.dart Lesson details, code example, favorite, mark as completed
│  │   ├─ student_favorites_page.dart     Favorite lessons
│  │   └─ student_progress_page.dart      Completed lessons
│  │
│  ├─ quiz/                         Quizzes, scores and progress (Dima)
│  │   ├─ quiz_models.dart          QuizItem, QuizQuestion, Attempt, AnswerReview, ProgressSummary
│  │   ├─ quiz_repository.dart      SQLite operations: load quizzes/questions, save attempt and score,
│  │   │                            review, progress
│  │   ├─ quiz_list_screen.dart     List of published quizzes
│  │   ├─ quiz_screen.dart          Questions and answer selection
│  │   ├─ result_screen.dart        Score and percentage
│  │   ├─ review_screen.dart        Correct and incorrect answers
│  │   └─ progress_screen.dart      Completed lessons, average score, latest attempts
│  │
│  ├─ admin/                        Admin dashboard, users and reports (Fatimah)
│  │   ├─ admin_dashboard.dart      Dashboard with statistics and quick actions
│  │   ├─ users_page.dart           User management
│  │   └─ reports_page.dart         Reports and statistics
│  │
│  └─ admin_content/                Admin content management (Kawthar)
│      ├─ models.dart               LessonCategory, Lesson, Quiz, Question
│      ├─ content_repository.dart   SQLite operations for categories, lessons, quizzes, questions,
│      │                            notifications, and the student side (favorites, completed lessons)
│      ├─ common.dart               Shared colors and widgets for the admin screens
│      ├─ categories_page.dart      Manage lesson categories
│      ├─ lessons_pages.dart        Add, edit, delete and publish lessons
│      ├─ quizzes_pages.dart        Create, edit, delete and publish quizzes
│      ├─ questions_pages.dart      Add, edit and delete quiz questions
│      └─ notification_page.dart    Review and delete sent notifications
│
├─ test/                            Widget tests
├─ android/                         Android platform files (generated by Flutter, not edited)
├─ pubspec.yaml                     Packages and project settings
├─ analysis_options.yaml            Dart lint rules
└─ README.md                        This file
```

### Root folders and files: which ones are needed?

| Folder / file | Needed? | What it is |
|---|---|---|
| `lib/` | Required | All the application code. This is where the team works. |
| `pubspec.yaml` | Required | Packages (such as sqflite) and project settings. |
| `pubspec.lock` | Keep | Locks exact package versions so everyone gets the same ones. |
| `android/` | Required | Android platform files; needed to run on an emulator or phone. Not edited. |
| `ios/`, `windows/`, `linux/`, `macos/`, `web/` | Not in the repository | Platform folders we do not use (the app targets Android only). `flutter create .` can generate them if ever needed. |
| `test/` | Optional | Tests. |
| `analysis_options.yaml` | Optional | Code style (lint) rules. |
| `.gitignore` | Required for Git | Tells Git which generated files not to upload. |
| `README.md` | Required | This file. |

## Database (SQLite)

One database, `pylearn.db`, opened by `DatabaseHelper.instance`. Tables:

`users`, `categories`, `lessons`, `quizzes`, `questions`, `notifications`, `user_notifications`, `favorites`, `progress`, `results`, `result_answers`

## How to work with this repository (step by step)

### Before you start (one time only)
Make sure you have these installed on your computer:
- Flutter and VS Code with the Flutter extension (run `flutter doctor` to check)
- [Git](https://git-scm.com) and a GitHub account (accept the invitation to this repository)
- Android Studio with an Android emulator (**Device Manager**), or an Android phone with USB debugging

### Step 1: Clone the repository
1. Copy the repository link: `https://github.com/dima-alabido/MobileProject-PyLearn.git` (you can also get it from the green **Code** button on the repository page).
2. Open VS Code, then press `Ctrl+Shift+P` and type **Git: Clone**.
3. Paste the link, press Enter, and choose a folder on your computer where the project will be saved.
4. When VS Code asks "Would you like to open the cloned repository?", click **Open**.

You now have a full copy of the project on your computer.

### Step 2: Install the packages
1. In VS Code open a terminal: **Terminal > New Terminal**.
2. Run:

```
flutter pub get
```

If the `android/` folder is missing, run `flutter create .` once before this command. It generates it and keeps our code.

### Step 3: Run the app
1. Start the Android emulator from Android Studio (**Device Manager**), or connect your phone.
2. In the VS Code terminal run:

```
flutter run
```

3. Wait until the app opens on the emulator.

### Step 4: Create your own branch (first time only)
Do not work directly on `main`. Create a branch for your part:
1. Press `Ctrl+Shift+P` and type **Git: Create Branch**.
2. Name it after your part, for example `feature/quiz`, `feature/auth`, `feature/lessons`, `feature/admin` or `feature/admin-content`.

### Step 5: Work on your part
1. Edit only the files in your own folder under `lib/` (see the table above).
2. Save the file, then press `r` in the terminal where the app is running. Your change appears immediately on the emulator (Hot Reload). Press `R` for a full restart.

### Step 6: Commit your work
A commit saves a snapshot of your changes on your computer.
1. Click the **Source Control** icon on the left of VS Code (the branch icon).
2. Write a short message in the box (for example `add quiz review screen`).
3. Click **Commit**. If VS Code asks to stage changes, choose **Yes** (or **Always**).

### Step 7: Push your branch to GitHub
- First time for this branch: click **Publish Branch**.
- After that: click **Sync Changes** (or **Push**).

### Step 8: Open a Pull Request
1. On GitHub, you will see **Compare & pull request** for your branch. Click it.
2. Write a short description and click **Create pull request**.
3. Another team member reviews it, then clicks **Merge**.

### Every day after that
1. Switch to `main` (bottom-left corner of VS Code) and click **Sync Changes** to download the team's work.
2. Switch back to your branch (or create a new one for the next feature).
3. Merge the updated `main` into your branch (`Ctrl+Shift+P > Git: Merge Branch > main`) so you work on the latest code.
4. Repeat Steps 5 to 8.

### Rules
- Each member works only in her own folder.
- Shared files (`lib/main.dart`, `pubspec.yaml`, `lib/database/database_helper.dart`) are edited by one person only. If you need a change there, ask her.
- Adding a package: tell the team first, then run `flutter pub add <package>` (this edits `pubspec.yaml`).
- If you need a new database table or column, ask the person responsible for the database file so everyone uses the same schema.
- Do not commit generated folders such as `build/` or `.dart_tool/` (`.gitignore` excludes them).
- Commit small changes often, with clear messages.

### If you get a merge conflict
It happens when two people edit the same lines. VS Code shows the conflict with the options **Accept Current Change**, **Accept Incoming Change** or **Accept Both**. Choose the correct one, save the file, commit, and ask the team if you are not sure.

---

# Note for the team (not part of the README, delete before submission)

Issues found when the parts were put together:

1. **Fatimah: users and reports pages use hard-coded data.** `admin/users_page.dart` has a fixed list of fake users and `admin/reports_page.dart` has fixed chart values. They must read from the `users`, `results` and `progress` tables, and activating/deactivating must update `users.is_active`.
2. **`lessons/` depends on `admin_content/`.** The student pages use `ContentRepository` and the models from `lib/admin_content/`. This works, but if you want a cleaner structure, move `content_repository.dart` and `models.dart` to a shared folder (for example `lib/data/`) and update the imports. Do it once, by one person.
3. **Quizzes appear only after publishing.** A quiz is shown to students only if the quiz and its lesson are both published and it has questions.
4. **Quiz progress is on the student home** (the two quiz cards). The old "completed lessons" page (`student_progress_page.dart`) is separate from the quiz progress page (`quiz/progress_screen.dart`). Consider merging them into one progress page.
5. **Android only.** The app is tested on an Android emulator or phone. Running on Chrome needs extra sqflite web setup and is not supported for now.
6. **Admin accounts.** Two default admins are created automatically (`fatimah@pylearn.com` and `zahra@pylearn.com`, password `12345678`). Change or remove them before submission.
7. **Tests** are minimal. Add real tests if the course requires them.
8. **Edit rules.** Only one person edits `main.dart`, `pubspec.yaml` and `database_helper.dart`.
9. **Do not upload `build/`, `.dart_tool/`, `.idea/`** (they made the project 184 MB and GitHub rejected it). `.gitignore` already excludes them, so use Git or upload only `lib/`, `test/`, `android/` and the root files.
