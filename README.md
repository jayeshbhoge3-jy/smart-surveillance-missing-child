# 🛡️ Smart Surveillance for Missing Child (Safe Kids)

<div align="center">
  <img src="https://img.shields.io/badge/Python-14354C?style=for-the-badge&logo=python&logoColor=white" alt="Python" />
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Machine_Learning-FF6F00?style=for-the-badge&logo=tensorflow&logoColor=white" alt="Machine Learning" />
  <img src="https://img.shields.io/badge/Flask-000000?style=for-the-badge&logo=flask&logoColor=white" alt="Flask" />
</div>

<br/>

An AI-powered system designed to identify and locate missing children in real-time. This project bridges a cross-platform mobile application for field agents with a high-performance machine-learning backend capable of advanced facial recognition and matching.

---

## 🚀 Key Features

* **High-Accuracy Facial Recognition:** Utilizes customized Convolutional Neural Networks (CNN) and Multiclass SVM (FaceNet) to analyze and match facial features against a dynamic database.
* **Cross-Platform Mobile Interface:** A fluid, modern mobile application built with Flutter, allowing authorities and agents to upload photos and receive real-time match results from the field.
* **Scalable Python API:** A dedicated backend architecture to securely handle image processing, feature extraction, and database communication.
* **Instant Match Alerts:** Streamlined data flow ensuring rapid response times when a potential match is identified.

---

## 📁 Repository Structure

This repository is structured as a monorepo containing both the frontend application and the backend API:

* 📱 **`/SafeChild-Missing-Child-Identification-System...`**: The mobile frontend built with Flutter and Dart. Contains all UI logic, state management, and API integration.
* ⚙️ **`/backend`**: The Python environment handling the heavy lifting. Contains the API routing (`main.py`), dependency lists (`requirements.txt`), and the pre-trained Multiclass SVM models (`.pkl` files).

---

## 🛠️ Getting Started

### Prerequisites
To run this system locally, ensure you have the following installed:
* [Flutter SDK](https://flutter.dev/docs/get-started/install)
* [Python 3.9+](https://www.python.org/downloads/)

### 1. Backend Setup

Navigate to the backend directory and spin up the server:

```bash
cd backend/SafeChild-Missing-Child-Identification-System-Using-Deep-Learning-And-Multiclass-SVM-api
# Install required dependencies
pip install -r requirements.txt

# Execute the main application
python main.py


### 2. Frontend Setup

Open a new terminal, navigate to the mobile app directory, and launch the application:

```bash
cd SafeChild-Missing-Child-Identification-System-Using-Deep-Learning-And-Multiclass-SVM-main
# Fetch dependencies
flutter pub get

# Run on a connected device or emulator
flutter run
