# Burrfy Kitchen (Restaurant Partner App) - UI only

Flutter + GetX + Material 3, mock data only (no backend).

## Run
```bash
cd burrfy_kitchen
flutter create . --platforms=android,web,windows   # generates platform folders (keeps lib/ & pubspec)
flutter pub get
flutter run                 # Android
flutter run -d chrome       # Web
dart format .
flutter analyze
```
Modules: Orders, Tiffins, Notifications, Profile. Repositories are interfaces with mock implementations,
so a real API repository can be swapped in inside each feature's binding.
