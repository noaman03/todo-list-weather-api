# Todo List App with Weather Integration

A simple and clean Todo List mobile app built using Flutter, featuring offline local storage using SQLite (sqflite) and real-time weather data using a Weather API.  
No login required — lightweight, fast, and secure.

---

## 🚀 Features
- Add, edit, and delete todos
- Mark tasks as completed
- Local offline storage using **sqflite**
- Integrates with **Weather API** to show:
  - Temperature
  - Weather condition (sunny, cloudy, rainy...)
  - City name
- Automatic theme based on weather (optional)
- Clean modern UI
- dark & light mode

---

## 🧰 Tech Stack
- **Flutter**
- **Dart**
- **sqflite** (local database)
- **http** package for API requests
- Weather API (e.g., OpenWeatherMap)

---

## 📸 Screenshots

<img width="1466" height="3101" alt="Screenshot_20251124_012209" src="https://github.com/user-attachments/assets/c1fc3c16-13d9-4fa1-9c80-76f362cd719a" />
<img width="1466" height="3101" alt="Screenshot_20251124_012225" src="https://github.com/user-attachments/assets/06b136b5-65a2-4e1c-9208-6bfdef7d313a" />
<img width="1466" height="3101" alt="Screenshot_20251124_012250" src="https://github.com/user-attachments/assets/73077ea1-a1c7-4373-8c13-272f0ddbb07a" />
<img width="1466" height="3101" alt="Screenshot_20251124_012304" src="https://github.com/user-attachments/assets/c3de9579-ae04-417b-ab37-b899c31df5e6" />
<img width="1466" height="3101" alt="Screenshot_20251124_012318" src="https://github.com/user-attachments/assets/8a59440e-9a32-499d-94d5-f43822158b7e" />



---

## 🏗️ Architecture
- Simple MVC-style structure
- Local database service for todos
- Weather service to fetch API data
- Provider / setState (whichever you used) for state management

---

## ⚙️ Installation

```bash
git clone https://github.com/YOUR_USERNAME/todo-weather-app.git
cd todo-weather-app
flutter pub get
flutter run
