@echo off
cd /d D:\FlutterCodes\trading
echo [1] flutter pub get...
flutter pub get > icon_out.txt 2>&1
echo [2] generating launcher icons...
dart run flutter_launcher_icons >> icon_out.txt 2>&1
echo Done. Check icon_out.txt
