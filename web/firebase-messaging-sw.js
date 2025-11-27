// ✅ Firebase Cloud Messaging Service Worker (for Web Push Notifications)

importScripts("https://www.gstatic.com/firebasejs/9.6.11/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/9.6.11/firebase-messaging-compat.js");

// 🔹 Your Firebase Config (from firebase_options.dart)
firebase.initializeApp({
  apiKey: "AIzaSyAX0-Hb3itBjb7ztEwAXgeSFIWqwQm5Zic",
  appId: "1:80581605983:web:4f10d4892d9c337261f9ea",
  messagingSenderId: "80581605983",
  projectId: "e-book-972c1",
  authDomain: "e-book-972c1.firebaseapp.com",
  storageBucket: "e-book-972c1.firebasestorage.app",
});

// 🔹 Initialize Firebase Messaging
const messaging = firebase.messaging();

// 🔹 Handle Background Messages
messaging.onBackgroundMessage(function (payload) {
  console.log("📩 Received background message: ", payload);
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: "/icons/Icon-192.png", // optional icon
  };

  return self.registration.showNotification(notificationTitle, notificationOptions);
});
