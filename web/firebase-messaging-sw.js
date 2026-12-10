// Shows push notifications while the app is closed or in the background.
// The SDK version must match the one the app loads (firebase_core_web).
importScripts('https://www.gstatic.com/firebasejs/11.9.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/11.9.1/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyAl5FFP2YXSGFiRvKOXCFFtI7dIix9EaNM',
  appId: '1:629885936331:web:05c6920077e497943af14e',
  messagingSenderId: '629885936331',
  projectId: 'smart-scheduling-engine',
});

// Messages carry a `notification` block, which the SDK displays by itself;
// creating the messaging instance is what lets it do so.
firebase.messaging();
