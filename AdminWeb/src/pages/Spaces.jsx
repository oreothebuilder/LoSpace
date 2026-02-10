import React, { useEffect, useState } from "react";
import { collection, onSnapshot, query, orderBy } from "firebase/firestore";
import { db } from "../lib/firebase";
import {
  Plus,
  MapPin,
  IndianRupee,
  Loader2,
  Image as ImageIcon,
  QrCode,
} from "lucide-react";

import AddSpaceModal from "../components/AddSpaceModal";
import SpaceQRDialog from "../components/SpaceQRDialog";

const Spaces = () => {
  const [spaces, setSpaces] = useState([]);
  const [loading, setLoading] = useState(true);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [qrSpace, setQrSpace] = useState(null);

  // Helper to determine if a space is online
  const isSpaceOnline = (space) => {
    // Prioritize isLive if it exists (boolean), otherwise fallback to isActive
    if (typeof space.isLive === "boolean") {
      return space.isLive;
    }
    if (typeof space.isActive === "boolean") {
      return space.isActive;
    }
    // Default to false if neither exists? Or true?
    // Based on "offline" request, default false seems safer, but if we assume old data was active...
    // Let's assume false if completely missing, to encourage fixing data.
    return false;
  };

  useEffect(() => {
    // Real-time listener for spaces
    const q = query(collection(db, "spaces"), orderBy("createdAt", "desc"));

    const unsubscribe = onSnapshot(
      q,
      (snapshot) => {
        const spacesData = snapshot.docs.map((doc) => ({
          id: doc.id,
          ...doc.data(),
        }));

        // Sort: Active first, then inactive (offline)
        spacesData.sort((a, b) => {
          const isAOnline = isSpaceOnline(a);
          const isBOnline = isSpaceOnline(b);

          if (isAOnline === isBOnline) return 0;
          return isAOnline ? -1 : 1;
        });

        setSpaces(spacesData);
        setLoading(false);
      },
      (error) => {
        console.error("Error fetching spaces:", error);
        setLoading(false);
      },
    );

    return () => unsubscribe();
  }, []);

  if (loading) {
    return (
      <div
        style={{
          display: "flex",
          justifyContent: "center",
          alignItems: "center",
          height: "50vh",
        }}
      >
        <Loader2 className="animate-spin" size={40} color="var(--primary)" />
      </div>
    );
  }

  return (
    <div className="animate-fade-in">
      <div
        style={{
          display: "flex",
          justifyContent: "space-between",
          alignItems: "center",
          marginBottom: "2rem",
        }}
      >
        <div>
          <h1 style={{ fontSize: "2rem", fontWeight: "bold", margin: 0 }}>
            Spaces
          </h1>
          <p style={{ color: "var(--text-secondary)", marginTop: "0.5rem" }}>
            Manage your space listings
          </p>
        </div>
        <button
          className="btn btn-primary"
          style={{ gap: "0.5rem" }}
          onClick={() => setIsModalOpen(true)}
        >
          <Plus size={20} />
          Add Space
        </button>
      </div>

      {spaces.length === 0 ? (
        <div
          className="glass-panel"
          style={{
            padding: "4rem",
            textAlign: "center",
            borderRadius: "var(--radius-lg)",
          }}
        >
          <div
            style={{
              background: "rgba(255,255,255,0.05)",
              width: "64px",
              height: "64px",
              borderRadius: "50%",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              margin: "0 auto 1.5rem",
            }}
          >
            <MapPin size={32} color="var(--text-secondary)" />
          </div>
          <h3 style={{ fontSize: "1.25rem", marginBottom: "0.5rem" }}>
            No spaces found
          </h3>
          <p
            style={{
              color: "var(--text-secondary)",
              maxWidth: "400px",
              margin: "0 auto 1.5rem",
            }}
          >
            Get started by adding your first space listing. It will appear here
            and in the user app.
          </p>
          <button className="btn btn-primary">Create Listing</button>
        </div>
      ) : (
        <div
          style={{
            display: "grid",
            gridTemplateColumns: "repeat(auto-fill, minmax(300px, 1fr))",
            gap: "1.5rem",
          }}
        >
          {spaces.map((space) => {
            const isOnline = isSpaceOnline(space);
            return (
              <div
                key={space.id}
                className="glass-panel"
                style={{
                  borderRadius: "var(--radius-lg)",
                  overflow: "hidden",
                  transition: "transform 0.2s",
                  filter: !isOnline ? "grayscale(100%)" : "none",
                  opacity: !isOnline ? 0.8 : 1,
                }}
              >
                {/* Image Banner */}
                <div
                  style={{
                    height: "200px",
                    backgroundColor: "#333",
                    position: "relative",
                  }}
                >
                  {space.images && space.images.length > 0 ? (
                    <img
                      src={space.images[0]}
                      alt={space.name}
                      style={{
                        width: "100%",
                        height: "100%",
                        objectFit: "cover",
                      }}
                    />
                  ) : (
                    <div
                      style={{
                        width: "100%",
                        height: "100%",
                        display: "flex",
                        alignItems: "center",
                        justifyContent: "center",
                        backgroundColor: "#2a2a30",
                      }}
                    >
                      <ImageIcon size={48} color="#555" />
                    </div>
                  )}
                  <div
                    style={{
                      position: "absolute",
                      top: "10px",
                      right: "10px",
                      background: "rgba(0,0,0,0.7)",
                      padding: "0.25rem 0.75rem",
                      borderRadius: "20px",
                      fontSize: "0.75rem",
                      fontWeight: "bold",
                    }}
                  >
                    {space.category || "General"}
                  </div>
                </div>

                <div style={{ padding: "1.25rem" }}>
                  <div
                    style={{
                      display: "flex",
                      justifyContent: "space-between",
                      alignItems: "start",
                      marginBottom: "0.5rem",
                    }}
                  >
                    <h3
                      style={{
                        margin: 0,
                        fontSize: "1.125rem",
                        fontWeight: "bold",
                      }}
                    >
                      {space.name || "Unnamed Space"}
                    </h3>
                  </div>

                  <div
                    style={{
                      display: "flex",
                      alignItems: "center",
                      gap: "0.5rem",
                      color: "var(--text-secondary)",
                      marginBottom: "1rem",
                      fontSize: "0.875rem",
                    }}
                  >
                    <MapPin size={14} />
                    <span
                      style={{
                        whiteSpace: "nowrap",
                        overflow: "hidden",
                        textOverflow: "ellipsis",
                      }}
                    >
                      {space.locationName || space.address || "No location set"}
                    </span>
                  </div>

                  <div
                    style={{
                      display: "flex",
                      justifyContent: "space-between",
                      alignItems: "center",
                      borderTop: "1px solid rgba(255,255,255,0.05)",
                      paddingTop: "1rem",
                    }}
                  >
                    <div
                      style={{
                        display: "flex",
                        alignItems: "center",
                        gap: "0.25rem",
                        fontWeight: "bold",
                        color: "var(--accent)",
                      }}
                    >
                      <IndianRupee size={16} />
                      <span>{space.pricePerHour || 0}</span>
                      <span
                        style={{
                          fontSize: "0.75rem",
                          color: "var(--text-secondary)",
                          fontWeight: "normal",
                        }}
                      >
                        /hr
                      </span>
                    </div>
                    <span
                      style={{
                        fontSize: "0.75rem",
                        color: isOnline
                          ? "var(--accent)"
                          : "var(--text-secondary)",
                      }}
                    >
                      {isOnline ? "Active" : "Inactive"}
                    </span>
                  </div>

                  <button
                    className="btn btn-secondary w-full mt-4 flex items-center justify-center gap-2"
                    style={{
                      width: "100%",
                      marginTop: "1rem",
                      padding: "0.5rem",
                      borderRadius: "8px",
                      background: "rgba(255,255,255,0.05)",
                      border: "1px solid rgba(255,255,255,0.1)",
                      color: "var(--text-primary)",
                      cursor: "pointer",
                      display: "flex",
                      alignItems: "center",
                      justifyContent: "center",
                      gap: "0.5rem",
                    }}
                    onClick={() => setQrSpace(space)}
                  >
                    <QrCode size={16} />
                    Show QR
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      )}

      {/* Modal */}
      <AddSpaceModal
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        onSpaceAdded={() => {
          console.log("Space added successfully");
        }}
      />

      {/* QR Dialog */}
      <SpaceQRDialog space={qrSpace} onClose={() => setQrSpace(null)} />
    </div>
  );
};

export default Spaces;
