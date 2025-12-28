# Slotly – Appointment Booking System (Flutter)

## 📌 Project Overview
**Slotly** is a mobile-based appointment booking application developed using **Flutter**.  
It allows patients to book appointments with doctors and provides an admin module to manage doctor details.  
The application also integrates an **AI-powered Health Assistant** using the **Gemini Flash 2.5 model**, offering general health guidance in a friendly, conversational manner.

---

## ❓ Problem Statement
Traditional appointment booking systems are often manual, leading to scheduling conflicts, long waiting times, and inefficient record management.  
Slotly provides a digital solution that allows patients to easily view doctors, book appointments, and track their schedules, while giving administrators the ability to manage doctor information efficiently.

---

## 🎯 Objectives
- To develop a user-friendly appointment booking system
- To digitize and simplify the appointment scheduling process
- To provide separate modules for admin and patient users
- To integrate an AI-based health assistant for general health guidance
- To implement REST API concepts using HTTP communication

---

## 🧩 System Modules

### 🔹 Admin Module
The Admin module allows administrators to:
- Sign up and log in to the system
- Perform CRUD operations on doctor data (Create, Read, Update, Delete)
- Manage doctor information available on the Slotly platform

Authentication state is maintained using **Shared Preferences**.

---

### 🔹 Patient Module
The Patient module allows users to:
- View all available doctors and their details
- Book appointments with doctors
- View appointment history, including:
    - Upcoming appointments
    - Cancelled appointments
    - Total appointments
- Access the AI Health Assistant for general health guidance

---

## 🤖 AI Health Assistant
Slotly includes an AI Health Assistant powered by **Gemini Flash 2.5 API**.

**Key Characteristics:**
- Provides general health-related information
- Friendly and conversational responses
- Does not diagnose or prescribe medication

**Limitations:**
- Uses the free tier of Gemini API
- Limited number of tokens
- Maximum **20 requests per day**

> These limitations can be resolved by upgrading to a paid API plan.

---

## 🛠️ Technologies & Tools Used

**Frontend:**
- Flutter (Dart)
- Material UI

**Backend / Data Handling:**
- REST APIs using HTTP requests
- Firebase REST API

**Storage:**
- Shared Preferences for login/session management

**APIs & Services:**
- Gemini Flash 2.5 AI Model
- Firebase REST API

**Flutter Packages:**
- `http` – for REST API communication
- `shared_preferences` – for storing login state
- `flutter_dotenv` – for secure API key management
- `url_launcher` – for opening external links
- `intl` – for date and time formatting

---


