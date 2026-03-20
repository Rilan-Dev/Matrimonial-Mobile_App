# 💍 Matrimonial Mobile App

A modern, high-performance Flutter application for finding life partners, featuring real-time matching, premium subscriptions, and comprehensive profile management.

---

## 🚀 Overview

The Matrimonial Mobile App is a feature-rich platform designed to provide a seamless and secure experience for users seeking life partners. Built with Flutter and Supabase, it offers real-time updates, secure authentication, and a robust matching algorithm.

### 🌟 Key Features

- **🔐 Secure Authentication**: Integrated with Supabase Auth for email/password and social logins.
- **👤 Profile Management**: Comprehensive profile creation including religious details, family info, and lifestyle preferences.
- **📸 Photo Management**: Multi-photo upload support with image cropping and optimization.
- **🔍 Advanced Search**: Filter potential matches by age, religion, location, education, and more.
- **💖 Matching System**: Algorithm-based matching to suggest compatible profiles.
- **💳 Premium Subscriptions**: Integration with Razorpay for Basic, Premium, and Gold membership plans.
- **🌓 Dark/Light Mode**: Full theme support for enhanced user experience.
- **📱 Responsive UI**: Beautiful, responsive designs using Google Fonts (Poppins) and custom SVG icons.

---

## 🛠 Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (SDK ^3.6.0)
- **State Management**: [Riverpod](https://riverpod.dev/)
- **Backend-as-a-Service**: [Supabase](https://supabase.com/)
- **Navigation**: [GoRouter](https://pub.dev/packages/go_router)
- **Payments**: [Razorpay Flutter](https://pub.dev/packages/razorpay_flutter)
- **UI Components**: Shimmer, Lottie, CachedNetworkImage, Flutter SVG
- **Storage**: Flutter Secure Storage, Shared Preferences

---

## 🏗 Architecture

The project follows a **Feature-First Architecture**, ensuring modularity and scalability:

```text
lib/
├── core/               # Shared utilities, themes, and configuration
│   ├── config/         # App configuration & constants
│   ├── router/         # App routing logic (GoRouter)
│   ├── theme/          # App-wide theme data
│   └── utils/          # Global validators, extensions, and logger
├── features/           # Independent feature modules
│   ├── auth/           # Login, Register, Splash
│   ├── dashboard/      # Main dashboard & statistics
│   ├── matches/        # Matching logic & UI
│   ├── profile/        # User profile & photo management
│   ├── search/         # Search filters & results
│   └── payment/        # Razorpay integration
└── main.dart           # Application entry point
```

---

## 📦 Installation

### Prerequisites
- Flutter SDK (>= 3.6.0)
- Android Studio / VS Code with Flutter extension
- A Supabase Project

### Steps
1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-repo/matrimonial-mobile.git
   cd matrimonial-mobile
   ```

2. **Setup Environment Variables**:
   Create a `.env` file in the root directory:
   ```env
   SUPABASE_URL=your_supabase_url
   SUPABASE_ANON_KEY=your_supabase_anon_key
   RAZORPAY_KEY_ID=your_razorpay_key_id
   ```

3. **Install dependencies**:
   ```bash
   flutter pub get
   ```

4. **Run the app**:
   ```bash
   flutter run
   ```

---

## 📡 API Documentation

The app interacts with **Supabase** for database and authentication. Key tables used:
- `profiles`: Stores user personal, religious, and lifestyle details.
- `shortlists`: Tracks profiles bookmarked by users.
- `matches`: Stores system-generated and user-requested matches.

### Key Providers (Riverpod)
- `authProvider`: Manages user session and authentication state.
- `profileProvider`: Handles fetching and updating user profile data.
- `matchesProvider`: Manages match discovery and filtering.

---

## 📸 Screenshots

> **Note**: Replace these placeholders with actual screenshots from your device/emulator.

| Splash & Login | Dashboard | Profile View |
|:---:|:---:|:---:|
| ![Login](https://via.placeholder.com/200x400?text=Login+Screen) | ![Dashboard](https://via.placeholder.com/200x400?text=Dashboard) | ![Profile](https://via.placeholder.com/200x400?text=Profile+View) |
| *Modern onboarding flow* | *Real-time stats & matches* | *Detailed user profile* |

---

## 🤝 Contribution Guidelines

1. **Fork** the repository.
2. **Create a new branch**: `git checkout -b feature/your-feature-name`.
3. **Commit your changes**: `git commit -m 'Add some feature'`.
4. **Push to the branch**: `git push origin feature/your-feature-name`.
5. **Open a Pull Request**.

Please ensure your code follows the [Flutter Style Guide](https://dart.dev/guides/language/effective-dart/style).

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.
