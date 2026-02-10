import React, { useEffect, useState } from "react";
import {
  ArrowLeft,
  Calendar,
  CreditCard,
  User,
  ShieldCheck,
  MapPin,
  Loader2,
  Edit2,
  Check,
  Camera,
} from "lucide-react";
import { useNavigate } from "react-router-dom";
import { auth, db, storage } from "../lib/firebase";
import { doc, getDoc, updateDoc, GeoPoint } from "firebase/firestore";
import { ref, uploadBytes, getDownloadURL } from "firebase/storage";
import LocationPicker from "../components/LocationPicker";
import geohash from "ngeohash";

const Profile = () => {
  const navigate = useNavigate();
  const [loading, setLoading] = useState(true);
  const [owner, setOwner] = useState(null);
  const [space, setSpace] = useState(null);
  const [viewMode, setViewMode] = useState("landing"); // 'landing' | 'owner' | 'space'

  // Edit State
  const [isEditing, setIsEditing] = useState(false);
  const [editForm, setEditForm] = useState({});
  const [spaceForm, setSpaceForm] = useState({}); // Separate form for space
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    const fetchData = async () => {
      try {
        const user = auth.currentUser;
        if (!user) return;

        // 1. Fetch Owner
        const ownerSnap = await getDoc(doc(db, "owners", user.uid));
        if (ownerSnap.exists()) {
          const ownerData = ownerSnap.data();
          setOwner(ownerData);
          setEditForm(ownerData); // Init owner form

          // 2. Fetch Space (if linked)
          if (ownerData.mainSpaceId) {
            const spaceSnap = await getDoc(
              doc(db, "spaces", ownerData.mainSpaceId),
            );
            if (spaceSnap.exists()) {
              const sData = { id: spaceSnap.id, ...spaceSnap.data() };
              setSpace(sData);
              setSpaceForm({
                name: sData.name,
                pricePerHour: sData.pricePerHour,
                category: sData.category || "Co-working",
                // Handle GeoPoint correctly
                lat: sData.location?.latitude || sData.location?._lat,
                lng: sData.location?.longitude || sData.location?._long,
              });
            }
          }
        }
      } catch (err) {
        console.error("Error loading profile:", err);
      } finally {
        setLoading(false);
      }
    };

    fetchData();
  }, []);

  const handleSaveOwner = async () => {
    setSaving(true);
    try {
      const uid = auth.currentUser.uid;
      let newProfileUrl = owner.profileUrl;

      // 1. Upload new photo if selected
      if (editForm.newPhotoFile) {
        const photoRef = ref(storage, `owners/${uid}/profile_${Date.now()}`);
        await uploadBytes(photoRef, editForm.newPhotoFile);
        newProfileUrl = await getDownloadURL(photoRef);
      }

      // 2. Update Firestore
      const updateData = {
        name: editForm.name,
        dob: editForm.dob,
        aadharNumber: editForm.aadharNumber,
        profileUrl: newProfileUrl,
      };

      await updateDoc(doc(db, "owners", uid), updateData);

      // Update local state
      setOwner({ ...owner, ...updateData });
      setIsEditing(false);
      alert("Profile updated successfully!");
    } catch (err) {
      console.error("Error updating profile:", err);
      alert("Failed to update profile.");
    } finally {
      setSaving(false);
    }
  };

  const handleImageUpload = async (e) => {
    const file = e.target.files[0];
    if (!file) return;

    setSaving(true);
    try {
      const storageRef = ref(
        storage,
        `spaces/${space.id}/${Date.now()}_${file.name}`,
      );
      await uploadBytes(storageRef, file);
      const downloadURL = await getDownloadURL(storageRef);

      // Provide feedback or update state directly
      const updatedPhotos = [downloadURL, ...(space.photos || [])];

      await updateDoc(doc(db, "spaces", space.id), {
        photos: updatedPhotos,
      });

      setSpace((prev) => ({ ...prev, photos: updatedPhotos }));
      alert("Image uploaded successfully!");
    } catch (error) {
      console.error("Upload failed", error);
      alert("Failed to upload image.");
    } finally {
      setSaving(false);
    }
  };

  const handleSaveSpace = async () => {
    if (!space) return;
    setSaving(true);
    try {
      const gh = geohash.encode(spaceForm.lat, spaceForm.lng);
      const gp = new GeoPoint(spaceForm.lat, spaceForm.lng);

      const updateData = {
        name: spaceForm.name,
        pricePerHour: Number(spaceForm.pricePerHour),
        category: spaceForm.category,
        location: gp,
        geohash: gh,
      };

      await updateDoc(doc(db, "spaces", space.id), updateData);

      setSpace((prev) => ({
        ...prev,
        ...updateData,
        location: { latitude: spaceForm.lat, longitude: spaceForm.lng },
      })); // Mock update local
      setIsEditing(false);
      alert("Space updated successfully!");
    } catch (err) {
      console.error("Error saving space:", err);
      alert("Failed to save space.");
    } finally {
      setSaving(false);
    }
  };

  const handleFileChange = (e) => {
    if (e.target.files[0]) {
      setEditForm({
        ...editForm,
        newPhotoFile: e.target.files[0],
        profileUrl: URL.createObjectURL(e.target.files[0]), // Preview
      });
    }
  };

  if (loading) {
    return (
      <div
        style={{
          height: "100vh",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          color: "#BCFF00",
        }}
      >
        <Loader2 className="animate-spin" size={48} />
      </div>
    );
  }

  if (!owner) {
    return (
      <div style={{ padding: "2rem", color: "white", textAlign: "center" }}>
        <h2>Profile not found</h2>
      </div>
    );
  }

  // LANDING VIEW
  if (viewMode === "landing") {
    return (
      <div
        className="animate-fade-in"
        style={{ padding: "2rem", maxWidth: "800px", margin: "0 auto" }}
      >
        <h1
          style={{
            fontSize: "2rem",
            fontWeight: "bold",
            marginBottom: "2rem",
            textAlign: "center",
          }}
        >
          Select Profile
        </h1>

        <div
          style={{
            display: "grid",
            gap: "2rem",
            gridTemplateColumns: "repeat(auto-fit, minmax(300px, 1fr))",
          }}
        >
          {/* Owner Card */}
          <div
            onClick={() => setViewMode("owner")}
            className="glass-panel"
            style={{
              padding: "2rem",
              borderRadius: "16px",
              border: "1px solid #333",
              background: "#1a1a1a",
              cursor: "pointer",
              transition: "transform 0.2s, border-color 0.2s",
              display: "flex",
              flexDirection: "column",
              alignItems: "center",
              textAlign: "center",
            }}
            onMouseEnter={(e) => {
              e.currentTarget.style.transform = "translateY(-5px)";
              e.currentTarget.style.borderColor = "var(--accent)";
            }}
            onMouseLeave={(e) => {
              e.currentTarget.style.transform = "translateY(0)";
              e.currentTarget.style.borderColor = "#333";
            }}
          >
            <div
              style={{
                width: "80px",
                height: "80px",
                borderRadius: "50%",
                background: "var(--accent)",
                color: "black",
                display: "flex",
                alignItems: "center",
                justifyContent: "center",
                marginBottom: "1rem",
                overflow: "hidden",
              }}
            >
              {owner.profileUrl ? (
                <img
                  src={owner.profileUrl}
                  alt="Owner"
                  style={{ width: "100%", height: "100%", objectFit: "cover" }}
                />
              ) : (
                <User size={40} />
              )}
            </div>
            <h2
              style={{
                fontSize: "1.5rem",
                fontWeight: "bold",
                margin: "0 0 0.5rem 0",
              }}
            >
              Owner Profile
            </h2>
            <p style={{ color: "gray", fontSize: "0.9rem" }}>
              Manage personal details, documents, and account settings.
            </p>
          </div>

          {/* Space Card */}
          <div
            onClick={() => setViewMode("space")}
            className="glass-panel"
            style={{
              padding: "2rem",
              borderRadius: "16px",
              border: "1px solid #333", // Default border
              background: "#1a1a1a",
              cursor: "pointer",
              transition: "transform 0.2s, border-color 0.2s",
              display: "flex",
              flexDirection: "column",
              alignItems: "center",
              textAlign: "center",
            }}
            onMouseEnter={(e) => {
              e.currentTarget.style.transform = "translateY(-5px)";
              e.currentTarget.style.borderColor = "var(--accent)";
            }}
            onMouseLeave={(e) => {
              e.currentTarget.style.transform = "translateY(0)";
              e.currentTarget.style.borderColor = "#333";
            }}
          >
            <div
              style={{
                width: "80px",
                height: "80px",
                borderRadius: "50%",
                background: "#333",
                color: "var(--accent)",
                display: "flex",
                alignItems: "center",
                justifyContent: "center",
                marginBottom: "1rem",
                overflow: "hidden",
              }}
            >
              {space?.photos?.[0] ? (
                <img
                  src={space.photos[0]}
                  alt="Space"
                  style={{ width: "100%", height: "100%", objectFit: "cover" }}
                />
              ) : (
                <MapPin size={40} />
              )}
            </div>
            <h2
              style={{
                fontSize: "1.5rem",
                fontWeight: "bold",
                margin: "0 0 0.5rem 0",
              }}
            >
              Space Profile
            </h2>
            <p style={{ color: "gray", fontSize: "0.9rem" }}>
              Manage space listing, location, photos, and amenities.
            </p>
          </div>
        </div>
      </div>
    );
  }

  // HEADER for Sub-pages
  const Header = ({ title }) => (
    <div
      style={{
        display: "flex",
        alignItems: "center",
        gap: "1rem",
        marginBottom: "1.5rem",
      }}
    >
      <button
        onClick={() => {
          setViewMode("landing");
          setIsEditing(false); // Reset edit mode
        }}
        className="btn btn-outline"
        style={{ padding: "0.5rem", border: "none" }}
      >
        <ArrowLeft size={24} />
      </button>
      <h1 style={{ fontSize: "1.25rem", fontWeight: "bold", margin: 0 }}>
        {title}
      </h1>
    </div>
  );

  return (
    <div
      className="animate-fade-in"
      style={{ paddingBottom: "100px", maxWidth: "800px", margin: "0 auto" }}
    >
      {/* OWNER VIEW */}
      {viewMode === "owner" && (
        <>
          <Header title="Owner Profile" />
          <div
            className="glass-panel"
            style={{
              padding: "1.5rem",
              borderRadius: "16px",
              background: "#1a1a1a",
              marginBottom: "2rem",
              border: "1px solid #333",
            }}
          >
            {/* Owner Section Content */}
            <div
              style={{
                display: "flex",
                gap: "1rem",
                alignItems: "center",
                marginBottom: "2rem",
              }}
            >
              <div
                style={{
                  width: "80px",
                  height: "80px",
                  borderRadius: "50%",
                  background: "var(--accent)",
                  color: "black",
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "center",
                  fontWeight: "bold",
                  fontSize: "1.5rem",
                  overflow: "hidden",
                  position: "relative",
                }}
              >
                {isEditing ? (
                  <label
                    style={{ width: "100%", height: "100%", cursor: "pointer" }}
                  >
                    {editForm.profileUrl ? (
                      <img
                        src={editForm.profileUrl}
                        alt="Preview"
                        style={{
                          width: "100%",
                          height: "100%",
                          objectFit: "cover",
                          opacity: 0.5,
                        }}
                      />
                    ) : (
                      <User size={40} />
                    )}
                    <div
                      style={{
                        position: "absolute",
                        inset: 0,
                        display: "flex",
                        alignItems: "center",
                        justifyContent: "center",
                      }}
                    >
                      <Edit2 size={24} color="white" />
                    </div>
                    <input
                      type="file"
                      onChange={handleFileChange}
                      style={{ display: "none" }}
                      accept="image/*"
                    />
                  </label>
                ) : owner.profileUrl ? (
                  <img
                    src={owner.profileUrl}
                    alt="Profile"
                    style={{
                      width: "100%",
                      height: "100%",
                      objectFit: "cover",
                    }}
                  />
                ) : (
                  <User size={40} />
                )}
              </div>

              <div style={{ flex: 1 }}>
                {isEditing ? (
                  <input
                    className="input"
                    value={editForm.name}
                    onChange={(e) =>
                      setEditForm({ ...editForm, name: e.target.value })
                    }
                    style={{
                      marginBottom: "0.5rem",
                      fontSize: "1.2rem",
                      padding: "0.5rem",
                    }}
                  />
                ) : (
                  <h2
                    style={{
                      fontSize: "1.5rem",
                      fontWeight: "bold",
                      margin: 0,
                    }}
                  >
                    {owner.name}
                  </h2>
                )}

                {!isEditing && (
                  <div
                    style={{
                      display: "flex",
                      gap: "0.5rem",
                      marginTop: "0.5rem",
                    }}
                  >
                    <span
                      style={{
                        background: "rgba(16, 185, 129, 0.2)",
                        color: "#10b981",
                        padding: "2px 8px",
                        borderRadius: "4px",
                        fontSize: "0.8rem",
                        border: "1px solid #10b981",
                      }}
                    >
                      {owner.status.toUpperCase()}
                    </span>
                  </div>
                )}
              </div>
            </div>

            <div
              style={{
                display: "grid",
                gridTemplateColumns: "1fr 1fr",
                gap: "2rem",
              }}
            >
              <div>
                <label style={{ color: "gray" }}>Date of Birth</label>
                <div
                  style={{
                    marginTop: "0.5rem",
                    display: "flex",
                    alignItems: "center",
                    gap: "0.5rem",
                  }}
                >
                  <Calendar size={16} color="var(--accent)" />
                  {isEditing ? (
                    <input
                      type="date"
                      className="input"
                      value={editForm.dob}
                      onChange={(e) =>
                        setEditForm({ ...editForm, dob: e.target.value })
                      }
                      style={{ padding: "0.25rem 0.5rem" }}
                    />
                  ) : (
                    owner.dob
                  )}
                </div>
              </div>
              <div>
                <label style={{ color: "gray" }}>Aadhar Number</label>
                <div
                  style={{
                    marginTop: "0.5rem",
                    display: "flex",
                    alignItems: "center",
                    gap: "0.5rem",
                    fontFamily: "monospace",
                  }}
                >
                  <CreditCard size={16} color="var(--accent)" />
                  {isEditing ? (
                    <input
                      className="input"
                      value={editForm.aadharNumber}
                      onChange={(e) =>
                        setEditForm({
                          ...editForm,
                          aadharNumber: e.target.value,
                        })
                      }
                      style={{ padding: "0.25rem 0.5rem" }}
                      maxLength={14}
                    />
                  ) : (
                    owner.aadharNumber || "Not Provided"
                  )}
                </div>
              </div>
            </div>

            <div style={{ marginTop: "2rem" }}>
              <label style={{ color: "gray" }}>Documents</label>
              <div
                style={{
                  marginTop: "1rem",
                  padding: "1rem",
                  background: "#111",
                  borderRadius: "8px",
                  display: "flex",
                  alignItems: "center",
                  gap: "1rem",
                }}
              >
                <ShieldCheck size={24} color="var(--accent)" />
                <div style={{ flex: 1 }}>
                  <div>Aadhar Card</div>
                  <div style={{ fontSize: "0.8rem", color: "gray" }}>
                    Verified
                  </div>
                </div>
                {owner.aadharUrl && (
                  <a
                    href={owner.aadharUrl}
                    target="_blank"
                    rel="noreferrer"
                    className="btn btn-outline"
                    style={{ fontSize: "0.8rem" }}
                  >
                    View
                  </a>
                )}
              </div>
            </div>

            {isEditing ? (
              <div style={{ display: "flex", gap: "1rem", marginTop: "2rem" }}>
                <button
                  className="btn"
                  onClick={() => {
                    setIsEditing(false);
                    setEditForm(owner); // Reset
                  }}
                  style={{ flex: 1, background: "#333" }}
                  disabled={saving}
                >
                  Cancel
                </button>
                <button
                  className="btn btn-primary"
                  onClick={handleSaveOwner}
                  style={{ flex: 1 }}
                  disabled={saving}
                >
                  {saving ? "Saving..." : "Save Changes"}
                </button>
              </div>
            ) : (
              <button
                className="btn btn-primary"
                style={{ width: "100%", marginTop: "2rem" }}
                onClick={() => setIsEditing(true)}
              >
                Edit Profile Details
              </button>
            )}
          </div>
        </>
      )}

      {/* SPACE VIEW */}
      {viewMode === "space" && (
        <>
          {/* Custom Header for Space View to match App Design (Transparent/Overlay) */}
          <div style={{ position: "relative", marginBottom: "80px" }}>
            {" "}
            {/* Added margin for sticky footer */}
            {space ? (
              <>
                {/* 1. HERO IMAGE HEADER */}
                <div
                  style={{
                    height: "350px",
                    position: "relative",
                    margin: "-2rem -2rem 0 -2rem", // Break out of container padding if any, though here we are in main div
                    borderBottomLeftRadius: "30px",
                    borderBottomRightRadius: "30px",
                    overflow: "hidden",
                    boxShadow: "0 10px 30px rgba(0,0,0,0.5)",
                    backgroundColor: "#222",
                  }}
                >
                  {/* Image */}
                  <img
                    src={
                      space.photos?.[0] ||
                      "https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&q=80"
                    }
                    alt="Space Header"
                    style={{
                      width: "100%",
                      height: "100%",
                      objectFit: "cover",
                    }}
                  />

                  {/* Gradient Overlay */}
                  <div
                    style={{
                      position: "absolute",
                      inset: 0,
                      background:
                        "linear-gradient(to bottom, rgba(0,0,0,0.3) 0%, rgba(0,0,0,0.8) 100%)",
                    }}
                  />

                  {/* Upload Button Overlay */}
                  {isEditing && (
                    <div
                      style={{
                        position: "absolute",
                        inset: 0,
                        display: "flex",
                        alignItems: "center",
                        justifyContent: "center",
                        zIndex: 10,
                        background: "rgba(0,0,0,0.3)",
                      }}
                    >
                      <label
                        style={{
                          display: "flex",
                          flexDirection: "column",
                          alignItems: "center",
                          gap: "8px",
                          background: "rgba(0,0,0,0.6)",
                          padding: "16px 24px",
                          borderRadius: "16px",
                          border: "1px dashed rgba(255,255,255,0.5)",
                          cursor: "pointer",
                          backdropFilter: "blur(4px)",
                        }}
                      >
                        <Camera size={32} color="white" />
                        <span style={{ color: "white", fontWeight: "bold" }}>
                          Change Photo
                        </span>
                        <input
                          type="file"
                          accept="image/*"
                          onChange={handleImageUpload}
                          style={{ display: "none" }}
                        />
                      </label>
                    </div>
                  )}

                  {/* Top Actions */}
                  <div
                    style={{
                      position: "absolute",
                      top: "20px",
                      left: "20px",
                      display: "flex",
                      justifyContent: "space-between",
                      width: "calc(100% - 40px)",
                    }}
                  >
                    <button
                      onClick={() => {
                        setViewMode("landing");
                        setIsEditing(false);
                      }}
                      style={{
                        width: "40px",
                        height: "40px",
                        borderRadius: "50%",
                        background: "rgba(0,0,0,0.5)",
                        backdropFilter: "blur(4px)",
                        border: "none",
                        color: "white",
                        display: "flex",
                        alignItems: "center",
                        justifyContent: "center",
                        cursor: "pointer",
                      }}
                    >
                      <ArrowLeft size={20} />
                    </button>
                    <button
                      onClick={() => setIsEditing(!isEditing)}
                      style={{
                        width: "40px",
                        height: "40px",
                        borderRadius: "50%",
                        background: isEditing
                          ? "var(--primary)"
                          : "rgba(0,0,0,0.5)",
                        backdropFilter: "blur(4px)",
                        border: "none",
                        color: isEditing ? "black" : "white",
                        display: "flex",
                        alignItems: "center",
                        justifyContent: "center",
                        cursor: "pointer",
                      }}
                    >
                      <Edit2 size={18} />
                    </button>
                  </div>
                </div>

                {/* 2. MAIN CONTENT BODY */}
                <div style={{ padding: "0" }}>
                  {/* Title & Rating */}
                  <div style={{ marginTop: "1.5rem" }}>
                    {isEditing ? (
                      <input
                        className="input"
                        value={spaceForm.name}
                        onChange={(e) =>
                          setSpaceForm({ ...spaceForm, name: e.target.value })
                        }
                        style={{
                          fontSize: "1.8rem",
                          fontWeight: "bold",
                          width: "100%",
                          padding: "0.5rem",
                          marginBottom: "0.5rem",
                        }}
                      />
                    ) : (
                      <h1
                        style={{
                          fontSize: "2rem",
                          fontWeight: "800",
                          margin: "0 0 0.5rem 0",
                          lineHeight: 1.2,
                        }}
                      >
                        {space.name}
                      </h1>
                    )}

                    <div
                      style={{
                        display: "flex",
                        alignItems: "center",
                        gap: "1rem",
                      }}
                    >
                      <div
                        style={{
                          padding: "4px 10px",
                          background: "rgba(188, 255, 0, 0.1)",
                          borderRadius: "8px",
                          color: "var(--accent)",
                          fontWeight: "bold",
                          fontSize: "0.8rem",
                          textTransform: "uppercase",
                        }}
                      >
                        {space.category || "Coworking"}
                      </div>
                      <div
                        style={{
                          display: "flex",
                          alignItems: "center",
                          gap: "4px",
                          color: "var(--text-secondary)",
                          fontSize: "0.9rem",
                          fontWeight: "600",
                        }}
                      >
                        <span style={{ color: "var(--accent)" }}>★</span>
                        <span>{space.ratingAvg || "4.8"}</span>
                        <span style={{ fontWeight: "normal", color: "#666" }}>
                          ({space.ratingCount || 124} reviews)
                        </span>
                      </div>
                    </div>
                  </div>

                  <hr style={{ borderColor: "#333", margin: "1.5rem 0" }} />

                  {/* Description */}
                  <div style={{ marginBottom: "1.5rem" }}>
                    <h3
                      style={{
                        fontSize: "1.2rem",
                        fontWeight: "bold",
                        marginBottom: "0.5rem",
                      }}
                    >
                      Description
                    </h3>
                    <p
                      style={{
                        color: "var(--text-secondary)",
                        lineHeight: "1.6",
                      }}
                    >
                      This modern workspace offers high-speed internet,
                      ergonomic seating, and a collaborative environment perfect
                      for freelancers and remote teams. Enjoy complimentary
                      coffee and access to meeting rooms.
                    </p>
                  </div>

                  {/* Amenities - Chips Grid */}
                  <div style={{ marginBottom: "1.5rem" }}>
                    <h3
                      style={{
                        fontSize: "1.2rem",
                        fontWeight: "bold",
                        marginBottom: "1rem",
                      }}
                    >
                      Amenities
                    </h3>
                    {isEditing ? (
                      <textarea
                        className="input"
                        value={spaceForm.category} // Using category field temporarily or assume amenities is in mockup
                        placeholder="Wifi, Coffee, Parking..."
                        readOnly // Placeholder, not implementing full array edit for simplicity yet
                        style={{ color: "gray" }}
                      />
                    ) : (
                      <div
                        style={{
                          display: "flex",
                          flexWrap: "wrap",
                          gap: "12px",
                        }}
                      >
                        {["Wifi", "Coffee", "Printer", "Parking", "A/C"].map(
                          (item) => (
                            <div
                              key={item}
                              style={{
                                display: "flex",
                                flexDirection: "column",
                                alignItems: "center",
                                justifyContent: "center",
                                width: "80px",
                                height: "80px",
                                background: "#1E1E1E",
                                borderRadius: "12px",
                                border: "1px solid #333",
                              }}
                            >
                              <div
                                style={{
                                  color: "var(--accent)",
                                  marginBottom: "5px",
                                }}
                              >
                                {item === "Wifi" && (
                                  <svg
                                    width="24"
                                    height="24"
                                    viewBox="0 0 24 24"
                                    fill="none"
                                    stroke="currentColor"
                                    strokeWidth="2"
                                  >
                                    <path d="M5 12.55a11 11 0 0 1 14.08 0"></path>
                                    <path d="M1.42 9a16 16 0 0 1 21.16 0"></path>
                                    <path d="M8.53 16.11a6 6 0 0 1 6.95 0"></path>
                                    <line
                                      x1="12"
                                      y1="20"
                                      x2="12.01"
                                      y2="20"
                                    ></line>
                                  </svg>
                                )}
                                {item === "Coffee" && (
                                  <svg
                                    width="24"
                                    height="24"
                                    viewBox="0 0 24 24"
                                    fill="none"
                                    stroke="currentColor"
                                    strokeWidth="2"
                                  >
                                    <path d="M18 8h1a4 4 0 0 1 0 8h-1"></path>
                                    <path d="M2 8h16v9a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V8z"></path>
                                    <line x1="6" y1="1" x2="6" y2="4"></line>
                                    <line x1="10" y1="1" x2="10" y2="4"></line>
                                    <line x1="14" y1="1" x2="14" y2="4"></line>
                                  </svg>
                                )}
                                {item !== "Wifi" && item !== "Coffee" && (
                                  <Check size={24} />
                                )}
                              </div>
                              <span
                                style={{
                                  fontSize: "0.7rem",
                                  color: "var(--text-secondary)",
                                }}
                              >
                                {item}
                              </span>
                            </div>
                          ),
                        )}
                      </div>
                    )}
                  </div>

                  {/* Location Map Card */}
                  <div style={{ marginBottom: "1.5rem" }}>
                    <h3
                      style={{
                        fontSize: "1.2rem",
                        fontWeight: "bold",
                        marginBottom: "1rem",
                      }}
                    >
                      Location
                    </h3>
                    <div
                      style={{
                        height: "200px",
                        borderRadius: "20px",
                        overflow: "hidden",
                        position: "relative",
                        border: "1px solid #333",
                      }}
                    >
                      <div
                        style={{
                          width: "100%",
                          height: "100%",
                          pointerEvents: isEditing ? "auto" : "none",
                          opacity: isEditing ? 1 : 0.8,
                        }}
                      >
                        <LocationPicker
                          initialLocation={{
                            lat: parseFloat(
                              space.location?._lat || spaceForm.lat || 26.9124,
                            ),
                            lng: parseFloat(
                              space.location?._long || spaceForm.lng || 75.7873,
                            ),
                          }}
                          onLocationSelect={(loc) => {
                            if (isEditing) {
                              setSpaceForm((prev) => ({
                                ...prev,
                                lat: loc.lat,
                                lng: loc.lng,
                              }));
                            }
                          }}
                        />
                      </div>
                      {!isEditing && (
                        <div
                          style={{
                            position: "absolute",
                            bottom: "10px",
                            left: "50%",
                            transform: "translateX(-50%)",
                            background: "rgba(0,0,0,0.8)",
                            padding: "8px 16px",
                            borderRadius: "20px",
                            display: "flex",
                            alignItems: "center",
                            gap: "8px",
                            fontSize: "0.8rem",
                            fontWeight: "600",
                          }}
                        >
                          <MapPin size={14} color="var(--accent)" />
                          {space.address || "D-Block, Malviya Nagar, Jaipur"}
                        </div>
                      )}
                    </div>
                  </div>

                  {/* Hosted By Card */}
                  <div style={{ marginBottom: "1.5rem" }}>
                    <h3
                      style={{
                        fontSize: "1.2rem",
                        fontWeight: "bold",
                        marginBottom: "1rem",
                      }}
                    >
                      Hosted by
                    </h3>
                    <div
                      style={{
                        padding: "1rem",
                        background: "#1E1E1E",
                        borderRadius: "16px",
                        border: "1px solid #333",
                        display: "flex",
                        alignItems: "center",
                        gap: "1rem",
                      }}
                    >
                      <div
                        style={{
                          width: "50px",
                          height: "50px",
                          borderRadius: "50%",
                          background: "#333",
                          overflow: "hidden",
                        }}
                      >
                        {owner?.profileUrl ? (
                          <img
                            src={owner.profileUrl}
                            style={{
                              width: "100%",
                              height: "100%",
                              objectFit: "cover",
                            }}
                            alt="Host"
                          />
                        ) : (
                          <User size={30} style={{ margin: "10px" }} />
                        )}
                      </div>
                      <div style={{ flex: 1 }}>
                        <div style={{ fontWeight: "bold", fontSize: "1rem" }}>
                          {owner?.name || "Host"}
                        </div>
                        <div
                          style={{
                            color: "var(--text-secondary)",
                            fontSize: "0.8rem",
                          }}
                        >
                          Superhost • 5.0 (24)
                        </div>
                      </div>
                      <div style={{ display: "flex", gap: "10px" }}>
                        <button
                          style={{
                            width: "40px",
                            height: "40px",
                            borderRadius: "50%",
                            border: "1px solid #444",
                            background: "transparent",
                            color: "var(--accent)",
                            display: "flex",
                            alignItems: "center",
                            justifyContent: "center",
                          }}
                        >
                          <svg
                            width="20"
                            height="20"
                            viewBox="0 0 24 24"
                            fill="none"
                            stroke="currentColor"
                            strokeWidth="2"
                          >
                            <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"></path>
                          </svg>
                        </button>
                      </div>
                    </div>
                  </div>
                </div>

                {/* 3. STICKY FOOTER */}
                <div
                  style={{
                    position: "fixed",
                    bottom: 0,
                    left: 0,
                    right: 0,
                    background: "#000",
                    borderTop: "1px solid #222",
                    padding: "1rem 2rem",
                    zIndex: 100,
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "space-between",
                    boxShadow: "0 -4px 20px rgba(0,0,0,0.5)",
                  }}
                >
                  <div style={{ display: "flex", flexDirection: "column" }}>
                    <div
                      style={{
                        display: "flex",
                        alignItems: "baseline",
                        gap: "4px",
                      }}
                    >
                      {isEditing ? (
                        <input
                          type="number"
                          className="input"
                          value={spaceForm.pricePerHour}
                          onChange={(e) =>
                            setSpaceForm({
                              ...spaceForm,
                              pricePerHour: e.target.value,
                            })
                          }
                          style={{ width: "80px", padding: "4px" }}
                        />
                      ) : (
                        <span
                          style={{
                            fontSize: "1.5rem",
                            fontWeight: "bold",
                            color: "var(--accent)",
                          }}
                        >
                          ₹{space.pricePerHour}
                        </span>
                      )}
                      <span
                        style={{
                          color: "var(--text-secondary)",
                          fontWeight: "600",
                        }}
                      >
                        /hr
                      </span>
                    </div>
                    <span
                      style={{
                        color: "#1fa",
                        fontSize: "0.8rem",
                        fontWeight: "bold",
                      }}
                    >
                      Available now
                    </span>
                  </div>

                  {isEditing ? (
                    <div style={{ display: "flex", gap: "10px" }}>
                      <button
                        className="btn"
                        onClick={() => setIsEditing(false)}
                        style={{ background: "#333" }}
                      >
                        Cancel
                      </button>
                      <button
                        className="btn btn-primary"
                        onClick={handleSaveSpace}
                        disabled={saving}
                      >
                        {saving ? "Saving..." : "Save"}
                      </button>
                    </div>
                  ) : (
                    <button
                      className="btn btn-primary"
                      style={{
                        padding: "0.8rem 2rem",
                        borderRadius: "12px",
                        fontSize: "1rem",
                        fontWeight: "bold",
                        color: "black",
                      }}
                    >
                      Book Now
                    </button>
                  )}
                </div>
              </>
            ) : (
              <div
                style={{ padding: "4rem", textAlign: "center", color: "gray" }}
              >
                No Space Linked
              </div>
            )}
          </div>
        </>
      )}

      {/* Debug Info */}
      <div
        style={{
          marginTop: "2rem",
          textAlign: "center",
          color: "#333",
          fontSize: "0.7rem",
          fontFamily: "monospace",
        }}
      >
        User ID: {owner.id}
      </div>
    </div>
  );
};

export default Profile;
