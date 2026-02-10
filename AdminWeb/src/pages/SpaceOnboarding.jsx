import React, { useState, useEffect } from "react";
import {
  collection,
  setDoc,
  doc,
  getDoc,
  serverTimestamp,
  GeoPoint,
  addDoc,
} from "firebase/firestore";
import { ref, uploadBytes, getDownloadURL } from "firebase/storage";
import { auth, db, storage } from "../lib/firebase";
import { Loader2, Upload, ChevronRight, Check } from "lucide-react";
import { useNavigate } from "react-router-dom";
import geohash from "ngeohash";
import LocationPicker from "../components/LocationPicker";

const defaultCenter = {
  lat: 26.9124, // Jaipur/Example
  lng: 75.7873,
};

const SpaceOnboarding = () => {
  const navigate = useNavigate();
  const [step, setStep] = useState(1);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  // Form States
  const [ownerData, setOwnerData] = useState({
    name: "",
    dob: "",
    aadharNumber: "",
    aadharFile: null,
    profilePhoto: null,
    profilePhotoUrl: "",
    aadharFileUrl: "",
  });

  const [spaceData, setSpaceData] = useState({
    name: "",
    pricePerHour: "",
    category: "Desk",
    address: "",
    description: "",
    photos: [], // File objects
  });

  const [location, setLocation] = useState(defaultCenter);

  // Handlers
  const handleOwnerChange = (e) => {
    const { name, value, files } = e.target;
    if (files) {
      setOwnerData((prev) => ({ ...prev, [name]: files[0] }));
    } else {
      setOwnerData((prev) => ({ ...prev, [name]: value }));
    }
  };

  const handleSpaceChange = (e) => {
    const { name, value, files } = e.target;
    if (files) {
      setSpaceData((prev) => ({ ...prev, [name]: Array.from(files) }));
    } else {
      setSpaceData((prev) => ({ ...prev, [name]: value }));
    }
  };

  const [statusMessage, setStatusMessage] = useState("Initializing...");

  // Timeout helper
  const withTimeout = (promise, ms = 45000, opName) =>
    Promise.race([
      promise,
      new Promise((_, reject) =>
        setTimeout(() => reject(new Error(`${opName} timed out`)), ms),
      ),
    ]);

  // Connectivity Check
  useEffect(() => {
    const checkConnection = async () => {
      try {
        await getDoc(doc(db, "_diagnostics", "ping"));
        console.log("Connection OK");
      } catch (err) {
        console.error("Connectivity Issue:", err);
      }
    };
    checkConnection();
  }, []);

  // Submission Logic
  const handleSubmit = async () => {
    if (!auth.currentUser) return;

    // 1. Strict Validation
    if (
      !ownerData.name ||
      !ownerData.dob ||
      !ownerData.aadharNumber ||
      (!ownerData.profilePhoto && !ownerData.profilePhotoUrl)
    ) {
      setError("Missing Owner Details (Name, DOB, Aadhar No, or Photo)");
      return;
    }
    if (
      !spaceData.name ||
      !spaceData.pricePerHour ||
      spaceData.photos.length === 0
    ) {
      setError("Missing Space Details (Name, Price, or Photos)");
      return;
    }

    setLoading(true);
    setStatusMessage("Validating data...");
    setError("");

    try {
      const uid = auth.currentUser.uid;

      // 2. Uploads
      // A. Profile Photo
      let profileUrl = ownerData.profilePhotoUrl || "";
      if (ownerData.profilePhoto) {
        setStatusMessage("Uploading Profile Photo...");
        const profileRef = ref(storage, `owners/${uid}/profile_${Date.now()}`);
        await withTimeout(
          uploadBytes(profileRef, ownerData.profilePhoto),
          60000,
          "Profile Upload",
        );
        profileUrl = await getDownloadURL(profileRef);
      }

      // B. Aadhar
      let aadharUrl = ownerData.aadharFileUrl || "";
      if (ownerData.aadharFile) {
        setStatusMessage("Uploading Aadhar Card...");
        const aadharRef = ref(storage, `owners/${uid}/aadhar_${Date.now()}`);
        await withTimeout(
          uploadBytes(aadharRef, ownerData.aadharFile),
          60000,
          "Aadhar Upload",
        );
        aadharUrl = await getDownloadURL(aadharRef);
      }

      // C. Space Photos
      const photoUrls = [];
      if (spaceData.photos.length > 0) {
        for (let i = 0; i < spaceData.photos.length; i++) {
          setStatusMessage(
            `Uploading photo ${i + 1}/${spaceData.photos.length}...`,
          );
          const file = spaceData.photos[i];
          const photoRef = ref(
            storage,
            `spaces/${uid}/${Date.now()}_${file.name}`,
          );
          await withTimeout(
            uploadBytes(photoRef, file),
            60000,
            `Photo ${i + 1} Upload`,
          );
          const url = await getDownloadURL(photoRef);
          photoUrls.push(url);
        }
      }

      // 3. Prepare Payload
      setStatusMessage("Preparing data...");
      const geohashString = geohash.encode(location.lat, location.lng);
      const locationData = new GeoPoint(location.lat, location.lng);

      const spacePayload = {
        ownerId: uid,
        ownerNameSnapshot: ownerData.name, // Denormalized Owner Name
        name: spaceData.name,
        pricePerHour: Number(spaceData.pricePerHour),
        category: spaceData.category,
        address: spaceData.address,
        location: locationData,
        geohash: geohashString,
        photos: photoUrls,
        isActive: true, // Auto-active for demo
        currency: "INR",
        amenities: [],
        ratingAvg: 0,
        ratingCount: 0,
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      };

      // 4. Firestore Writes
      setStatusMessage("Saving to Database...");
      const newSpaceRef = doc(collection(db, "spaces"));

      await withTimeout(
        setDoc(newSpaceRef, spacePayload),
        60000,
        "Save Space Data",
      );

      setStatusMessage("Finalizing Profile...");
      const ownerPayload = {
        id: uid,
        name: ownerData.name,
        profileUrl: profileUrl,
        dob: ownerData.dob,
        aadharNumber: ownerData.aadharNumber,
        aadharUrl: aadharUrl,
        mainSpaceId: newSpaceRef.id,
        mainSpaceName: spaceData.name, // Denormalized Space Info
        mainSpaceLocation: locationData, // Denormalized Space Info
        status: "approved", // Auto-approve for demo
        createdAt: serverTimestamp(),
      };

      await withTimeout(
        setDoc(doc(db, "owners", uid), ownerPayload),
        60000,
        "Save Owner Profile",
      );

      setStatusMessage("Success! Redirecting...");
      window.location.reload();
    } catch (err) {
      console.error("Submission Failed:", err);
      setError(`Submission Failed: ${err.message || err.toString()}`);
      setLoading(false);
    }
  };

  if (loading) {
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
        }}
      >
        <Loader2 className="animate-spin mb-4" size={48} color="#BCFF00" />
        <p style={{ fontFamily: "monospace", fontSize: "1.2rem" }}>
          {statusMessage}
        </p>
      </div>
    );
  }

  return (
    <div
      style={{
        minHeight: "100vh",
        padding: "2rem",
        background: "#111",
        color: "white",
      }}
    >
      <div style={{ maxWidth: "600px", margin: "0 auto" }}>
        {/* Progress Bar */}
        <div style={{ display: "flex", gap: "0.5rem", marginBottom: "2rem" }}>
          {[1, 2, 3].map((s) => (
            <div
              key={s}
              style={{
                flex: 1,
                height: "4px",
                background: s <= step ? "#BCFF00" : "#333",
                borderRadius: "2px",
              }}
            />
          ))}
        </div>

        <h1
          style={{
            fontSize: "2rem",
            fontWeight: "bold",
            marginBottom: "0.5rem",
          }}
        >
          {step === 1
            ? "Partner Details"
            : step === 2
              ? "Space Details"
              : "Location"}
        </h1>
        <p style={{ color: "gray", marginBottom: "2rem" }}>
          {step === 1
            ? "Tell us about yourself"
            : step === 2
              ? "List your first space"
              : "Pinpoint your space on the map"}
        </p>

        {error && (
          <div
            style={{
              padding: "1rem",
              background: "rgba(255,0,0,0.1)",
              border: "1px solid red",
              color: "red",
              borderRadius: "8px",
              marginBottom: "1rem",
            }}
          >
            {error}
          </div>
        )}

        <div
          className="glass-panel"
          style={{
            padding: "2rem",
            borderRadius: "16px",
            background: "#1a1a1a",
          }}
        >
          {/* STEP 1: OWNER */}
          {step === 1 && (
            <div
              style={{
                display: "flex",
                flexDirection: "column",
                gap: "1.5rem",
              }}
            >
              <div style={{ textAlign: "center", marginBottom: "1rem" }}>
                <label
                  style={{
                    display: "inline-block",
                    width: "100px",
                    height: "100px",
                    borderRadius: "50%",
                    background: "#333",
                    cursor: "pointer",
                    overflow: "hidden",
                    border: "2px dashed #555",
                    position: "relative",
                  }}
                >
                  {ownerData.profilePhoto ? (
                    <img
                      src={URL.createObjectURL(ownerData.profilePhoto)}
                      alt="Profile Preview"
                      style={{
                        width: "100%",
                        height: "100%",
                        objectFit: "cover",
                      }}
                    />
                  ) : (
                    <div
                      style={{
                        display: "flex",
                        flexDirection: "column",
                        alignItems: "center",
                        justifyContent: "center",
                        height: "100%",
                        color: "gray",
                        fontSize: "0.8rem",
                      }}
                    >
                      <Upload size={24} />
                      <span>Photo *</span>
                    </div>
                  )}
                  <input
                    type="file"
                    name="profilePhoto"
                    onChange={handleOwnerChange}
                    accept="image/*"
                    style={{ display: "none" }}
                  />
                </label>
              </div>

              <div className="form-group">
                <label>Full Name *</label>
                <input
                  className="input"
                  name="name"
                  value={ownerData.name}
                  onChange={handleOwnerChange}
                  placeholder="As per Id Card"
                />
              </div>

              <div className="form-group">
                <label>Date of Birth *</label>
                <input
                  className="input"
                  type="date"
                  name="dob"
                  value={ownerData.dob}
                  onChange={handleOwnerChange}
                />
              </div>

              <div className="form-group">
                <label>Aadhar Number *</label>
                <input
                  className="input"
                  name="aadharNumber"
                  value={ownerData.aadharNumber}
                  onChange={handleOwnerChange}
                  placeholder="XXXX XXXX XXXX"
                  maxLength={14}
                />
              </div>

              <div className="form-group">
                <label>Aadhar Card Photo *</label>
                <div
                  style={{
                    border: "1px dashed #444",
                    padding: "1rem",
                    borderRadius: "8px",
                  }}
                >
                  <input
                    type="file"
                    name="aadharFile"
                    onChange={handleOwnerChange}
                    accept="image/*"
                    style={{ color: "gray", width: "100%" }}
                  />
                </div>
              </div>

              <button
                className="btn btn-primary"
                onClick={() => {
                  if (
                    ownerData.name &&
                    ownerData.dob &&
                    ownerData.aadharNumber &&
                    (ownerData.profilePhoto || ownerData.profilePhotoUrl)
                  )
                    setStep(2);
                  else alert("Please fill all required (*) fields");
                }}
              >
                Next <ChevronRight size={16} />
              </button>
            </div>
          )}

          {/* STEP 2: SPACE */}
          {step === 2 && (
            <div
              style={{
                display: "flex",
                flexDirection: "column",
                gap: "1.5rem",
              }}
            >
              <div className="form-group">
                <label>Space Name</label>
                <input
                  className="input"
                  name="name"
                  value={spaceData.name}
                  onChange={handleSpaceChange}
                  placeholder="e.g. WorkBox Studio"
                />
              </div>
              <div className="form-group">
                <label>Price per Hour (INR)</label>
                <input
                  className="input"
                  type="number"
                  name="pricePerHour"
                  value={spaceData.pricePerHour}
                  onChange={handleSpaceChange}
                  placeholder="0.00"
                />
              </div>
              <div className="form-group">
                <label>Category</label>
                <select
                  className="input"
                  name="category"
                  value={spaceData.category}
                  onChange={handleSpaceChange}
                >
                  <option value="Desk">Desk</option>
                  <option value="Library">Library</option>
                  <option value="Meeting Room">Meeting Room</option>
                  <option value="Event Space">Event Space</option>
                </select>
              </div>
              <div className="form-group">
                <label>Full Address</label>
                <input
                  className="input"
                  name="address"
                  value={spaceData.address}
                  onChange={handleSpaceChange}
                  placeholder="Building, Street, Area"
                />
              </div>
              <div className="form-group">
                <label>Space Photos</label>
                <input
                  type="file"
                  name="photos"
                  onChange={handleSpaceChange}
                  multiple
                  accept="image/*"
                  style={{ color: "gray" }}
                />
              </div>
              <div style={{ display: "flex", gap: "1rem" }}>
                <button
                  className="btn"
                  onClick={() => setStep(1)}
                  style={{ flex: 1, background: "#333" }}
                >
                  Back
                </button>
                <button
                  className="btn btn-primary"
                  style={{ flex: 1 }}
                  onClick={() => {
                    if (spaceData.name && spaceData.pricePerHour) setStep(3);
                    else alert("Please fill all fields");
                  }}
                >
                  Next <ChevronRight size={16} />
                </button>
              </div>
            </div>
          )}

          {/* STEP 3: LOCATION (NEW) */}
          {step === 3 && (
            <div
              style={{
                display: "flex",
                flexDirection: "column",
                gap: "1rem",
                height: "100%",
              }}
            >
              <h3 style={{ fontSize: "1.1rem", fontWeight: "bold" }}>
                Pin your Space Location
              </h3>
              <p style={{ color: "gray", fontSize: "0.8rem" }}>
                Search for an address or drag the pin to set the precise
                location.
              </p>

              {/* Map Container */}
              <div
                style={{
                  flex: 1,
                  minHeight: "400px",
                  borderRadius: "12px",
                  overflow: "hidden",
                  position: "relative",
                }}
              >
                <LocationPicker
                  initialLocation={location}
                  onLocationSelect={(loc) => {
                    setLocation(loc);
                  }}
                />
              </div>

              <div style={{ display: "flex", gap: "1rem", marginTop: "1rem" }}>
                <button
                  className="btn"
                  onClick={() => setStep(2)}
                  style={{ flex: 1, background: "#333" }}
                >
                  Back
                </button>
                <button
                  className="btn btn-primary"
                  onClick={handleSubmit}
                  disabled={loading}
                  style={{ flex: 1 }}
                >
                  {loading ? (
                    <>
                      <Loader2 className="animate-spin" size={20} />
                      {statusMessage}
                    </>
                  ) : (
                    <>
                      Submit Application <Check size={16} />
                    </>
                  )}
                </button>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default SpaceOnboarding;
