# Contributing to Favorite Places

First off, thank you for considering contributing to **Favorite Places**! It's contributions like yours that make open-source a fantastic space to learn, inspire, and build high-quality mobile experiences.

---

## 📜 Code of Conduct

By participating in this project, you agree to uphold our community guidelines:
- Be respectful, inclusive, and welcoming to all contributors.
- Provide constructive, empathetic feedback on pull requests and issues.
- Prioritize code quality, user privacy, and local-first architecture principles.

---

## 🛠️ How Can I Contribute?

### 1. Reporting Bugs
Before submitting a new bug report, please check the [Issues](../../issues) tab to verify if the issue has already been reported.

When filing a bug report, please include:
- **A clear, descriptive title.**
- **Step-by-step instructions to reproduce the behavior.**
- **Expected vs. actual behavior.**
- **Environment & Device Specs:** Flutter version (`flutter doctor -v`), Target Platform (Android/iOS version, physical device vs. emulator).

### 2. Requesting Features
Feature requests and architectural proposals are always welcome! Open an issue tagged with `enhancement` and detail:
- The core problem or use case your feature addresses.
- Your proposed implementation or UI layout design.

---

## 💻 Local Development Setup

Follow these steps to get your local environment ready for contribution:

1. **Fork and Clone the Repository:**
   ```bash
   git clone https://github.com/YOUR-USERNAME/Favorite-Places.git
   cd Favorite-Places
   ```

2. **Install Dependencies:**
   ```bash
   flutter pub get
   ```

3. **Verify Environment Setup:**
   ```bash
   flutter doctor
   ```

4. **Run Static Code Analysis:**
   Ensure your local codebase adheres to established lint rules before adding features:
   ```bash
   flutter analyze
   ```

---

## 📐 Architecture & Coding Standards

To maintain consistency across the project, please follow these guidelines:

* **State Management:** Keep business logic, SQLite updates, and file storage routines inside Riverpod providers (`lib/providers/`).
* **UI Separation:** Keep screens (`lib/screens/`) and reusable widgets (`lib/widgets/`) clean and focused purely on layout rendering.
* **Core Math & Utilities:** Place pure functions, mathematical algorithms (such as Web Mercator tile calculations), and HTTP handlers inside `lib/core/`.
* **Code Formatting:** Format all code using standard Dart formatting prior to committing:
  ```bash
  dart format .
  ```

---

## 🔀 Pull Request Process

1. **Create a Dedicated Branch:**
   ```bash
   # For new features
   git checkout -b feature/your-feature-name

   # For bug fixes
   git checkout -b fix/issue-description
   ```

2. **Commit Message Format:**
   We enforce clear, descriptive commit messages adhering to Conventional Commits:
   - `feat: add waze navigation launcher`
   - `fix: resolve tile snapshot fallback timeout`
   - `docs: update setup steps in README`
   - `refactor: optimize database query in provider`

3. **Submit Your PR:**
   - Push your branch to your GitHub fork (`git push origin feature/your-feature-name`).
   - Open a Pull Request targeting the `main` branch.
   - Fill out the PR template, including a description of changes and before/after screenshots for visual UI updates.
   - Reference any relevant open issues (e.g., `Closes #12`).
