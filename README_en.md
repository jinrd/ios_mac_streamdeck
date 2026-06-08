# 📱 Mac-iOS StreamDeck (Direct IPv6 Hotspot Mode)

A personal project that turns your iPhone into a Stream Deck to remotely launch apps or execute system commands (like putting the screen to sleep) on your MacBook. To overcome the 503 errors typical of free cloud tunneling, this project utilizes a **Direct Hotspot Connection (IPv6 compatible)** approach.

## 🌟 Key Features
* **Ultra-Fast Response**: By bypassing free cloud tunnels (like localtunnel) and directly utilizing the iPhone hotspot's local network, the MacBook responds instantly (0.001s) when a button is pressed.
* **Real-Time Status (Polling)**: While the app is open, it sends a ping every 2 seconds in the background to display the connection status with the MacBook in real-time (Online/Offline).
* **Custom Macros**: You can easily customize `ContentView.swift` to map any app launch or terminal command (e.g., `pmset displaysleepnow`) to a button.

---

## 🛠 Setup & Usage Instructions

### 1. Backend Server (Node.js) Setup
1. Open your MacBook terminal, navigate to the `devdeck-backend` folder, and run `npm install` to install required modules.
2. Run the `./start.sh` script in the terminal to start the server.
   * The server will start listening on port 3000 across both IPv4 and IPv6 (`::`).

### 2. iOS App Setup (Required Modification!)
This project discovers the MacBook using its **unique hostname (.local)** when both devices are connected to the same hotspot or Wi-Fi network. Therefore, you MUST change the code to match your own MacBook's hostname after downloading.

1. Open the MacBook terminal and type `scutil --get LocalHostName` to find your MacBook's English hostname. (e.g., `ji`)
2. Open `StreamDeck/NetworkManager.swift` in Xcode.
3. Find the `serverURL` variable around line 17 and modify it to match your MacBook's name as shown below:
   ```swift
   // Example: If your MacBook name is 'ji'
   @Published var serverURL: String = "http://ji.local:3000"
   ```
4. Connect your iPhone to your MacBook via USB, or ensure they are on the same Wi-Fi/Hotspot, and build the app (Cmd+R).

### 3. Required Permission (Local Network)
Upon first launch, a popup will appear on your iPhone asking: **"StreamDeck would like to find and connect to devices on your local network."**
You MUST tap **Allow** for direct device-to-device communication. (If denied, it will remain permanently Offline.)

---

## ⚠️ Troubleshooting

* **If it stays Offline (Red Light)**
  * Verify that the Node.js server (`start.sh`) is running normally on your MacBook.
  * Check `Settings > StreamDeck` on your iPhone and ensure 'Local Network' permission is toggled ON.
  * Ensure both the MacBook and iPhone are connected to the same Personal Hotspot or Wi-Fi network.
  * Double-check if the hostname (`.local`) written in `NetworkManager.swift` exactly matches your actual MacBook's name.

---
*Created as a personal private project. Open for extension and customization.*
