# ExpenseTracker 💳

A personal iOS expense tracker that automatically logs transactions from Arabic and English bank SMS messages via iOS Shortcuts.

## Features

- 📲 **Auto-capture** — iOS Shortcuts pipes bank SMS directly into the app
- 🧠 **Smart parsing** — Extracts amount, merchant, bank from Barq & Al Rajhi messages
- 🏷️ **Auto-categorisation** — Guesses category from merchant name
- 🔔 **Instant notifications** — Arabic confirmation after every save
- 📋 **Manual entry** — Add transactions without an SMS
- 🗂️ **Filter & view** — Browse by account type (daily / bills / savings)

## Supported Banks

| Bank | Detection Method |
|---|---|
| Barq | `رصيد المحفظة` / `بطاقة مدى` |
| Al Rajhi | `ابل باي` / `مدى-ابل باي` |

## Architecture

```
MVVM + CoreData
├── Core
│   ├── Parsing         — SMSParserService, CategoryGuesser, MerchantCleaner
│   ├── Services        — TransactionService, NotificationManager
│   ├── DeepLink        — DeepLinkHandler (URL scheme routing)
│   ├── Persistence     — PersistenceController (CoreData stack)
│   └── Models          — TransactionEntity extensions + enums
└── Features
    └── Transactions
        ├── Views       — List, Detail, Form, Header, Row, EmptyState
        └── ViewModels  — TransactionViewModel
```

## Setup

### 1. Clone & open
```bash
git clone https://github.com/YOUR_USERNAME/ExpenseTracker.git
cd ExpenseTracker
open ExpenseTracker.xcodeproj
```

### 2. CoreData model
- Open `ExpenseTracker.xcdatamodeld`
- Confirm entity is named `TransactionEntity`
- Codegen → **Manual/None**

### 3. Build & run (`Cmd+R`)
- Grant notification permission on first launch

### 4. iOS Shortcut (Automation)
See [Shortcut Setup Guide](#shortcut-setup) below.

---

## Shortcut Setup

### Barq Automation
1. Shortcuts → **Automation** → **+** → **Personal Automation**
2. Trigger: **Message** from `BARQ` — Run Immediately
3. Actions:
   - **Set Variable** `SMSText` = Message Content
   - **URL Encode** `SMSText` → `EncodedText`
   - **Text** → `expensetracker://add?text=[EncodedText]` → `FinalURL`
   - **Open URLs** → `FinalURL`

Repeat for **Al Rajhi** with sender `AlRajhi`.

---

## URL Scheme

```
expensetracker://add?text=<percent-encoded SMS>
```

---

## Requirements

- iOS 17+
- Xcode 15+
- Swift 5.9+

## License

MIT
