import { initializeApp } from "firebase/app";
import { getAuth } from "firebase/auth";

import { getFirestore, initializeFirestore } from "firebase/firestore";
import { getStorage } from "firebase/storage";

const firebaseConfig = {
  apiKey: "AIzaSyCFKUJHbJdcrwn6ZoheLkpQqQRqFDCZP80",
  authDomain: "lospace-final-app.firebaseapp.com",
  projectId: "lospace-final-app",
  storageBucket: "lospace-final-app.firebasestorage.app",
  messagingSenderId: "731385981882",
  appId: "1:731385981882:web:b47678f0ef4fa5a3cd0b83",
};

const app = initializeApp(firebaseConfig);
export const auth = getAuth(app);
// Using initializeFirestore with experimentalForceLongPolling to fix "hanging" connections
export const db = initializeFirestore(app, {
  experimentalForceLongPolling: true,
});
console.log("FIREBASE: Forced Long Polling ON");
export const storage = getStorage(app);
