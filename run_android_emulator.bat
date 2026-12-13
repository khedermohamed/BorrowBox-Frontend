@echo off
REM Run BorrowBox on Android Emulator
echo Starting BorrowBox on Android Emulator...
echo API URL: http://10.0.2.2:5080
echo.
echo Make sure an Android emulator is running!
echo.
flutter run --dart-define=USE_ANDROID_EMULATOR=true
