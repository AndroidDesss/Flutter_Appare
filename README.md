# Appare - Smart Home Inventory (Flutter)

A Flutter port of the original Android "Appare/HomeValue" smart home inventory app. Same concept, same visual style (dark blue gradient + gold accents), same API backend.

## Concept

Manage everything in your home in one place:
- **General Inventory** → Rooms → Boxes → Items
- **Dress** → Rooms → Closets → Dresses (with color instead of tag)
- **Fridge/Freezer** → Rooms → Items (with purchase & expiry dates + alerts)
- Furniture / Vehicle / Storage → Coming soon

## Tech Stack

- **State management:** provider
- **Networking:** http + http_parser (multipart image upload)
- **Auth:** firebase_auth, firebase_core, google_sign_in
- **UI:** animated_bottom_navigation_bar, lottie, toastification, animated_text_kit, flutter_staggered_grid_view, smooth_page_indicator
- **Doc scanning:** cunning_document_scanner + image_picker
- **Utilities:** shared_preferences, url_launcher, intl, cached_network_image
- **Setup:** flutter_native_splash, flutter_launcher_icons
- **Fonts:** Poppins (Regular + SemiBold)

Backend API: `https://smartinventory.desss-portfolio.com/smart_inventory_api.php`

## Project Structure

```
lib/
├── main.dart                            # Entry point (Firebase + Providers + MaterialApp)
├── config/
│   ├── api_list.dart                    # All API endpoints
│   ├── app_theme.dart                   # Colors + ThemeData
│   └── user_details.dart                # Static session store (mirrors Userdetails.java)
├── models/models.dart                   # Room/Box/Item/Fridge/Search/Help models
├── services/api_service.dart            # http helpers (get/postForm/postMultipart)
├── providers/
│   ├── auth_provider.dart               # Login/signup/verify/forgot/change pwd/logout/delete
│   ├── inventory_provider.dart          # Room/box/item CRUD + quickAdd (general + dress)
│   └── fridge_provider.dart             # Fridge rooms/items/expiry alerts
├── widgets/common_widgets.dart          # GradientBg, AppTextField, PrimaryButton, toast, loader
├── utils/image_picker_util.dart         # Camera/Gallery/Scanner bottom sheet
└── screens/
    ├── intro/                           # Splash + 3 intro pages
    ├── auth/                            # Login/Signup/OTP/Signup2/Forgot/ChangePassword
    ├── main/main_screen.dart            # Drawer + AnimatedBottomNav (5 tabs)
    ├── categories/                      # Categories grid + Search + About/Help/Contact
    ├── common/                          # HomeActivity, BoxDetail, ItemsList, RoomChoosing
    ├── inventory/                       # Add/Detail/QuickAdd for general items
    ├── dress/                           # Same as inventory but for dresses (color field)
    ├── fridge/                          # Fridge rooms/list/add/update + expiring alerts
    └── profile/profile_screen.dart      # View/edit profile, change pwd, logout, delete account
```

## Setup

### 1. Install Flutter
Requires Flutter 3.10+ and Dart 3.0+.

### 2. Install dependencies
```bash
cd appare_flutter
flutter pub get
```

### 3. Firebase setup (for Google Sign-In)
Google Sign-In needs Firebase configured:
1. Create a Firebase project at https://console.firebase.google.com
2. Add an Android app with package name `com.homevalue.homevalue`
3. Download `google-services.json` → drop into `android/app/`
4. Uncomment the two lines in `android/app/build.gradle` and `android/settings.gradle` marked for `com.google.gms.google-services`

Without this, the app still runs and everything except Google Sign-In works normally (phone-based login/signup uses the backend API directly).

### 4. Generate launcher icons + splash
```bash
flutter pub run flutter_launcher_icons
flutter pub run flutter_native_splash:create
```

### 5. Run
```bash
flutter run
```

### 6. Build release APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

## Key differences from the Android version

- **State**: `Userdetails.java` static fields → `UserDetails` class + `AuthProvider` (Provider pattern)
- **Networking**: Volley → `http` package with a small `ApiService` wrapper
- **Images**: Glide → `cached_network_image`
- **PDF scan**: Android CameraX/ML Kit → `cunning_document_scanner`
- **Toasts**: Toasty → `toastification`
- **Bottom nav**: BottomNavigationView with Fragment swap → `AnimatedBottomNavigationBar` + IndexedStack
- **Multiple jQuery-style Activities** (54 XML layouts) → ~30 Dart screens organized by feature
- **Colors preserved**: `newblue #0d4973`, `newstartblue #156296`, `newendblue #053351`, `goldish #f2c224`, `red #FF0000`
- **Fonts preserved**: Poppins Regular + SemiBold

## Notes

- Package name is kept as `com.homevalue.homevalue` to match the original app for API compatibility
- `TransConnString`-equivalent settings are on the PHP backend, not touched
- Fridge expiry alerts currently only show items in the "Expiring Soon" screen; local notifications (e.g. via `flutter_local_notifications`) can be wired in later

## License

Private / internal project.
