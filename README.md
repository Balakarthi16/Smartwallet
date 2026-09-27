# SMARTWALLET – Personal Finance & Expense Tracker
### Academic Mini-Project & Digital Marketing Launch Framework

[![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Security](https://img.shields.io/badge/Security-AES--256--GCM-green)](https://en.wikipedia.org/wiki/Galois/Counter_Mode)
[![Framework](https://img.shields.io/badge/Marketing-SOSTAC%C2%AE-orange)](https://prsmith.org/sostac/)

---

## 1. Project Overview & Objectives

**SmartWallet** is a production-style Flutter Android mobile application engineered for personal money management and budget discipline. Built specifically as a college mini-project, it integrates an end-to-end **Digital Marketing Framework for a Mobile App Launch** using PR Smith's industry-standard **SOSTAC® Model**.

### Core Motto:
> *"Make personal money management simple, help users understand their spending, and protect their financial information."*

### Key Objectives:
1. **Financial Discipline**: Enable users to log daily expenses, categorize transactions, set dynamic monthly limits, and monitor burn rates.
2. **Offline-First Security**: Safeguard locally stored financial records using **Authenticated Encryption (AES-256-GCM)** and protect authentication credentials with **Salted SHA-256** one-way password hashing.
3. **Actionable Insights**: Provide real-time data visualizations (`fl_chart`) comparing cash flows and pinpointing highest-spend categories.
4. **Digital Marketing Integration**: Embed a comprehensive marketing dashboard tracking user acquisition funnels, multi-channel campaign ROI, cohort retention curves (Day 1, 7, 30), and the SOSTAC strategic lifecycle.
5. **No Banking Risk**: Strictly offline personal expense tracker; does not perform real banking transactions, connect to live payment gateways, or handle cryptocurrency.

---

## 2. Technology Stack

- **Framework**: Flutter (Dart 3.x), Material 3 Design
- **State Management**: `provider` (Clean `ChangeNotifier` multi-provider architecture)
- **Visual Analytics**: `fl_chart` (Interactive Pie charts, Bar charts, Retention line charts)
- **Local Persistence**: `shared_preferences`
- **Cryptographic Security**:
  - `cryptography`: AES-256 in Galois/Counter Mode (GCM) with 12-byte random nonces and 128-bit MAC tag verification.
  - `crypto`: Salted SHA-256 one-way hashing for secure password verification.
- **Typography & Formatting**: `google_fonts` (Inter font family), `intl` (date and currency formatting), `uuid` (v4 universally unique identifiers).

---

## 3. Project Directory Architecture

```
lib/
├── main.dart                          # App entry point, system overlays, storage bootstrap
├── app.dart                           # MultiProvider setup, Material 3 theme configuration
│
├── models/
│   ├── transaction_model.dart         # Income/Expense model with UUID, category, date, and JSON serialization
│   ├── budget_model.dart              # Monthly category limits, tracking thresholds, and status
│   ├── user_model.dart                # Profile entity, monthly baseline, and currency preferences
│   └── campaign_model.dart            # Multi-channel marketing campaigns and retention metrics
│
├── providers/
│   ├── transaction_provider.dart      # Transaction CRUD, dynamic category/date/search filtering, totals
│   ├── budget_provider.dart           # Category budget allocation, alert states (>80%, >100%)
│   ├── user_provider.dart             # Auth session, salted hash verification, dark mode toggle
│   └── marketing_provider.dart        # Campaign performance, funnel rates, SOSTAC data model
│
├── services/
│   ├── storage_service.dart           # SharedPreferences wrapper managing encrypted payloads & demo seeds
│   ├── encryption_service.dart        # AES-256-GCM authenticated encryption & salted SHA-256 hashing
│   └── analytics_service.dart         # Statistical aggregation, daily burn rates, smart insights engine
│
├── screens/
│   ├── splash_screen.dart             # Animated wallet branding with automated route redirection
│   ├── onboarding_screen.dart         # 3-step feature walkthrough with persistent completion flag
│   ├── login_screen.dart              # Authenticated login with demo credentials autofill
│   ├── register_screen.dart           # Account creation with form validation & salted hashing notice
│   ├── home_screen.dart               # Main shell holding bottom navigation, IndexedStack, and FAB
│   ├── dashboard_screen.dart          # Balance card, weekly spending trends, quick shortcuts
│   ├── add_expense_screen.dart        # Transaction creator with income/expense toggle, date picker
│   ├── transaction_screen.dart        # Live search, category chips, date range filtering, swipe-to-delete
│   ├── budget_screen.dart             # Monthly budget progress bars, warning/exceeded alerts, edit dialog
│   ├── analytics_screen.dart          # Fl_chart pie and bar graphs, cash flow comparison, Smart Insights
│   ├── marketing_dashboard_screen.dart# Marketing KPIs, acquisition funnel, retention curves, SOSTAC strategy
│   ├── profile_screen.dart            # User profile, currency selector, notifications toggle, safe logout
│   ├── settings_screen.dart           # Dark mode switcher, currency picker, privacy & offline policy
│   ├── security_screen.dart           # Interactive Cryptography Lab with live AES-GCM tamper test bench
│   └── about_screen.dart              # Academic project specification, version info, and viva notices
│
├── widgets/
│   ├── balance_card.dart              # High-contrast balance card with encryption badge & breakdown
│   ├── budget_progress.dart           # Color-coded progress indicators with warning states
│   ├── transaction_tile.dart          # Dismissible list item with delete confirmation dialog
│   ├── category_card.dart             # Selectable chips for category picking and filtering
│   ├── financial_chart.dart           # Reusable Pie, Bar, and Line charts using fl_chart
│   ├── stat_card.dart                 # Responsive KPI display card for metrics
│   └── app_bottom_navigation.dart     # 5-tab Material 3 bottom navigation bar
│
├── theme/
│   ├── app_colors.dart                # Brand colors (Indigo, Emerald, Crimson, Amber)
│   └── app_theme.dart                 # Material 3 light and dark theme configurations
│
└── utils/
    ├── constants.dart                 # Category lists, icons, colors, and storage keys
    ├── validators.dart                # Form validation for emails, passwords, and amounts
    └── formatters.dart                # Currency, date, compact numbers, and percentage formatters
```

---

## 4. Application Flow & User Journey

```
                        +----------------------+
                        |    Splash Screen     |
                        +----------+-----------+
                                   |
                     [First Launch / Logged In?]
                                   |
                  +----------------+----------------+
                  |                                 |
           (Not Onboarded)                     (Onboarded)
                  |                                 |
        +---------v-----------+                     |
        |  Onboarding Screen  |                     |
        +---------+-----------+                     |
                  |                                 |
                  +---------------->+---------------+<----------------+
                                    |                                 |
                          (Not Logged In)                       (Logged In)
                                    |                                 |
                        +-----------v----------+            +---------v-----------+
                        |  Login / Register    +----------->|   Home Dashboard    |
                        +----------------------+            +----+---+---+---+----+
                                                                 |   |   |   |
                    +--------------------+-----------------------+   |   |   +-----------------------+
                    |                    |                           |   |                           |
            +-------v-------+   +--------v----------+        +-------v---v----+             +--------v----------+
            |  Transactions |   | Budget Management |        |   Analytics    |             | Marketing (SOSTAC)|
            +---------------+   +-------------------+        +----------------+             +-------------------+
                    |
          +---------v-----------+
          | Profile / Security  |
          +---------------------+
```

---

## 5. Security & Cryptography Architecture

Security is an essential evaluation criterion for this project. The architecture strictly separates **Financial Data Encryption** from **Authentication Password Security**:

### 1. AES-256-GCM (Authenticated Encryption with Associated Data)
- **Algorithm**: Advanced Encryption Standard in Galois/Counter Mode (AES-GCM).
- **Key Length**: 256 bits (32 bytes), generated securely on initial device launch and persisted in secure local app preferences (never hard-coded in GitHub source code).
- **Nonce / IV Policy**: Every encryption call dynamically generates a fresh, cryptographically secure **12-byte (96-bit) random IV/nonce**. An IV is never reused with the same master key.
- **Integrity Protection**: AES-GCM appends a **128-bit MAC (Message Authentication Code)** tag. During decryption, the cryptographic engine verifies the tag before returning plaintext. If even a single bit of ciphertext or stored data is tampered with, decryption fails immediately and throws an authentication exception.
- **NoPadding**: GCM operates as a stream-like block mode; NoPadding eliminates padding oracle vulnerabilities.

### 2. Password Security (Salted SHA-256 One-Way Hash)
- **Separation of Concerns**: Passwords are **never** encrypted using reversible AES.
- **Salt Generation**: Every user registration generates a unique 16-byte cryptographically secure random salt.
- **One-Way Transformation**: The salt is prepended to the plaintext password, and hashed via SHA-256:
  $$\text{Hash} = \text{SHA-256}(\text{Salt} \parallel \text{Password})$$
- Plaintext passwords (e.g. `password = "123456"`) are strictly never stored in device memory or preferences.

### 3. Interactive Security Lab Screen
The app features an interactive **Security Lab** screen (`security_screen.dart`):
1. **Plaintext Input**: Displays raw JSON financial records.
2. **Live Encryption**: Generates and inspects the Base64 IV, 128-bit MAC tag, and ciphertext.
3. **Live Tampering Test Bench**: Users can tap *"Simulate Tamper"* to mutate a byte in the ciphertext. When *"Verify & Decrypt"* is triggered, the app demonstrates how AES-GCM's MAC verification rejects corrupted or altered data.

---

## 6. Digital Marketing Framework (SOSTAC®)

The second pillar of this mini-project is the **Digital Marketing Framework for a Finance Mobile Application Launch**, structured using PR Smith's SOSTAC model:

```
+----------------------------------------------------------------------------+
|                            THE SOSTAC® FRAMEWORK                           |
+----------------------------------------------------------------------------+
| S - Situation Analysis : Identifying target youth, competitors & offline   |
|                          privacy demand.                                   |
| O - Objectives         : 100K impressions, 8.5K downloads, >25% Day 30     |
|                          retention.                                        |
| S - Strategy           : Positioning as zero-risk, private finance tool;   |
|                          content flywheel.                                 |
| T - Tactics            : Instagram Reels, student SEO blogs, ASO keywords, |
|                          Google App Install campaigns.                     |
| A - Action             : Weekly content scheduling, student ambassador     |
|                          outreach, 3-step in-app onboarding.               |
| C - Control            : Tracking DAU/MAU, CPI, Funnel Conversion, and     |
|                          Day 1/7/30 Cohort Retention.                      |
+----------------------------------------------------------------------------+
```

### Marketing Metrics & Formulas:
1. **Cohort Retention Rate**:
   $$\text{Retention Rate} = \frac{\text{Users Active After Period}}{\text{Original Cohort Users}} \times 100$$
   - **Day 1 Retention (68.4%)**: Immediate onboarding success.
   - **Day 7 Retention (42.1%)**: Habit formation and transaction frequency.
   - **Day 30 Retention (27.5%)**: Long-term stickiness and budget monitoring.

2. **Acquisition Funnel**:
   $$\text{Awareness} \rightarrow \text{Landing Page (12,458)} \rightarrow \text{Downloads (8,732)} \rightarrow \text{Registrations (5,214)} \rightarrow \text{Active Users (4,893)}$$

3. **Campaign Efficiency**:
   - **Conversion Rate**: $(\text{Conversions} / \text{Clicks}) \times 100$
   - **Cost Per Install (CPI)**: $\text{Total Campaign Spend} / \text{Total App Installs}$

---

## 7. How to Run the Project in VS Code on Android

### Prerequisites:
- Flutter SDK (v3.24+ or v3.47+)
- Android Studio / Android SDK (API 21+)
- VS Code with Flutter and Dart extensions
- Physical Android phone with **USB Debugging** enabled (or an Android Emulator)

### Step-by-Step Instructions:

1. **Open the project in VS Code**:
   ```bash
   cd e:\smartwallet
   code .
   ```

2. **Fetch all dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify code quality**:
   ```bash
   flutter analyze
   ```
   *(Expected: `No issues found!`)*

4. **Execute automated tests**:
   ```bash
   flutter test
   ```
   *(Expected: `All tests passed!`)*

5. **Connect your Android Phone**:
   - Connect via USB.
   - Run `flutter devices` to ensure your physical phone is detected.

6. **Run the Application**:
   ```bash
   flutter run
   ```
   *(Or press `F5` in VS Code to run with debugging).*

---

## 8. College Viva Questions & Answers (Exam Preparation)

### Q1: What makes SmartWallet suitable for personal finance without a banking backend?
**Answer**: SmartWallet is designed as an offline-first expense management tool. It eliminates the security liabilities of storing real bank credentials or payment cards, focusing instead on personal budget discipline, category allocations, burn rate awareness, and local data protection.

### Q2: Why use AES-256 in GCM mode rather than CBC mode?
**Answer**: AES-CBC only provides *Confidentiality* and requires explicit padding (PKCS7), making it vulnerable to padding oracle attacks. AES-GCM is an *Authenticated Encryption with Associated Data (AEAD)* mode that provides both **Confidentiality** and **Integrity/Authenticity**. Its built-in 128-bit MAC tag ensures that any unauthorized modification of the stored database is immediately caught during decryption.

### Q3: Why can't passwords be encrypted with AES-256?
**Answer**: Encryption is reversible (two-way), meaning anyone with the key can recover the original password. Passwords must always use **one-way cryptographic hashing** (such as SHA-256 with a unique random salt) so that the plaintext password is never stored or recoverable, even if the storage is inspected.

### Q4: Why is an IV/Nonce generated per encryption operation?
**Answer**: If the same key and IV are used to encrypt two different messages in GCM mode, an attacker can determine the XOR of the plaintexts or forge authentication tags. Generating a fresh 12-byte cryptographically secure random nonce for every write ensures key-stream uniqueness.

### Q5: How is State Management implemented in SmartWallet?
**Answer**: Using the **Provider** package with `ChangeNotifier`. We decouple business logic into distinct providers: `UserProvider` (auth/profile), `TransactionProvider` (CRUD/filtering), `BudgetProvider` (thresholds/alerts), and `MarketingProvider` (campaigns/SOSTAC). This makes the architecture clean, testable, and reactive.

### Q6: How does the Digital Marketing Module connect to the technical finance app?
**Answer**: Launching a mobile application requires both technical robustness and user acquisition. The marketing module demonstrates how digital channels (Instagram Reels, Google Ads, SEO, ASO) drive users through the funnel from Awareness to Retention, tracked using the SOSTAC strategic framework and cohort analysis.

---

## 9. Future Enhancement Roadmap

- [ ] Biometric Authentication (Fingerprint / Face Unlock via local Android Biometrics)
- [ ] Export Encrypted Financial Statements to PDF / CSV
- [ ] OCR Receipt Scanner (extract expense amount from paper bills locally)
- [ ] Recurring Expense Automation (monthly subscriptions, tuition reminders)
- [ ] SMS Expense Parser (opt-in local parsing of bank transaction SMS alerts)

---

## 10. Verification & Quality Checklist

- [x] Zero Dart analysis errors (`flutter analyze` returns 0 issues).
- [x] All automated tests pass (`flutter test` passes 4/4 suites).
- [x] State management implemented cleanly with Provider.
- [x] Material 3 UI with light and dark mode toggles.
- [x] Interactive AES-256-GCM cryptography demo with tampering test bench.
- [x] Interactive SOSTAC digital marketing framework with retention curves.
- [x] Offline encrypted local storage with demo seed data.
- [x] No non-functional buttons or placeholder TODOs.
"# Smartwallet" 
"# Smartwallet" 
