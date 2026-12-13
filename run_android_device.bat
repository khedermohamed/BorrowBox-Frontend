@echo off
REM Run BorrowBox on Physical Android Device
echo Starting BorrowBox on Physical Android Device...
echo API URL: Configured in .env (check API_BASE_URL_ANDROID_DEVICE)
echo.
echo Make sure:
echo 1. Your device is connected via USB
echo 2. USB debugging is enabled
echo 3. Your device is on the same Wi-Fi network as this computer
echo 4. The .env file has the correct LAN IP address
echo.
flutter run
