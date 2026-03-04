# 📘 Product Requirements Document (PRD)

# ZenBuzzer – Offline Quiz Buzzer System

Version: 3.0 (Updated for Flutter Mobile App)

---

# 1. 📌 Product Overview

## 1.1 Product Name

**ZenBuzzer**

## 1.2 Purpose

ZenBuzzer is a locally hosted real-time quiz buzzer system that allows a quiz master to run buzzer rounds without internet access.
The mobile application (Flutter) runs the server, admin panel natively on the quiz master's phone or tablet.
Participants join using mobile browsers over the same WiFi network.

## 1.3 Product Vision

To create the simplest and most reliable offline buzzer system for schools, colleges, quiz competitions, and live events — requiring zero technical setup from the admin.

---

# 2. 🎯 Objectives

* Plug-and-play mobile application
* No technical setup required
* Fully offline operation (local WiFi only)
* Accurate real-time buzzer ranking
* Quick onboarding using QR or link
* Clear team identification for every buzz
* Clean, projection-friendly admin UI on phone/tablet

---

# 3. 👥 User Roles

## 3.1 Admin (Quiz Master)

* Installs the application (APK / App Store)
* Opens the app → server starts automatically
* Shares join link / QR with players
* Monitors connected players
* Controls buzzer rounds
* Views rankings and timers

## 3.2 Players (Participants)

* Join using browser on phone/laptop (same WiFi)
* Enter **team name before playing**
* Press buzzer during round
* See their ranking after pressing

---

# 4. 🖥️ Platform Scope

## 4.1 Admin Application

* Mobile app built with **Flutter** (Dart)
* Targets **Android** (primary) and **iOS** (secondary)
* Distributed as APK / Play Store / App Store
* Embeds:

  * Local HTTP server (using `shelf`)
  * WebSocket server for real-time communication
  * Admin dashboard (native Flutter UI)
  * Player web interface (served as static HTML/CSS/JS)

## 4.2 Player Interface

* Browser-based web page
* Served locally by the Flutter app's embedded server
* Works on Android, iPhone, tablet, laptop browsers
* Players access via `http://<admin-phone-ip>:3000`

## 4.3 Network Scope

* Local WiFi only
* No internet required
* Admin phone and player devices must be on the same WiFi network

---

# 5. 🔑 Core Features

---

# 5.1 Automatic Local Hosting

When admin launches the app:

* HTTP + WebSocket server starts automatically
* Admin dashboard loads as the home screen
* Device WiFi IP detected automatically
* Join link displayed automatically
* QR generated automatically

Admin performs no technical setup.

---

# 5.2 Join Link Display

Admin panel must show:

```
http://<device-wifi-ip>:3000
```

## Required Controls

* **QR + link shown in a bottom sheet / modal** (triggered by the "QR" button in the admin header)
* Copy link button
* Share link button (native share sheet)
* Refresh link button (in case network changes)
* Modal can be dismissed by swiping down or tapping outside

> **Implementation note:** the join link and QR are not always visible. The admin opens the modal when onboarding players, keeping the main layout clean.

---

# 5.3 QR Code Joining

System must:

* Generate QR from join URL (using `qr_flutter`)
* Display in admin panel via bottom sheet
* Support projection (large, clear QR code)
* Allow one-click regenerate

Purpose: players scan and join instantly.

---

# 5.4 Team Name Join Requirement (MANDATORY)

## Description

Players **must enter a team name before accessing the buzzer**.

This ensures:

* Every buzz tied to a team
* Admin can identify presses instantly
* Accurate result exports
* Duplicate press prevention

---

## Join Flow

1. Player opens link in browser
2. Join screen appears (served by embedded server)
3. Player enters team name
4. System validates name via WebSocket
5. Player enters buzzer screen

---

## Validation Rules

* Required field
* Trim whitespace
* Max 30 characters
* No duplicates allowed
* Server enforces uniqueness

---

## Error Handling

* Show error if empty name
* Show error if duplicate name
* Allow retry without reload

---

# 5.5 Player Join List

Admin must see live list of connected teams.

### Each record shows:

* Team name
* Join order
* Online/offline status
* Whether they already buzzed

### Admin Controls

* Remove team
* Lock join list
* Clear list

---

# 5.6 Buzzer Round Control

Admin panel must include:

* Open Buzzer
* Close Buzzer
* Reset Round
* Next Round

### System Behavior

* Only presses during open state count
* Duplicate presses ignored
* Late presses blocked
* Order stored instantly via WebSocket

---

# 5.7 Real-Time Ranking System

System must:

* Assign rank based on press order
* Show ranking instantly on admin panel (native Flutter widget)
* Show rank immediately to player (via WebSocket → browser)
* Lock order when round closes

### Display Example

1. Team Alpha
2. Team Beta
3. Team Gamma

---

# 5.8 Round Timer

Admin must be able to:

* Set round duration
* Start countdown timer
* Auto-close buzzer when timer ends
* Show countdown on screen
* Play alert when timer finishes

### Modes

* Manual open/close
* Auto timer mode
* Sudden death mode (future)

---

# 5.9 Sound Feedback System

Optional sounds (played via `audioplayers`):

* Round start sound
* First buzz sound
* Every buzz sound
* Timer end sound

Admin can toggle sounds on/off.

---

# 5.10 Player Interface Requirements

> **Note:** The player interface is a web page (HTML/CSS/JS) served by the embedded HTTP server. It communicates with the Flutter app via WebSocket.

## Join Screen

* Team name input
* Join button
* Error display
* Clean mobile layout

