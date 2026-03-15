# Nightmare Daily 🩸

**Nightmare Daily** is a premium horror reading and audio app that delivers exactly two chilling stories per day — one for the Morning, and one for the Night. Designed with a pure black, distraction-free minimalist interface, it immerses readers in terrifying flash fiction and fully narrated audio nightmares.

### 🦇 Core Features
* **The Daily Drop:** Exactly two stories unlock each day. No endless scrolling, just curated dread.
* **Offline-First Architecture:** Stories are fetched once from the cloud and cached locally forever. Read or listen anywhere, completely offline.
* **Immersive Audio:** Background audio playback with lock-screen controls, seamless pausing for calls, and a custom scrubber.
* **Visceral Aesthetics:** Pitch-black UI (`#000000`) paired with elegant serif typography (Cormorant Garamond & Merriweather) for a premium reading experience.
* **Automated Hauntings:** Cloud Messaging wakes the device when a new nightmare arrives, complete with custom blood-red in-app notification banners.

### 🛠️ Tech Stack
* **Framework:** Flutter (Dart)
* **State Management:** Riverpod (AsyncNotifier & sealed state classes)
* **Local Storage:** Hive (TypeAdapters for permanent offline caching)
* **Backend & Database:** Firebase Firestore
* **Push Notifications:** Firebase Cloud Messaging (FCM) + `flutter_local_notifications`
* **Audio:** `just_audio` + `audio_session`