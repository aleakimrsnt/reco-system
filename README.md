# reco_system

> An image-processing mobile application for detecting recyclable materials and providing upcycling project recommendations.

---

## Table of Contents

- [About](#about)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
- [Usage](#usage)
- [Developers](#developers)
- [License](#license)

---

## About

RECO-System allows users to capture or upload images of waste materials and identify recyclable items using trained object detection models. It helps improve waste segregation by guiding users on different ways to upcycle recyclable materials, while also providing a platform to share and sell their creations.

---

## Features

- Image-based recyclable material detection
- Object detection and segmentation using YOLOv8
- Detects both recyclable and non-recyclable materials (non-recyclables are labeled accordingly)
- Community platform for sharing, selling, and interacting with other users
- User authentication and data storage via Firebase
- Cross-platform mobile app built with Flutter

---

## Tech Stack

| Layer              | Technology  |
|--------------------|-------------|
| Frontend           | Flutter      |
| Backend / Database | Firebase     |
| ML Model           | YOLOv8       |
| Languages          | Dart, Python |

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install)
- [Python 3.x](https://www.python.org/)
- Firebase account

```sh
flutter pub get
pip install ultralytics
```

### Installation

1. Clone the repository
```sh
git clone https://github.com/github_username/reco_system.git
cd reco_system
```

2. Install Flutter dependencies
```sh
flutter pub get
```

3. Set up Firebase
   - Create a Firebase project
   - Download `google-services.json` (Android) or `GoogleService-Info.plist` (iOS)
   - Place the config file in the appropriate directory

4. Run the app
```sh
flutter run
```

---

## Usage

1. Open the app and sign in or create an account
2. Capture or upload an image of a waste material
3. The app detects and classifies the material as recyclable or non-recyclable, then proceeds to the segmentation of the image.
5. View upcycling recommendations for recyclable items
6. Share or sell your creations on the community platform

---

## Developers

| Name                       | Role        |
|----------------------------|-------------|
| Brigitte C. Estolatan      | Developer   |
| Mikaela Rose C. Sanota     | Developer   |
| Nathalie Deanna R. Uba     | Developer   |

---

## License

This project is licensed under the MIT License. See `LICENSE` for more information.
