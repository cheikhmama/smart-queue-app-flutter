# QueueSmart

QueueSmart is a Flutter app that digitalizes the traditional paper queue ticket system. Users sign up or log in to take a virtual queue number and track their position and estimated wait time in real time
---

## Demo Credentials

| Role  | Email           | Password |
|-------|-----------------|----------|
| User  | user@demo.com   | 1234     |
| Admin | admin@demo.com  | 1234     |

---

## Setup

```bash
flutter create queuesmart
cp main.dart lib/main.dart
cp pubspec.yaml pubspec.yaml
flutter pub get
flutter run
```

---

## Screens

| Screen      | Description                          |
|-------------|--------------------------------------|
| Splash      | Launch screen with loading animation |
| Login       | Email & password login               |
| Sign Up     | Create a new user account            |
| Home        | Queue stats + take a number          |
| Ticket      | Your number, position & wait time    |
| Admin Panel | Advance queue + view all users       |

> Admin panel is only visible to users with `role: admin`.