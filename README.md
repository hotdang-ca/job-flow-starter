# Job Flow Starter

A production-ready Flutter demo application designed for Winnipeg home service businesses (e.g., painting, appliance repair, window treatments).

This project demonstrates a "Job Flow" management system, taking a user from a new lead, to quoting, scheduling, completing the job, and invoicing.

## 🚀 Live Demo Features

This application is built as a **Demonstrative MVP**. It is fully functional locally using offline-first architecture.

*   **Dashboard**: KPI cards (Quoted, Scheduled, Unpaid) and a list of recent jobs with status indicators.
*   **New Lead Capture**: Form to capture customer details with a "Mock" AI integration that auto-generates job descriptions.
*   **Quote Builder**: A dynamic, editable data table to build quotes. Includes safe layout constraints for mobile and web.
*   **Schedule**: Weekly calendar view to manage upcoming jobs.
*   **Job Detail**: Full lifecycle tracking (Lead -> Quoted -> Scheduled -> Complete -> Paid).
*   **Invoice Preview**: Generates a branded PDF invoice and simulates Stripe payment processing.

## 🛠 Tech Stack

*   **Framework**: Flutter (Mobile + Web)
*   **State Management**: Riverpod
*   **Navigation**: GoRouter
*   **Local Persistence**: Hive (NoSQL local database)
*   **PDF Generation**: `pdf` & `printing` packages
*   **Backend**: Repository pattern designed for Firebase Firestore (currently using `MockJobRepository` with seeded data for instant demo).

## ⚡ Getting Started

1.  **Clone the repository**
    ```bash
    git clone https://github.com/yourusername/job_flow_starter.git
    cd job_flow_starter
    ```

2.  **Install dependencies**
    ```bash
    flutter pub get
    ```

3.  **Run the app**
    ```bash
    flutter run
    ```

    *Note: The app comes pre-seeded with demo data (Jane Doe, John Smith, Mary Johnson) so you can explore the features immediately.*

## 🏗 Architecture

The project follows a clean, layer-driven architecture:

*   `lib/domain/models`: Hive-annotated data models.
*   `lib/data/repositories`: Abstract interfaces and implementations (Mock vs Real).
*   `lib/presentation`: UI screens and widgets.
*   `lib/data/providers.dart`: Riverpod dependency injection.

---
Built for the St. James Trades community.
