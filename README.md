#  Hotspot Host Onboarding Questionnaire (Flutter)

A beautiful, functional Flutter-based onboarding flow for **Hotspot Hosts** —

---

##  Preview

| Experience Selection                                                                                      | Onboarding Question                                                                                       | Submission                                                                                                |
| --------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| <img src="https://github.com/user-attachments/assets/2a1499f0-4563-44e7-a071-1cd25ba5cc06" width="360" /> | <img src="https://github.com/user-attachments/assets/c244c564-31b0-41f6-83a9-a5354e09844a" width="360" /> | <img src="https://github.com/user-attachments/assets/3efd61a2-f012-43c3-ac7b-9ea754976100" width="360" /> |

>  All screens are fully functional with animations, gradients, and media recording.

---

## 🎥 Demo Video

https://drive.google.com/file/d/1jzR-HQ3F0i01JUatHFpNo9nqvnkq4BNN/view?usp=sharing

---

##  Project Overview

This Flutter app consists of two main screens:

### 1️) Experience Selection Screen

* Fetches experiences dynamically from the API.
* Displays image cards with grayscale unselected states.
* Supports multiple selections and border highlights.
* Includes a 250-character multiline description field.
* Uses **Riverpod** for state management.

### 2️) Onboarding Question Screen

* Text input up to 600 characters.
* **Audio recording** with real-time waveform visualization.
* **Video recording** with preview and delete options.

---

##  Setup Instructions

### 1️) Clone the Repository

git clone this repository

### 2️) Install Dependencies
```
flutter pub get
```
### 3️) Run the App
```
flutter run
```

---

##  Libraries Used

| Library                  | Purpose                            |
| ------------------------ | ---------------------------------- |
| **flutter_riverpod**     | State management                   |
| **dio**                  | Networking and API calls           |
| **cached_network_image** | Optimized image loading            |
| **flutter_svg**          | SVG rendering                      |
| **image_picker**         | Video capture and selection        |
| **path_provider**        | File management                    |
| **permission_handler**   | Requesting permissions             |
| **audio_waveforms**      | Real-time audio waveform rendering |
| **sound_stream**         | Access raw microphone amplitude    |
| **uuid**                 | Generate unique file IDs           |

---

##  API Details

**Endpoint:**

```
GET https://staging.chamberofsecrets.8club.co/v1/experiences?active=true
```

**Response Example:**

```json
{
  "message": "string",
  "data": {
    "experiences": [
      {
        "id": 0,
        "name": "string",
        "tagline": "string",
        "description": "string",
        "image_url": "string",
        "icon_url": "string"
      }
    ]
  }
}
```

---

##  Folder Structure

```
lib/
├── main.dart
├── models/
│   └── experience.dart
├── state/
│   └── experience_state.dart
├── screens/
│   ├── experience_selection_screen.dart
│   └── onboarding_question_screen.dart
└── widgets/
    └── experience_card.dart
```

---


##  State Management

Implemented using **Riverpod**:
---

##  Audio & Video Features

| Feature            | Implementation                       |
| ------------------ | ------------------------------------ |
| Audio Recording    | `audio_waveforms` package            |
| Real-Time Waveform | `sound_stream` mic amplitude painter |
| Video Recording    | `image_picker` camera source         |
| File Storage       | `path_provider` local directory      |
| Permissions        | `permission_handler`                 |

---

##  Gradient Button Design

The “Next” button uses a **radial metallic gradient**:

```dart
gradient: RadialGradient(
  center: Alignment(0.0, -0.2),
  radius: 2.5,
  colors: [
    Color(0xFF0C0C0C),
    Color(0xFF1A1A1A),
    Color(0xFF3A3A3A),
    Color(0xFF1A1A1A),
    Color(0xFF0C0C0C),
  ],
  stops: [0.0, 0.3, 0.5, 0.75, 1.0],
)
```

This creates a premium **metallic dark gradient** finish.
---

##  Key Features

✅ API Integration via Dio
✅ Multi-select experience cards
✅ Grayscale & animated selection
✅ 250 & 600 character text fields
✅ Riverpod-based state persistence
✅ Real-time waveform recording
✅ Delete & re-record support
✅ Radial gradient metallic buttons
✅ Responsive, dark UI design

---

## Bonus Enhancements

* Animated card slide on selection.
* Metallic gradient hover and press feedback.
* Adaptive layout when keyboard is open.
* Glossy visual polish throughout.

---

##  Developer
** Vishal Maurya**


## Conclusion

This project demonstrates complete Flutter proficiency:

* Advanced UI/UX replication from Figma.
* State management with Riverpod.
* Real-time media recording & waveform visualization.
* Clean, modular, and production-quality code.

Thank You...
