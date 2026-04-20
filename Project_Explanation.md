# Smart Medicine Reminder - Project & OOP Explanation

This document explains the folder structure of the app and how Object-Oriented Programming (OOP) concepts are implemented in the project. This guide is written in a simple manner to help you explain the project easily to your teachers.

## 📂 Folder Structure (`lib` folder)

The `lib` folder contains all the Dart code for our Flutter application. Here is what each folder does:

- **`config/`**: Contains configuration files, like the setup for our database (Supabase) and API keys. 
- **`models/`**: Contains our "Blueprint" classes. This is where we define what a `User`, `Patient`, or `Medicine` looks like in the app.
- **`screens/`**: Contains the full-page UI screens that the user sees (e.g., Login Screen, Home Page, Profile Screen).
- **`services/`**: The "Brain" of the app. It handles background work like saving data to the database (`DatabaseService`), logging in users (`AuthService`), and the AI Chatbot logic (`AiService`).
- **`utils/`**: Contains helper files like `constants.dart` which store colors, text styles, and fixed values used everywhere in the app.
- **`widgets/`**: Contains small, reusable UI pieces. Instead of writing the code for a "Medicine Card" 10 times, we write it once here and reuse it on multiple screens.

---

## 🛠️ OOP (Object-Oriented Programming) Concepts Used

Our project heavily uses OOP to keep the code organized, secure, and reusable. Here are the 4 main OOP concepts used, with examples from our code:

### 1. Classes and Objects
**Concept:** A class is a blueprint, and an object is the actual thing built from that blueprint.
**Where it's used:** Everywhere, especially in the `models/` folder.
**Example file:** `lib/models/medicine.dart`
```dart
class Medicine {
  String name;
  String dosage;
}
```
**Explanation for Teacher:** We created a `Medicine` blueprint. When a user adds a Paracetamol pill in the app, we create an **Object** (an actual instance in the phone's memory) of that Medicine class.

---

### 2. Encapsulation
**Concept:** Hiding the internal data of an object and only allowing access through safe, controlled methods. This protects data from being changed incorrectly.
**Where it's used:** In our Model classes.
**Example file:** `lib/models/user.dart`
```dart
class User {
  String _fullName;  // The underscore '_' makes it private and hidden!

  // We use a 'getter' to safely let outside code read the name
  String get fullName => _fullName; 
}
```
**Explanation for Teacher:** The `_fullName` variable has an underscore `_` prefix in Dart, meaning it is locked inside the `User` class. No other file can easily break or change it without permission. We provide safe "get" and "set" methods to interact with it.

---

### 3. Inheritance
**Concept:** A child class can "inherit" (copy) all the properties and methods of a parent class. It saves us from writing the same code twice.
**Where it's used:** `lib/models/patient.dart`
**Example file:** `lib/models/patient.dart`
```dart
// Patient is inheriting everything from User
class Patient extends User {
  List<String> _medicineIds; // Specific feature only to Patient
}
```
**Explanation for Teacher:** Because a `Patient` **is a** `User`, they share the same things (like Name, Age, Email). By using `extends User`, the `Patient` class gets all the features of `User` automatically, and we just add things specific to a patient (like a list of their medicines). We use the phrase `super` to send data to the parent class.

---

### 4. Polymorphism
**Concept:** "Many forms". It allows a child class to change or override an existing behavior from its parent class to fit its own needs.
**Where it's used:** In `models/patient.dart` and basically all UI Widgets in Flutter.
**Example file:** `lib/models/patient.dart`
```dart
@override
String toString() {
  return 'Patient(name: $fullName, medicines: ${_medicineIds.length})';
}
```
**Explanation for Teacher:** The parent `User` class has a `toString()` method that prints basic user details. However, the child `Patient` class **overrides** (`@override`) that specific method. So, when the app prints a Patient, it uses this new "form" of the method to print patient-specific details (like how many medicines they have). Another big example of Polymorphism is Flutter's `build(BuildContext context)` method, which every custom screen and widget overrides to build its unique UI.
