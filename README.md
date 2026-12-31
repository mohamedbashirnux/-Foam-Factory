# Foam Factory

A Flutter app for a foam factory: customers create an account, see the products, and order them from their phone.

## Features

- Create an account and sign in
- Browse all foam products and see their details
- Place orders
- See your order history
- Manage your profile

## Tech Stack

- Flutter (Dart)
- PHP and MySQL API, with a web dashboard for admins and employees: [Foam-web](https://github.com/mohamedbashirnux/Foam-web)

## How to Run

1. Set up the API and database from [Foam-web](https://github.com/mohamedbashirnux/Foam-web):
   - Put the project in your XAMPP `htdocs` folder and name it `foam1`.
   - Create a MySQL database named `foam` and import `foam (1).sql`.
2. Open `lib/api/api.dart` and change `baseUrl` to the address of your API:

   ```dart
   static const String baseUrl = 'http://YOUR-IP/foam1';
   ```

3. Run the app:

   ```bash
   flutter pub get
   flutter run
   ```
