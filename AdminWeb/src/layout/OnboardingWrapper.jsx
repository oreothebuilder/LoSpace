import React, { useEffect, useState } from "react";
import { Navigate, Outlet, useLocation } from "react-router-dom";
import {
  doc,
  getDoc,
  collection,
  query,
  where,
  getDocs,
  onSnapshot,
  setDoc,
  serverTimestamp,
} from "firebase/firestore";
import { signOut } from "firebase/auth";
import { auth, db } from "../lib/firebase";
import { Loader2 } from "lucide-react";

/**
 * OnboardingWrapper
 * Enforces the strict onboarding flow:
 * 1. User must have an Owner Profile (with status).
 * 2. User must have at least one Space.
 *
 * Flow:
 * - Loading -> Spinner
 * - No Space / No Owner Doc -> Redirect to /onboarding
 * - Status === 'pending' -> Redirect to /under-review
 * - Status === 'approved' -> Allow access to protected routes
 */
const OnboardingWrapper = () => {
  const [status, setStatus] = useState("loading"); // loading, onboard, pending, approved
  const [logs, setLogs] = useState([]);

  const addLog = (msg) => {
    console.log(msg); // Also log to console
    setLogs((prev) => [...prev, `${new Date().toLocaleTimeString()}: ${msg}`]);
  };

  useEffect(() => {
    let unsubscribeOwner = null;
    addLog("Mounting OnboardingWrapper...");

    if (!navigator.onLine) addLog("WARNING: Browser is offline");

    const setupListener = (user) => {
      addLog(`Auth confirmed: ${user.uid}`);
      addLog("Setting up Firestore onSnapshot...");

      try {
        unsubscribeOwner = onSnapshot(
          doc(db, "owners", user.uid),
          async (docSnap) => {
            addLog(`Owner snapshot received. Exists: ${docSnap.exists()}`);
            try {
              if (!docSnap.exists()) {
                addLog("No owner doc. Checking whitelist/invites...");
                // CHECK WHITELIST
                const q = query(
                  collection(db, "whitelisted_users"),
                  where("phoneNumber", "==", user.phoneNumber),
                );
                const whitelistSnap = await getDocs(q);

                if (!whitelistSnap.empty) {
                  addLog("Found in whitelist! Creating profile...");
                  const inviteData = whitelistSnap.docs[0].data();

                  // Auto-create owner doc
                  await setDoc(doc(db, "owners", user.uid), {
                    name: inviteData.name,
                    phoneNumber: user.phoneNumber,
                    role: inviteData.role, // 'staff', 'manager'
                    mainSpaceId: inviteData.mainSpaceId,
                    mainSpaceName: inviteData.mainSpaceName,
                    status: "approved",
                    createdAt: serverTimestamp(),
                  });
                  // Status will update on next snapshot
                  return;
                }

                addLog("Not whitelisted -> Status: onboard");
                setStatus("onboard");
                return;
              }

              const ownerData = docSnap.data();
              addLog(`Owner status: ${ownerData.status}`);

              // Check spaces (ONLY if not linked to a mainSpaceId already)
              if (!ownerData.mainSpaceId) {
                const spacesQuery = query(
                  collection(db, "spaces"),
                  where("ownerId", "==", user.uid),
                );
                addLog("Checking spaces...");
                const spacesSnapshot = await getDocs(spacesQuery);
                addLog(`Spaces found: ${spacesSnapshot.size}`);

                if (spacesSnapshot.empty) {
                  setStatus("onboard");
                  return;
                }
              } else {
                addLog(
                  "User linked to space via mainSpaceId. Skipping space ownership check.",
                );
              }

              // Set final status based on owner doc
              if (
                ownerData.status === "pending" ||
                ownerData.status === "approved"
              ) {
                setStatus(ownerData.status);
              } else {
                setStatus("pending");
              }
            } catch (err) {
              console.error("Error processing logic:", err);
              addLog(`Error processing data: ${err.message}`);
              setStatus("error");
            }
          },
          (error) => {
            console.error("Owner snapshot error:", error);
            addLog(`Snapshot Error: ${error.message} (${error.code})`);
            setStatus("error");
          },
        );
      } catch (err) {
        addLog(`Setup Error: ${err.message}`);
        setStatus("error");
      }
    };

    const unsubscribeAuth = auth.onAuthStateChanged((user) => {
      if (user) {
        setupListener(user);
      } else {
        addLog("Auth state changed: No user (waiting or redirecting)");
      }
    });

    return () => {
      if (unsubscribeOwner) unsubscribeOwner();
      unsubscribeAuth();
    };
  }, []);

  if (status === "loading") {
    return (
      <div
        style={{
          height: "100vh",
          display: "flex",
          justifyContent: "center",
          alignItems: "center",
          background: "#1a1a1a",
          color: "white",
          flexDirection: "column",
          gap: "1rem",
        }}
      >
        <Loader2 className="animate-spin" size={40} color="#BCFF00" />
        <p style={{ fontFamily: "monospace", color: "#666" }}>
          Initializing...
        </p>

        <div
          style={{
            marginTop: "1rem",
            maxHeight: "200px",
            overflowY: "auto",
            fontSize: "12px",
            fontFamily: "monospace",
            color: "#888",
            width: "90%",
            maxWidth: "400px",
            background: "#000",
            padding: "10px",
            borderRadius: "8px",
          }}
        >
          {logs.map((log, i) => (
            <div key={i}>{log}</div>
          ))}
        </div>
      </div>
    );
  }

  // Current Path Handling
  const isOnboardingPath = location.pathname === "/onboarding";
  const isReviewPath = location.pathname === "/under-review";

  if (status === "onboard") {
    return isOnboardingPath ? (
      <Outlet />
    ) : (
      <Navigate to="/onboarding" replace />
    );
  }

  if (status === "pending") {
    return isReviewPath ? <Outlet /> : <Navigate to="/under-review" replace />;
  }

  if (status === "approved") {
    if (isOnboardingPath || isReviewPath) {
      return <Navigate to="/" replace />;
    }
    return <Outlet />;
  }

  if (status === "error") {
    return (
      <div
        style={{
          height: "100vh",
          display: "flex",
          flexDirection: "column",
          justifyContent: "center",
          alignItems: "center",
          background: "#1a1a1a",
          color: "white",
          gap: "1rem",
        }}
      >
        <p className="text-red-400">Connection Error.</p>
        <div style={{ display: "flex", gap: "1rem" }}>
          <button
            onClick={() => window.location.reload()}
            className="btn btn-primary"
            style={{
              padding: "0.5rem 1rem",
              borderRadius: "0.375rem",
              backgroundColor: "#BCFF00",
              color: "black",
              fontWeight: "bold",
              border: "none",
              cursor: "pointer",
            }}
          >
            Retry
          </button>

          <button
            onClick={() => signOut(auth)}
            className="btn btn-secondary"
            style={{
              padding: "0.5rem 1rem",
              borderRadius: "0.375rem",
              backgroundColor: "#333",
              color: "white",
              fontWeight: "bold",
              border: "1px solid #555",
              cursor: "pointer",
            }}
          >
            Sign Out
          </button>
        </div>
      </div>
    );
  }

  return <div>Something went wrong. Please refresh.</div>;
};

export default OnboardingWrapper;
