# 🎓 Student Manager - Portfolio Edition

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com/)
[![Hive](https://img.shields.io/badge/Hive-Database-blue?style=for-the-badge)](https://pub.dev/packages/hive)

A high-end, **Offline-First** Student Information System built with Flutter, localized for the **Kerala Education System**. This app demonstrates advanced persistence, synchronization, and premium UI concepts.

## 🚀 Key Features

- **🏠 Modern Dashboard**: Real-time stats (Total Students) with a premium Royal Blue & Slate aesthetic.
- **☁️ Cloud Sync**: Automatic bidirectional synchronization with **Firebase Firestore** (Last-write-wins strategy).
- **📦 Offline-First**: Instant data loading using **Hive** local NoSQL database. No internet? No problem.
- **📸 Profile Photos**: Support for student profile pictures with local persistence (Saved even if deleted from gallery).
- **🎬 Cinematic UI**: Profile detail pages with cinematic blurred background effects and smooth transitions.
- **📍 Kerala Localization**: Specific support for school levels (LP, UP, HS, Plus One, Plus Two) and hierarchical stream selection (Biology, Computer Science, etc.).
- **🔍 Advanced Search**: Real-time search by name/ID and multi-filter bottom sheet (Course, Blood Group, Age).
- **🌑 Light/Dark Mode**: Fully dynamic theme support using Slate-inspired designs.

## 🛠️ Technical Stack

- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Local Database**: [Hive](https://pub.dev/packages/hive)
- **Cloud Database**: [Cloud Firestore](https://firebase.google.com/docs/firestore)
- **Animations**: [AnimateDo](https://pub.dev/packages/animate_do)
- **Theming**: Custom Material 3 "Royal Blue & Slate" Palette

## ⚙️ How to Setup

1. **Clone the project**
   ```bash
   git clone https://github.com/jafar1090/student_manager.git
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a Firebase project.
   - Add an Android app and download `google-services.json`.
   - Update Firestore rules to: `allow read, write: if true;` (for development).

4. **Run the App**
   ```bash
   flutter run
   ```

## 🧑‍💻 Author
**Ali Akbar**
[GitHub Profile](https://github.com/jafar1090)

---
*Developed as a professional portfolio showcase for Flutter Development.*
