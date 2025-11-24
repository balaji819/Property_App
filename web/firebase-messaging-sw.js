importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyD-vOgXYrEl0HnWBcmd7AqM6krTQHr1VIo",
  authDomain: "sample-project-42422.firebaseapp.com",
  projectId: "sample-project-42422",
  storageBucket: "sample-project-42422.firebasestorage.app",
  messagingSenderId: "669980023976",
  appId: "1:669980023976:web:4443c59aa485dd5755369d",
  measurementId: "G-L14SWSBHTW"
});

const messaging = firebase.messaging();

// OPTIONAL: For background messages
messaging.onBackgroundMessage(function(payload) {
  console.log("Received background message ", payload);

  self.registration.showNotification(payload.notification.title, {
    body: payload.notification.body,
  });
});
