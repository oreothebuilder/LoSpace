import React, { useState, useEffect } from "react";
import {
  collection,
  query,
  where,
  getDocs,
  addDoc,
  serverTimestamp,
  doc,
  setDoc,
  getDoc,
  updateDoc,
} from "firebase/firestore";
import { db, auth } from "../lib/firebase";
import {
  Users as UsersIcon,
  Plus,
  Loader2,
  Trash2,
  Shield,
  UserCheck,
  Phone,
} from "lucide-react";

/**
 * Users Page
 * Allows the main owner to manage staff/co-admins.
 * Steps:
 * 1. List all users linked to this space (filtered by mainSpaceId).
 * 2. Add User: Input Name, Phone, Role.
 *    - Creates a document in 'owners' (or 'users') collection with status 'approved' and links them to the space.
 *    - When the user logs in with that phone number, OnboardingWrapper sees they are already linked and lets them in.
 */
const Users = () => {
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [isAdding, setIsAdding] = useState(false);
  const [error, setError] = useState("");

  // Current logged-in owner details (to get the spaceId)
  const [currentOwner, setCurrentOwner] = useState(null);

  // New User Form
  const [formData, setFormData] = useState({
    name: "",
    phoneNumber: "", // +91 format
    role: "staff", // 'manager', 'staff'
  });

  useEffect(() => {
    fetchUsers();
  }, []);

  const fetchUsers = async () => {
    try {
      const uid = auth.currentUser.uid;
      const ownerSnap = await getDoc(doc(db, "owners", uid));

      if (!ownerSnap.exists()) return;

      const ownerData = ownerSnap.data();
      setCurrentOwner(ownerData);

      // We assume users are linked by 'mainSpaceId'
      // If the current user is the owner, they have a mainSpaceId.
      // We want to find ALL owners/users who have the same mainSpaceId.

      if (ownerData.mainSpaceId) {
        const q = query(
          collection(db, "owners"),
          where("mainSpaceId", "==", ownerData.mainSpaceId),
        );
        const snapshot = await getDocs(q);
        const usersList = snapshot.docs.map((d) => ({ id: d.id, ...d.data() }));
        setUsers(usersList);
      }
    } catch (err) {
      console.error("Error fetching users:", err);
    } finally {
      setLoading(false);
    }
  };

  const handleAddUser = async (e) => {
    e.preventDefault();
    setLoading(true);
    setError("");

    try {
      if (!currentOwner?.mainSpaceId) {
        throw new Error("You do not have a space linked to your account.");
      }

      // Basic validation
      if (!formData.phoneNumber.startsWith("+")) {
        // Assume India for now if no code provided
        formData.phoneNumber = "+91" + formData.phoneNumber.replace(/\D/g, "");
      }

      // We need to create a document in 'owners' collection.
      // THE PROBLEM: We don't know the UID until they log in.
      // SOLUTION:
      // 1. We can create a temporary 'invites' collection OR
      // 2. We can't pre-create 'owners' doc without UID.
      //
      // REVISED PLAN:
      // We will create an 'invites' collection.
      // When a user logs in, we check 'invites' for their phone number.
      // If found, we create their 'owners' doc and link them.
      //
      // WAIT using 'invites' requires changing Login logic significantly.
      //
      // ALTERNATIVE (Simpler for MVP):
      // The current Login uses `signInWithPhoneNumber`. Firebase Auth creates the UID.
      // We can't know the UID beforehand.
      // However, we can create a "WhitelistedUser" collection.
      // `OnboardingWrapper` can check:
      // "If no owner doc exists, check 'whitelisted_users' by phone number."
      // "If found, create the owner doc immediately with linked Space ID."

      const whitelistRef = collection(db, "whitelisted_users");

      // Check if already whitelisted
      const q = query(
        whitelistRef,
        where("phoneNumber", "==", formData.phoneNumber),
      );
      const existing = await getDocs(q);

      if (!existing.empty) {
        throw new Error("User with this phone number is already invited.");
      }

      await addDoc(whitelistRef, {
        name: formData.name,
        phoneNumber: formData.phoneNumber,
        role: formData.role,
        mainSpaceId: currentOwner.mainSpaceId,
        mainSpaceName: currentOwner.mainSpaceName || "",
        invitedBy: auth.currentUser.uid,
        createdAt: serverTimestamp(),
        status: "pending_signup",
      });

      alert(
        "User invited! When they log in with this phone number, they will be added to your space.",
      );
      setIsAdding(false);
      setFormData({ name: "", phoneNumber: "", role: "staff" });

      // Refresh list won't show them in "owners" list yet because they haven't signed up.
      // We should probably fetch invites too to show "Pending Invites".
      fetchUsers();
    } catch (err) {
      console.error("Error adding user:", err);
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  // Fetch pending invites to display separately?
  // For now, let's keep it simple. If we can't list "Invited but not joined" users easily
  // mixed with "Active Owners", we might need a separate component or state.
  // Let's add a separate state for invites.
  const [invites, setInvites] = useState([]);

  useEffect(() => {
    const fetchInvites = async () => {
      if (!currentOwner?.mainSpaceId) return;
      try {
        const q = query(
          collection(db, "whitelisted_users"),
          where("mainSpaceId", "==", currentOwner.mainSpaceId),
        );
        const snap = await getDocs(q);
        setInvites(snap.docs.map((d) => ({ id: d.id, ...d.data() })));
      } catch (err) {
        console.error("Error fetching invites", err);
      }
    };
    if (currentOwner) fetchInvites();
  }, [currentOwner, isAdding]); // Reload when adding

  if (loading && !currentOwner) {
    return (
      <div
        style={{
          display: "flex",
          justifyContent: "center",
          paddingTop: "50px",
        }}
      >
        <Loader2 className="animate-spin" color="#BCFF00" />
      </div>
    );
  }

  return (
    <div
      className="animate-fade-in"
      style={{ paddingBottom: "100px", maxWidth: "800px", margin: "0 auto" }}
    >
      <div
        style={{
          display: "flex",
          alignItems: "center",
          justifyContent: "space-between",
          marginBottom: "2rem",
        }}
      >
        <h1
          style={{
            fontSize: "2rem",
            fontWeight: "bold",
            display: "flex",
            alignItems: "center",
            gap: "10px",
          }}
        >
          <UsersIcon /> Team Management
        </h1>
        <button
          className="btn btn-primary"
          onClick={() => setIsAdding(!isAdding)}
        >
          <Plus size={20} /> Add User
        </button>
      </div>

      {isAdding && (
        <div
          className="glass-panel"
          style={{
            padding: "1.5rem",
            marginBottom: "2rem",
            border: "1px solid var(--accent)",
            background: "rgba(188, 255, 0, 0.05)",
          }}
        >
          <h3 style={{ marginTop: 0, marginBottom: "1rem" }}>
            Invite New Member
          </h3>
          {error && (
            <p style={{ color: "var(--danger)", marginBottom: "1rem" }}>
              {error}
            </p>
          )}

          <form
            onSubmit={handleAddUser}
            style={{ display: "grid", gap: "1rem" }}
          >
            <div
              style={{
                display: "grid",
                gridTemplateColumns: "1fr 1fr",
                gap: "1rem",
              }}
            >
              <div>
                <label style={{ fontSize: "0.8rem", color: "gray" }}>
                  Name
                </label>
                <input
                  className="input"
                  placeholder="John Doe"
                  required
                  value={formData.name}
                  onChange={(e) =>
                    setFormData({ ...formData, name: e.target.value })
                  }
                />
              </div>
              <div>
                <label style={{ fontSize: "0.8rem", color: "gray" }}>
                  Phone Number
                </label>
                <input
                  className="input"
                  placeholder="+91 9876543210"
                  required
                  value={formData.phoneNumber}
                  onChange={(e) =>
                    setFormData({ ...formData, phoneNumber: e.target.value })
                  }
                />
              </div>
            </div>

            <div>
              <label style={{ fontSize: "0.8rem", color: "gray" }}>Role</label>
              <select
                className="input"
                value={formData.role}
                onChange={(e) =>
                  setFormData({ ...formData, role: e.target.value })
                }
              >
                <option value="staff">Staff (Can verify bookings)</option>
                <option value="manager">Manager (Can edit settings)</option>
              </select>
            </div>

            <div style={{ display: "flex", gap: "1rem", marginTop: "0.5rem" }}>
              <button
                type="button"
                className="btn"
                onClick={() => setIsAdding(false)}
                style={{ background: "transparent", border: "1px solid #444" }}
              >
                Cancel
              </button>
              <button
                type="submit"
                className="btn btn-primary"
                disabled={loading}
              >
                {loading ? (
                  <Loader2 className="animate-spin" size={16} />
                ) : (
                  "Send Invite"
                )}
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Active Users */}
      <h3 style={{ color: "gray", marginBottom: "1rem" }}>
        Active Members ({users.length})
      </h3>
      <div style={{ display: "grid", gap: "1rem" }}>
        {users.map((user) => (
          <div
            key={user.id}
            className="glass-panel"
            style={{
              padding: "1rem",
              borderRadius: "12px",
              display: "flex",
              alignItems: "center",
              justifyContent: "space-between",
              background: "#1a1a1a",
            }}
          >
            <div style={{ display: "flex", alignItems: "center", gap: "1rem" }}>
              <div
                style={{
                  width: "40px",
                  height: "40px",
                  borderRadius: "50%",
                  background:
                    user.id === auth.currentUser.uid ? "var(--accent)" : "#333",
                  color: user.id === auth.currentUser.uid ? "black" : "white",
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "center",
                  fontWeight: "bold",
                }}
              >
                {user.name?.[0]?.toUpperCase() || <UserCheck size={20} />}
              </div>
              <div>
                <div style={{ fontWeight: "bold" }}>
                  {user.name}
                  {user.id === auth.currentUser.uid && (
                    <span
                      style={{
                        fontSize: "0.7rem",
                        opacity: 0.6,
                        marginLeft: "0.5rem",
                      }}
                    >
                      (You)
                    </span>
                  )}
                </div>
                <div
                  style={{
                    fontSize: "0.8rem",
                    color: "gray",
                    display: "flex",
                    alignItems: "center",
                    gap: "0.5rem",
                  }}
                >
                  <Phone size={12} /> {user.phoneNumber || user.id}
                  <span
                    style={{
                      background: "#333",
                      padding: "1px 6px",
                      borderRadius: "4px",
                      textTransform: "capitalize",
                    }}
                  >
                    {user.role || "Owner"}
                  </span>
                </div>
              </div>
            </div>

            {user.id !== auth.currentUser.uid && (
              <button
                className="btn-icon"
                style={{ color: "var(--danger)" }}
                title="Remove User"
              >
                <Trash2 size={18} />
              </button>
            )}
          </div>
        ))}
        {users.length === 0 && (
          <p style={{ color: "gray", fontStyle: "italic" }}>
            No active members found.
          </p>
        )}
      </div>

      {/* Pending Invites */}
      {invites.length > 0 && (
        <>
          <h3
            style={{ color: "gray", marginTop: "2rem", marginBottom: "1rem" }}
          >
            Pending Invites ({invites.length})
          </h3>
          <div style={{ display: "grid", gap: "1rem" }}>
            {invites.map((invite) => (
              <div
                key={invite.id}
                className="glass-panel"
                style={{
                  padding: "1rem",
                  borderRadius: "12px",
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "space-between",
                  border: "1px dashed #444",
                  opacity: 0.8,
                }}
              >
                <div
                  style={{ display: "flex", alignItems: "center", gap: "1rem" }}
                >
                  <div
                    style={{
                      width: "40px",
                      height: "40px",
                      borderRadius: "50%",
                      background: "#222",
                      color: "gray",
                      display: "flex",
                      alignItems: "center",
                      justifyContent: "center",
                    }}
                  >
                    <Loader2 size={20} className="animate-spin-slow" />
                  </div>
                  <div>
                    <div style={{ fontWeight: "bold" }}>{invite.name}</div>
                    <div style={{ fontSize: "0.8rem", color: "gray" }}>
                      {invite.phoneNumber} • {invite.role}
                    </div>
                  </div>
                </div>
                <button
                  className="btn-icon"
                  style={{ color: "var(--danger)" }}
                  onClick={async () => {
                    if (confirm("Cancel invite?")) {
                      // deleteDoc Logic would go here
                      alert("Placeholder: Delete invite logic");
                    }
                  }}
                >
                  <Trash2 size={18} />
                </button>
              </div>
            ))}
          </div>
        </>
      )}
    </div>
  );
};

export default Users;
