# Photo Studio Pro – Offline Image Editor (Flutter)

## Description
Photo Studio Pro is a fully offline Flutter-based image editing application.
It includes background removal, image resizing, and real-time camera filters.
The app does not require internet access and does not use any paid or online APIs.

## Features
- Offline AI background remover (on-device processing)
- Image resize with custom width & height
- Real-time camera filters
- Save images to device gallery (Pictures/PhotoStudioPro)
- Fully offline
- Clean & well-structured Flutter code

## Tech Stack
- Flutter (Dart)
- Android SDK 21+
- No backend
- No API dependency

## Build Instructions (APK / AAB)
1. Extract the ZIP source code
2. Open the project in Android Studio or VS Code
3. Run the following commands:

   flutter pub get

4. To generate APK:
   
   flutter build apk --release

   Output:
   build/app/outputs/flutter-apk/app-release.apk

5. To generate AAB (App Bundle):

   flutter build appbundle

   Output:
   build/app/outputs/bundle/release/app-release.aab

## Permissions Used
- Storage / Media access (to save images)
- Camera (for camera filters)

## Notes
- The app works completely offline
- No internet permission is required
- No third-party paid services are used
- Source code is clean and easy to customize
