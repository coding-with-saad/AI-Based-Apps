# End-to-End API Device Networking & Firewall Setup Guide

This guide details how to connect the Flutter mobile app running on an **Android Emulator** or a **Physical TECNO Phone** to the Flask REST API backend running on your laptop.

---

## 1. Network Address Mapping Matrix

| Device / Platform | Flask Host Address | Flutter Target Base URL | Description |
| :--- | :--- | :--- | :--- |
| **Android Emulator** | `0.0.0.0:5000` | `http://10.0.2.2:5000/api/v1` | `10.0.2.2` is Android Emulator loopback alias for laptop host. |
| **Physical TECNO Phone** | `0.0.0.0:5000` | `http://<LAPTOP_LAN_IP>:5000/api/v1` | Connect phone and laptop to same Wi-Fi. (e.g. `192.168.1.100:5000`). |
| **Windows Desktop / Web** | `127.0.0.1:5000` | `http://localhost:5000/api/v1` | Standard localhost loopback. |

*Critical Warning*: Never set the Flutter base URL to `localhost` when testing on a physical TECNO phone or Android emulator, as `localhost` inside the phone resolves to the phone itself, not the laptop backend!

---

## 2. Windows Defender Firewall Setup (Inbound Rule)

To allow your physical TECNO phone to connect to port `5000` without disabling the Windows Firewall globally:

1. Open **Windows PowerShell as Administrator**.
2. Run the following command to allow inbound TCP traffic on port 5000:
   ```powershell
   New-NetFirewallRule -DisplayName "GreenGuardian Flask API" -Direction Inbound -LocalPort 5000 -Protocol TCP -Action Allow -Profile Private
   ```
3. Verify your laptop's local Wi-Fi IP address:
   ```powershell
   ipconfig
   ```
   Look for `IPv4 Address` under **Wireless LAN adapter Wi-Fi** (e.g., `192.168.1.100`).

---

## 3. Manual Steps for Running on Physical TECNO Phone

1. **Start MongoDB**:
   ```powershell
   net start MongoDB
   ```
2. **Start Flask API Server on `0.0.0.0`**:
   ```powershell
   cd "D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform"
   .\backend\venv\Scripts\python backend/run.py
   ```
3. **Connect TECNO Phone via USB**:
   Enable **USB Debugging** in Phone Developer Options.
4. **Deploy & Run Mobile App**:
   ```powershell
   cd "D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\mobile"
   flutter run -d <TECNO_DEVICE_ID>
   ```
5. **In-App Settings Configuration**:
   Navigate to **Settings** ➔ Enter Laptop LAN IP (e.g., `192.168.1.100`) ➔ Tap **Save Base URL**.
