# MT Alchemy – Group 3

## Project Overview
MT Alchemy is a web platform for online learning and e-commerce. It includes courses, quizzes, certificates, an online store, and dashboards for different users.

## Technologies
- Frontend: Flutter and Dart
- Backend services: Firebase
- Authentication: Firebase Authentication
- Database: Cloud Firestore
- Hosting: GitHub Pages

## How to Run the Project
1. Clone or download this repository.
2. Open the project in Android Studio or VS Code.
3. Install Flutter SDK.
4. Run `flutter pub get`.
5. Run `flutter run -d chrome`.

## User Roles
- **Individual:** Access courses, complete lessons and quizzes, download certificates, and view orders.
- **Employer:** Invite employees, purchase course seats, assign courses, and monitor learning progress.
- **Trainer:** Manage assigned course materials and monitor learners.
- **Admin:** Manage users, role applications, products, courses, and orders.

## Firebase
Firebase Project ID: `mt-alchemy-47859`

Firebase manages user authentication and stores application data, including users, orders, products, organizations, learning progress, certificates, and Virtual Assistant conversations.

Company access to Firebase is provided separately through Project Settings → Users and permissions.

## Online Store
The store supports digital and physical products, shopping cart, checkout, and order history.

**Important:** Payments are simulated for demonstration purposes. No real bank payments are processed.

## Virtual Assistant
The website includes a FAQ-based Virtual Assistant. Chat history for logged-in users is stored in Cloud Firestore.

## Deployment
GitHub repository:
https://github.com/Kaedae-MT-Alchemy/group3

Live website:
https://kaedae-mt-alchemy.github.io/group3/

Flutter web build command:

`flutter build web --release --base-href "/group3/"`

The generated `build/web` folder must be published through the repository's GitHub Pages deployment configuration.

## Project Handover
The company receives the project source code through GitHub and access to the Firebase project separately.

Please keep the Firebase security rules enabled and test changes before deployment. Do not upload private credentials or passwords to GitHub.
