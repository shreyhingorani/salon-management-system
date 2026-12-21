# Salon Management System

A cross-platform salon management and appointment booking application developed using **Flutter and Firebase**. The application provides customers with an interactive way to explore salon services and book appointments, while giving administrators tools to manage services, appointments, schedules and salon availability.

## 🎥 Application Demo

[▶ Watch the application demonstration on YouTube](https://youtu.be/4QLvqvTQdh8)

## ✨ Features

### Customer Features
- User authentication using Firebase Authentication.
- Browse salon services and available service options.
- View service details and pricing.
- Add and remove services from the shopping cart.
- Book salon appointments.
- View and manage appointment requests.
- Receive appointment-related push notifications.
- Access salon location and contact information.
- Multilingual application support.

### Admin Features
- Manage salon services, categories and service options.
- Configure service pricing.
- View and manage customer appointment requests.
- Approve, reject or request rescheduling of appointments.
- Manage appointment schedules and salon availability.
- Configure salon working days and off-days.
- Manage popular services.
- Monitor appointment statuses and booking activity.

### Appointment Management

The application supports the following appointment statuses:

| Status | Description |
|---|---|
| Pending | Appointment awaiting admin approval |
| Approved | Appointment confirmed |
| Reschedule | Appointment requires a different time |
| Cancelled | Appointment cancelled |
| Rejected | Appointment request declined |
| Completed | Appointment successfully completed |
| Absent | Customer did not attend |

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Application programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database and real-time data synchronization |
| OneSignal | Push notification integration |
| Git & GitHub | Version control and source code management |

## 🗄️ Database Implementation

Cloud Firestore is used to manage application data.

Some of the implemented database structures and operations include:

- Service data organized using collections and subcollections.
- User-specific cart data.
- Real-time Firestore snapshots for updating application data.
- Collection group queries for retrieving service items.
- Firestore array operations for cart management.
- Administrative data for popular services and salon off-days.
- Appointment records with multiple status transitions.

## 🏗️ Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Firebase project
- Required Firebase configuration files

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/shreyhingorani/salon-management-system.git
   ```

2. Navigate to the project directory:

   ```bash
   cd salon-management-system
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Configure Firebase for your development environment.

5. Configure any required notification credentials and environment-specific settings.

6. Run the application:

   ```bash
   flutter run
   ```

## 👨‍💻 Developer

**Shrey Hingorani**

- GitHub: [@shreyhingorani](https://github.com/shreyhingorani)
- Project Repository: [Salon Management System](https://github.com/shreyhingorani/salon-management-system)
- Application Demo: [YouTube](https://youtu.be/4QLvqvTQdh8)
