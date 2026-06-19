<div align="center">

# 🛡️ Smart Surveillance for Missing Child

### AI-Powered Real-Time Child Identification System

[![Python](https://img.shields.io/badge/Python-14354C?style=for-the-badge&logo=python&logoColor=white)](https://python.org)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Flask](https://img.shields.io/badge/Flask-000000?style=for-the-badge&logo=flask&logoColor=white)](https://flask.palletsprojects.com)
[![TensorFlow](https://img.shields.io/badge/Machine_Learning-FF6F00?style=for-the-badge&logo=tensorflow&logoColor=white)](https://tensorflow.org)
[![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://docker.com)

<br/>

![Banner](https://images.unsplash.com/photo-1557597774-9d273605dfa9?w=1200&h=400&fit=crop&q=80)

<br/>

[🐛 Report Bug](../../issues) · [✨ Request Feature](../../issues)

</div>

---

## 📌 Overview

**Smart Surveillance for Missing Child** is an AI-powered system designed to identify and locate missing children in real-time. It bridges a cross-platform mobile application for field agents with a high-performance machine learning backend capable of advanced facial recognition and matching.

> Upload a photo from the field → AI matches it against a missing-children database → get instant results.

---

## ✨ Key Features

| Feature | Description |
|---|---|
| 🧠 **High-Accuracy Facial Recognition** | Custom CNN + Multiclass SVM (FaceNet) for facial feature extraction and matching |
| 📱 **Cross-Platform Mobile App** | Built with Flutter — agents upload photos and get real-time results from the field |
| ⚙️ **Scalable Python API** | Dedicated backend for secure image processing, feature extraction & database queries |
| 🚨 **Instant Match Alerts** | Streamlined data flow for rapid response when a potential match is found |
| 🔐 **Secure Auth & Sync** | Appwrite-powered authentication and real-time data synchronization |
| 🐳 **Fully Containerized** | Dockerized backend for consistent deployment across environments |

---

## 🛠️ Tech Stack

### Mobile App
- **Flutter** + **Dart** — cross-platform UI
- **Appwrite** — authentication & real-time sync

### Machine Learning Backend
- **Python** + **Flask** — REST API
- **CNN (Convolutional Neural Network)** — facial feature extraction
- **Multiclass SVM (FaceNet)** — face classification & matching
- **Docker** — containerized deployment

---

## 🏗️ Architecture

```
smart-surveillance-missing-child/
│
├── 📱 SafeChild-Missing-Child-Identification-System-...-main/
│   └── Flutter mobile app — UI, state management, API integration
│
└── ⚙️ backend/
    └── SafeChild-...-api/
        ├── main.py                 # Flask API entry point
        ├── requirements.txt        # Python dependencies
        └── models/                 # Pre-trained Multiclass SVM (.pkl) files
```

**How it works:**

```
📷 Photo captured in field
        │
        ▼
📱 Flutter app uploads image
        │
        ▼
⚙️  Flask API receives request
        │
        ▼
🧠 CNN extracts facial features
        │
        ▼
🔍 Multiclass SVM matches against database
        │
        ▼
🚨 Match result returned to agent in real-time
```

---

## 🚀 Getting Started

### Prerequisites

- [Python 3.9+](https://python.org/downloads)
- [Flutter SDK](https://flutter.dev/docs/get-started/install)
- A connected device or emulator

---

### 1. Backend Setup

```bash
# Navigate to the backend directory
cd backend/SafeChild-Missing-Child-Identification-System-Using-Deep-Learning-And-Multiclass-SVM-api

# Install dependencies
pip install -r requirements.txt

# Run the API server
python main.py
```

✅ API will be live and ready to receive requests.

---

### 2. Frontend Setup

```bash
# Open a new terminal and navigate to the mobile app directory
cd SafeChild-Missing-Child-Identification-System-Using-Deep-Learning-And-Multiclass-SVM-main

# Fetch Flutter dependencies
flutter pub get

# Run on a connected device or emulator
flutter run
```

✅ App will launch on your connected device/emulator.

---

## 🧠 How the Model Works

```
Facial Recognition Pipeline
├── Image Preprocessing     → Normalize, resize, align face
├── Feature Extraction      → CNN generates facial embeddings
├── Classification          → Multiclass SVM matches embeddings
└── Result                 → Match confidence score + identity
```

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

```bash
# Fork the repo
# Create your feature branch
git checkout -b feature/amazing-feature

# Commit your changes
git commit -m "Add amazing feature"

# Push to the branch
git push origin feature/amazing-feature

# Open a Pull Request
```

---

## ⚠️ Disclaimer

This project is built for **educational and research purposes** to demonstrate AI-powered facial recognition systems. Any real-world deployment for child safety must comply with local laws, data privacy regulations, and ethical AI guidelines.

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

---

## 👨‍💻 Author

**Jayesh Bhoge**

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0077B5?style=for-the-badge&logo=linkedin)](https://linkedin.com/in/jayesh-bhoge-1b246a267)
[![GitHub](https://img.shields.io/badge/GitHub-Follow-181717?style=for-the-badge&logo=github)](https://github.com/jayeshbhoge3-jy)
[![Portfolio](https://img.shields.io/badge/Portfolio-Visit-FF5722?style=for-the-badge&logo=google-chrome&logoColor=white)](https://jayeshbhoge.vercel.app/)

---

<div align="center">

⭐ **If you found this project useful, please give it a star!** ⭐

*Built with ❤️ by Jayesh Bhoge*

</div>
