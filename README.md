# BWD Bus Application – Bhiwandi Bus Assistant

A multilingual bus information application developed using **Flutter and Dart** to help users search for bus routes and access transport information for **ST, TMT, and KDMT** services.

The application supports English, Hindi, and Marathi, providing users with a simple way to find bus-route information by selecting their transport service, source, and destination.

## Features

- **Multiple Transport Services:** Supports ST, TMT, and KDMT bus information.
- **Multilingual Interface:** Supports English, Hindi, and Marathi.
- **Bus Route Search:** Search for available routes by selecting source and destination stops.
- **Route Information:** View matching bus routes and their available journey details.
- **Route Stop Information:** Access the stops included in a selected route.
- **Departure Information:** View available departure details and frequency where provided in the dataset.
- **Language Selection:** Choose the preferred language when using the application.
- **Admin Panels:** Separate administrative panels for ST, TMT, and KDMT transport information.

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Application development framework |
| Dart | Programming language |
| JSON | Storage of transport and route information |
| HTML | Admin panel structure |
| CSS | Admin panel styling |
| JavaScript | Admin panel functionality |
| Python | Admin password configuration script |

## Project Structure

```text
bwd_bus/
│
├── assets/
│   ├── data/
│   │   ├── st.json
│   │   ├── tmt.json
│   │   ├── kdmt.json
│   │   └── page2.json
│   └── images/
│       └── logo.jpg
│
├── lib/
│   ├── main.dart
│   ├── app_state.dart
│   ├── theme.dart
│   ├── admin_link.dart
│   ├── data/
│   ├── screens/
│   └── widgets/
│
├── tools/
│   └── set_admin_password.py
│
├── web/
│   └── admin/
│       ├── auth-config.js
│       ├── st/
│       ├── tmt/
│       └── kdmt/
│
├── android/
├── pubspec.yaml
├── pubspec.lock
├── .gitignore
└── README.md
```

*Note: `web/admin/auth-config.js` is a local configuration file and is excluded from the Git repository.*

## Installation and Setup

### Prerequisites

Install the following tools before running the project:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Visual Studio Code](https://code.visualstudio.com/)
- Flutter and Dart extensions in VS Code
- [Python](https://www.python.org/downloads/) (required for the admin password configuration script)

### Steps to Run the Project

1. Open the project folder in Visual Studio Code.
2. Open the terminal in the project directory.
3. Install the required dependencies:

   ```bash
   flutter pub get
   ```

4. Make sure the application logo is available at:

   ```text
   assets/images/logo.jpg
   ```

5. For Android, add the following permission inside the `<manifest>` element in `android/app/src/main/AndroidManifest.xml`:

   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```

6. Run the application using:

   ```bash
   flutter run
   ```

   Alternatively, select **Chrome (web)** as the device in VS Code and press **F5**.

   The web version displays the application inside a phone-sized frame. This behaviour is controlled by `kShowPhoneFrameOnLaptop` in `lib/main.dart`.

## Admin Panels

The project includes three separate admin panels for managing transport information:

- ST Admin Panel
- TMT Admin Panel
- KDMT Admin Panel

The panels are located inside:

```text
web/admin/
```

When the web application is running in Chrome, selecting the **Admin Panel** button opens the corresponding admin panel in a new browser tab.

For a phone or emulator, the admin folder can be hosted separately. For example:

```bash
cd web/admin
python -m http.server 8080
```

The admin base URL can be configured in:

```text
lib/admin_link.dart
```

using `kAdminBaseUrl`.

## Admin Login Configuration

The admin panels display a sign-in screen before loading their panel content.

The password configuration is generated using the Python script:

```bash
python tools/set_admin_password.py
```

Run this command from the project root directory. The script asks for the admin email and password and generates a salted password hash.

**Security Note:** The admin panels are static front-end files. Although the password is stored as a salted hash in the local `auth-config.js` configuration file, this front-end login is not equivalent to secure server-side authentication. For stronger security, the panels should be hosted behind a server-side authentication system.

Do not upload your actual `web/admin/auth-config.js` file or share admin credentials publicly.

## Data Storage

The application uses JSON files to store transport and route information.

The main transport data files are:

- `st.json` – ST transport information
- `tmt.json` – TMT transport information
- `kdmt.json` – KDMT transport information
- `page2.json` – Additional application data

The application reads the bundled JSON data to display matching route information.

## Project Limitations

- Route and transport information depends on the data available in the bundled JSON files.
- The application does not provide live GPS-based bus tracking.
- It does not fetch live timetable updates from transport authorities.
- Online ticket booking and payment are not included.
- The admin panels use front-end authentication rather than a secure server-side login.

## Future Enhancements

- Integration with live transport data, where supported by transport authorities.
- Real-time bus tracking using GPS.
- Secure server-side authentication for admin panels.
- Improved transport data management and update mechanisms.

## Project Information

**Project Name:** BWD Bus Application – Bhiwandi Bus Assistant

**Platform:** Flutter Application

**Developed Using:** Flutter, Dart, JSON, HTML, CSS, JavaScript and Python

**Transport Services:** ST, TMT and KDMT

**Supported Languages:** English, Hindi and Marathi


---

## Application Screenshots

### 1. Welcome and Language Selection

Users can select English, Hindi, or Marathi when opening the application. They can also change their preferred language later through Settings.

![Welcome and Language Selection](screenshots/welcome-LanguageSelection-screen.jpeg)

### 2. Transport Selection

Users can choose from three transport services: ST, TMT, and KDMT.

![Transport Selection](screenshots/transport-selection.jpeg)

### 3. ST Bus Route Search

Users can select their source and destination to search for available Maharashtra State Transport (ST) bus routes.

![ST Route Search](screenshots/st-route-search.jpeg)

### 4. ST Bus Journey Route

Displays the available journey route and relevant stop information for the selected ST bus service.

![ST Journey Route](screenshots/st-journey-route.jpeg)

### 5. TMT Bus Route Search

Users can search for available TMT bus routes by selecting their source and destination.

![TMT Route Search](screenshots/tmt-route-search.jpeg)


### 6. TMT Bus Journey Route

Displays the selected TMT journey route and relevant stop information.

![TMT Journey Route](screenshots/tmt-journey-route.jpeg)


### 7. KDMT Bus Route Search

Users can search for available KDMT bus routes by selecting their source and destination.

![KDMT Route Search](screenshots/kdmt-route-search.jpeg)


### 8. KDMT Bus Journey Route

Displays the selected KDMT journey route and relevant stop information.

![KDMT Journey Route](screenshots/kdmt-journey-route.jpeg)


### 9. KDMT Admin Panel

The KDMT Admin Panel provides an interface for managing KDMT route information.

![KDMT Admin Panel](screenshots/kdmt-admin-panel.jpeg)