## Buzzer Screen

* Large buzzer button
* Team name shown
* Status indicator (Waiting / Round Open / Round Closed)
* Rank shown after buzz
* Button disabled after press
* Vibration feedback on buzz (via browser Vibration API)

---

# 5.11 Session & Round Management

System must track:

* Current round number
* Results per round
* Winner history
* Option to export results

### Export Options

* CSV file — includes columns: round, rank, teamName, buzzTime
* JSON file — full session object with round-by-round results
* Export via native share sheet or save to device storage

---

# 5.12 In-Session Name Change Requests

Players may request a team name change after joining.

## Player Flow

1. Player taps the edit icon on the buzzer screen (in browser)
2. Enters a new team name
3. Request is sent to the admin panel via WebSocket

## Admin Flow

1. Pending request appears in the **Name Requests** panel
2. Admin sees: old name → new name
3. Admin taps **Approve** or **Deny**
4. Player is notified of the result instantly via WebSocket

## Rules

* New name must pass same validation as join (unique, max 30 chars, non-empty)
* Only one pending request per player at a time
* Denied requests can be retried

---

# 6. 🎨 UX & Branding Requirements

## 6.1 Brand Theme

The application uses the **ZENITH'26 brand identity**:

| Token | Value | Usage |
|---|---|---|
| Background primary | `#0a0c10` | Main app background |
| Background secondary | `#12151c` | Cards, panels |
| Background hover | `#161921` | Interactive press states |
| Accent (gold) | `#c8a855` | Buttons, highlights, borders |
| Accent hover | `#b8963e` | Button press |
| Text primary | `#eae6df` | Main readable text |
| Text muted | `#9a9489` | Secondary labels |
| Border | `#2a2520` | Panel borders |
| Success | `#4ade80` | Connected / approved states |
| Danger | `#f87171` | Error / remove states |

## 6.2 Iconography

* Use **Material Icons** and **Cupertino Icons** from Flutter's built-in icon sets
* Custom SVG icons via `flutter_svg` where needed
* Standard icon sizes follow Flutter's default Material sizing
* Icons used: play, stop, skip, reset, trash, lock (open/closed), edit (pencil), close (X), file, QR grid
* Lock button must visually change state (gold highlight when locked, gray when unlocked)

## 6.3 Application Identity

* `productName`: **ZenBuzzer**
* `appId`: `com.zenith.buzzer`
* App icon: Custom ZenBuzzer icon (placed in `android/app/src/main/res/` and `ios/Runner/Assets.xcassets/`)
* No default system navigation bar override
* Title bar / app bar text: `ZenBuzzer`

## 6.4 Admin UI (Flutter Native)

* Large readable buttons with icons
* Dark-themed layout matching brand
* Clear status indicators (IDLE / OPEN / CLOSED badges with color coding)
* Minimal text clutter
* Round number and state displayed in the app bar at all times
* Keep screen awake during active session (`wakelock_plus`)

## 6.5 Player UI (Web-based, served by embedded server)

* Extremely simple mobile layout
* Large gold buzzer button with CSS pulse animation when round is open
* Fast response with vibration feedback (browser Vibration API)
* Works on low-end Android and iPhone browsers
* Shows team name, buzzer status, and rank after buzzing

---

# 7. ⚙️ Non-Functional Requirements

## Performance

* Ranking latency under 100ms on LAN
* Support 100+ players
* Instant WebSocket updates
* Lightweight embedded server (minimal resource usage on phone)

## Reliability

* Must work offline (local WiFi only)
* Handle WiFi reconnection (WebSocket auto-reconnect in player JS)
* Prevent duplicate buzzes
* Keep screen awake during session

## Security

* Local network only
* No external APIs
* No internet dependency

---

# 8. 📦 Installation & Deployment

## Admin Flow

1. Install ZenBuzzer from APK / Play Store
2. Connect to WiFi network
3. Launch app → server starts automatically
4. Admin dashboard opens as home screen
5. Tap QR button → share join link with players
6. Players scan QR → join via browser
7. Quiz starts

No commands, no configuration.

## Android Permissions Required

* `INTERNET` — hosting local server
* `ACCESS_WIFI_STATE` — detecting WiFi IP address
* `ACCESS_NETWORK_STATE` — network connectivity check
* `VIBRATE` — haptic feedback

---

# 9. 🔮 Future Enhancements

* iOS App Store release
* Multi-room sessions
* Score tracking system
* Hardware buzzer integration
* Tournament mode
* Leaderboard view
* Cloud sync option
* In-app player mode (join as player within the Flutter app)

---

# 10. ✅ Success Metrics

* Admin can start session in under 1 minute
* Players join within 10 seconds via QR
* Zero ranking errors during session
* Stable performance with 100+ players
* Positive usability feedback from non-technical hosts
* App runs smoothly on mid-range Android devices

---

# 11. 🛠️ Technical Stack

| Component | Technology |
|---|---|
| Admin App | Flutter (Dart) |
| State Management | Riverpod |
| HTTP Server | `shelf` + `shelf_router` |
| WebSocket | `web_socket_channel` |
| Player UI | Static HTML/CSS/JS (served by embedded server) |
| QR Generation | `qr_flutter` |
| Network Detection | `network_info_plus` |
| Sound Effects | `audioplayers` |
| Export | `csv`, `share_plus`, `path_provider` |
| Screen Wakelock | `wakelock_plus` |
| Target Platforms | Android (primary), iOS (secondary) |

---

# 📌 End of Document

**ZenBuzzer – PRD v3.0 (Flutter Mobile)**
