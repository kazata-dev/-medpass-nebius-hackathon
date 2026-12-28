# MedPass — Privacy-First Clinical Medication Assistant with NVIDIA Nemotron Vision AI

> **Built for the Nebius AI Builder Hackathon (NVIDIA Track: Best Use of Nemotron 3.5 Super VL)**

**MedPass** is an elderly-friendly, offline-first clinical medication manager and care passport built with Flutter. It helps patients and caregivers track daily medication schedules, generate clinical QR codes and PDF reports for doctors, and optionally interpret medication labels or check drug interactions using **NVIDIA Nemotron 3.5 Super VL** hosted on **Nebius Token Factory**.

---

## Key Features & AI Architecture

### 1. Privacy-First Local Architecture (Offline-First Core)
* **Zero Cloud Lock-in:** All patient profiles, medication logs, alarms, and medical records are stored 100% locally on the user's device via SQLite.
* **Explicit Opt-In AI:** Cloud AI features are strictly optional and require explicit user consent before any request is made.
* **Zero-PII Transmission:** Patient names, ages, genders, and personal identifiers are never sent to external APIs. Only medication photos or anonymized medication lists are processed.

### 2. Smart Label Vision Scan (`NVIDIA Nemotron 3.5 Super VL`)
* **Model Used:** `nvidia/nemotron-3.5-super-vl-120b-a12b`
* **Hosting Provider:** `Nebius Token Factory`
* **How It Works:** Users snap or upload a photo of a medication box or prescription label. **Nemotron 3.5 Super VL** visually reads the label, extracts structured JSON fields (Generic Name, Brand Name, Dosage, Meal Relation, Frequency, and Dispensing Clinic), auto-fills the scheduling form, and generates a 2-sentence elderly-friendly explanation.

### 3. Opt-In Clinical Interaction Check (`Doctor Summary View`)
* Clinicians and caregivers can tap **AI Clinical Interaction Check** on the Care Passport screen to review active medications and allergies for potential drug-to-drug interactions, food-timing advice, and key questions to verify with a prescribing doctor.

### 4. Multilingual Accessibility
* Full interface and clinical summary support in **English (`EN`)**, **Bahasa Melayu (`BM`)**, and **Arabic (`AR`)** with automatic RTL layout switching.

---

## Tech Stack
* **Frontend:** Flutter & Dart (Android)
* **Vision-Language Model:** `nvidia/nemotron-3.5-super-vl-120b-a12b`
* **AI Inference Provider:** Nebius Token Factory (`https://nebius.com`)
* **Local Storage & Utilities:** SQLite (`sqflite`), Local Notifications/Alarms, QR Generator (`qr_flutter`), PDF Export (`pdf` / `printing`), Text-to-Speech (`flutter_tts`).

---

## How to Run Locally

### Prerequisites
* Flutter SDK (3.x or higher)
* A **Nebius Token Factory** API Key

### Setup Instructions
1. **Clone the repository:**
   ```bash
   git clone https://github.com
   cd medpass-nebius-hackathon
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure API Credentials:**
   Create a file at `lib/secrets.dart` (excluded from Git via `.gitignore`) and add your Nebius Token Factory credentials:
   ```dart
   class AppSecrets {
     static const String apiKey = 'YOUR_NEBIUS_API_KEY';
     static const String baseUrl = 'https://nebius.com';
     static const String modelId = 'nvidia/nemotron-3.5-super-vl-120b-a12b';
   }
   ```

4. **Run the application:**
   ```bash
   flutter run
   ```

---

## License
This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.
