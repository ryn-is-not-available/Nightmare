importScripts("https://www.gstatic.com/firebasejs/10.8.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.8.0/firebase-messaging-compat.js");

// ── 1. YOUR FIREBASE CONFIG ──────────────────────────────────────────────────
const firebaseConfig = {
  apiKey: "AIzaSyCCbqLgbB92hsTcZaL4i2QFtsYJvz59V5E",
  authDomain: "nightmare-daily.firebaseapp.com",
  projectId: "nightmare-daily",
  storageBucket: "nightmare-daily.firebasestorage.app",
  messagingSenderId: "239369954508",
  appId: "1:239369954508:web:d0dc16fcaeec8c271ace69",
  measurementId: "G-Q9C1RBDSL7"
};

// Initialize Firebase in the background
firebase.initializeApp(firebaseConfig);
const messaging = firebase.messaging();

// ── 2. BACKGROUND NOTIFICATION HANDLER ───────────────────────────────────────
// This forces Chrome/Edge to show the popup even if the user is on another tab
// or has the PWA closed entirely.
messaging.onBackgroundMessage(function(payload) {
  console.log("[Firebase SW] Received background message: ", payload);

  const notificationTitle = payload.notification?.title || "Nightmare Daily";
  const notificationOptions = {
    body: payload.notification?.body || "A new story awaits in the dark...",
    // Note: Make sure you have a cool logo inside your web/icons/ folder!
    icon: "/icons/Icon-192.png", 
    badge: "/icons/Icon-192.png",
    data: payload.data
  };

  return self.registration.showNotification(notificationTitle, notificationOptions);
});