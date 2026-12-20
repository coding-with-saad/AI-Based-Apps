PS D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform> & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:5000 tcp:5000
PS D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform> & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse --list


net start MongoDB
cd "D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform"
backend/venv/Scripts/python backend/run.py



cd "D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\mobile"
flutter run -d 080293722H001551