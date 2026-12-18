# Business POS — Flutter Android Mobile App

Complete Flutter source code for an Android Point of Sale (POS) mobile application.

## Features
- **Register (POS)**: Category filter pills, product search, tap-to-add cart, quantity adjustment, discount (%), tax calculation, payment methods (Cash / QR Mobile Pay / Card), change calculation, and receipt modal with Copy-to-Clipboard.
- **Inventory**: Product list with low-stock indicators, Add / Edit / Delete product dialogs, and quick Restock (+10).
- **Orders & Receipts**: Completed order history, receipt preview, and Refund (automatically restores product stock).
- **Reports**: Net revenue, estimated gross profit, completed order count, low-stock alerts, and breakdowns by payment method and category.
- **Currency**: Defaults to MMK (Ks), easily switchable in `BusinessSettings` (`lib/models/pos_models.dart`).

## How to Build & Run APK on Android
1. Install [Flutter SDK](https://docs.flutter.dev/get-started/install) and Android Studio.
2. Unzip this project and open the folder in terminal:
   ```bash
   flutter create . --platforms=android
   flutter pub get
   ```
3. Run on a connected Android phone or emulator:
   ```bash
   flutter run
   ```
4. Build an installable release APK:
   ```bash
   flutter build apk --release
   ```
   Output APK will be at `build/app/outputs/flutter-apk/app-release.apk`.
