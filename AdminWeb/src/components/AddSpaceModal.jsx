import React, { useState } from "react";
import {
  X,
  Loader2,
  MapPin,
  IndianRupee,
  Image as ImageIcon,
} from "lucide-react";
import LocationPicker from "./LocationPicker";
import { doc, setDoc, serverTimestamp, GeoPoint } from "firebase/firestore";
import { ref, uploadBytes, getDownloadURL } from "firebase/storage";
import { db, auth, storage } from "../lib/firebase";

const AddSpaceModal = ({ isOpen, onClose, onSpaceAdded }) => {
  const [loading, setLoading] = useState(false);
  const [imageFile, setImageFile] = useState(null);
  const [imagePreview, setImagePreview] = useState(null);
  const [formData, setFormData] = useState({
    name: "",
    address: "",
    pricePerHour: "",
    latitude: "",
    longitude: "",
    amenities: "",
    category: "Co-working", // Default
  });

  if (!isOpen) return null;

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData((prev) => ({ ...prev, [name]: value }));
  };

  const handleImageChange = (e) => {
    const file = e.target.files[0];
    if (file) {
      setImageFile(file);
      const reader = new FileReader();
      reader.onloadend = () => {
        setImagePreview(reader.result);
      };
      reader.readAsDataURL(file);
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);

    try {
      // Basic validation
      if (!formData.name || !formData.address || !formData.pricePerHour) {
        alert("Please fill in all required fields");
        setLoading(false);
        return;
      }

      // Create a reference with a generated ID first
      const newSpaceRef = doc(collection(db, "spaces"));

      let imageUrls = [];
      if (imageFile) {
        const storageRef = ref(
          storage,
          `spaces/${newSpaceRef.id}/${Date.now()}_${imageFile.name}`,
        );
        await uploadBytes(storageRef, imageFile);
        const downloadURL = await getDownloadURL(storageRef);
        imageUrls.push(downloadURL);
      }

      // Prepare data for Firestore
      const spaceData = {
        name: formData.name,
        address: formData.address,
        pricePerHour: Number(formData.pricePerHour),
        // Use 0,0 if invalid, but ideally should be validated
        location: new GeoPoint(
          parseFloat(formData.latitude) || 0,
          parseFloat(formData.longitude) || 0,
        ),
        // Convert comma-separated string to array
        amenities: formData.amenities
          .split(",")
          .map((item) => item.trim())
          .filter(Boolean),
        category: formData.category,

        // Default/System fields
        ownerId: auth.currentUser?.uid || "unknown",
        ownerNameSnapshot: auth.currentUser?.displayName || "Admin",
        isLive: true,
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),

        // Defaults to match UserApp requirements
        ratingAvg: 0,
        ratingCount: 0,
        photos: imageUrls,
        openingTime: "09:00",
        closingTime: "18:00",
        capacityTotal: 10,
        currency: "INR",
      };

      await setDoc(newSpaceRef, spaceData);

      onSpaceAdded();
      onClose();
      // Reset form
      setFormData({
        name: "",
        address: "",
        pricePerHour: "",
        latitude: "",
        longitude: "",
        amenities: "",
        category: "Co-working",
      });
      setImageFile(null);
      setImagePreview(null);
    } catch (error) {
      console.error("Error adding space:", error);
      alert("Failed to add space. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div
      style={{
        position: "fixed",
        inset: 0,
        backgroundColor: "rgba(0,0,0,0.5)",
        display: "flex",
        alignItems: "center",
        justifyContent: "center",
        zIndex: 50,
        backdropFilter: "blur(4px)",
      }}
    >
      <div
        className="glass-panel"
        style={{
          width: "100%",
          maxWidth: "500px",
          maxHeight: "90vh",
          overflowY: "auto",
          padding: "1.5rem",
          borderRadius: "var(--radius-lg)",
          position: "relative",
        }}
      >
        <button
          onClick={onClose}
          style={{
            position: "absolute",
            top: "1rem",
            right: "1rem",
            background: "transparent",
            border: "none",
            color: "var(--text-secondary)",
            cursor: "pointer",
          }}
        >
          <X size={24} />
        </button>

        <h2
          style={{
            fontSize: "1.5rem",
            fontWeight: "bold",
            marginBottom: "1.5rem",
          }}
        >
          Add New Space
        </h2>

        <form
          onSubmit={handleSubmit}
          style={{ display: "flex", flexDirection: "column", gap: "1rem" }}
        >
          {/* Name */}
          <div className="form-group">
            <label
              style={{
                display: "block",
                marginBottom: "0.5rem",
                color: "var(--text-secondary)",
              }}
            >
              Space Name *
            </label>
            <input
              type="text"
              name="name"
              value={formData.name}
              onChange={handleChange}
              className="input"
              placeholder="e.g. Downtown Studio"
              required
              style={{
                width: "100%",
                padding: "0.75rem",
                borderRadius: "var(--radius-md)",
                background: "rgba(255,255,255,0.05)",
                border: "1px solid rgba(255,255,255,0.1)",
                color: "white",
              }}
            />
          </div>

          {/* Image Upload */}
          <div className="form-group">
            <label
              style={{
                display: "block",
                marginBottom: "0.5rem",
                color: "var(--text-secondary)",
              }}
            >
              Cover Image
            </label>
            <div
              onClick={() =>
                document.getElementById("space-image-input").click()
              }
              style={{
                width: "100%",
                height: "150px",
                borderRadius: "var(--radius-md)",
                border: "2px dashed rgba(255,255,255,0.2)",
                display: "flex",
                flexDirection: "column",
                alignItems: "center",
                justifyContent: "center",
                cursor: "pointer",
                background: imagePreview
                  ? `url(${imagePreview}) center/cover no-repeat`
                  : "rgba(255,255,255,0.05)",
                transition: "all 0.2s",
              }}
            >
              {!imagePreview && (
                <>
                  <ImageIcon size={32} color="var(--text-secondary)" />
                  <span
                    style={{
                      marginTop: "0.5rem",
                      color: "var(--text-secondary)",
                    }}
                  >
                    Click to upload image
                  </span>
                </>
              )}
            </div>
            <input
              id="space-image-input"
              type="file"
              accept="image/*"
              onChange={handleImageChange}
              style={{ display: "none" }}
            />
          </div>

          {/* Category */}
          <div className="form-group">
            <label
              style={{
                display: "block",
                marginBottom: "0.5rem",
                color: "var(--text-secondary)",
              }}
            >
              Category
            </label>
            <select
              name="category"
              value={formData.category}
              onChange={handleChange}
              style={{
                width: "100%",
                padding: "0.75rem",
                borderRadius: "var(--radius-md)",
                background: "rgba(255,255,255,0.05)",
                border: "1px solid rgba(255,255,255,0.1)",
                color: "white",
              }}
            >
              <option value="Co-working" style={{ color: "black" }}>
                Co-working
              </option>
              <option value="Studio" style={{ color: "black" }}>
                Studio
              </option>
              <option value="Meeting Room" style={{ color: "black" }}>
                Meeting Room
              </option>
              <option value="Library" style={{ color: "black" }}>
                Library
              </option>
            </select>
          </div>

          {/* Address */}
          <div className="form-group">
            <label
              style={{
                display: "block",
                marginBottom: "0.5rem",
                color: "var(--text-secondary)",
              }}
            >
              Address *
            </label>
            <input
              type="text"
              name="address"
              value={formData.address}
              onChange={handleChange}
              className="input"
              placeholder="Full address"
              required
              style={{
                width: "100%",
                padding: "0.75rem",
                borderRadius: "var(--radius-md)",
                background: "rgba(255,255,255,0.05)",
                border: "1px solid rgba(255,255,255,0.1)",
                color: "white",
              }}
            />
          </div>

          {/* Price */}
          <div className="form-group">
            <label
              style={{
                display: "block",
                marginBottom: "0.5rem",
                color: "var(--text-secondary)",
              }}
            >
              Price per Hour (INR) *
            </label>
            <div style={{ position: "relative" }}>
              <IndianRupee
                size={16}
                style={{
                  position: "absolute",
                  left: "0.75rem",
                  top: "50%",
                  transform: "translateY(-50%)",
                  color: "var(--text-secondary)",
                }}
              />
              <input
                type="number"
                name="pricePerHour"
                value={formData.pricePerHour}
                onChange={handleChange}
                className="input"
                placeholder="0.00"
                required
                min="0"
                style={{
                  width: "100%",
                  padding: "0.75rem 0.75rem 0.75rem 2.5rem",
                  borderRadius: "var(--radius-md)",
                  background: "rgba(255,255,255,0.05)",
                  border: "1px solid rgba(255,255,255,0.1)",
                  color: "white",
                }}
              />
            </div>
          </div>

          {/* Location Picker */}
          <div
            className="form-group"
            style={{
              height: "400px",
              display: "flex",
              flexDirection: "column",
            }}
          >
            <label
              style={{
                display: "block",
                marginBottom: "0.5rem",
                color: "var(--text-secondary)",
              }}
            >
              Pin Location *
            </label>
            <div
              style={{
                flex: 1,
                borderRadius: "var(--radius-md)",
                overflow: "hidden",
                position: "relative",
              }}
            >
              <LocationPicker
                initialLocation={{
                  lat: parseFloat(formData.latitude) || 26.9124,
                  lng: parseFloat(formData.longitude) || 75.7873,
                }}
                onLocationSelect={(loc) => {
                  setFormData((prev) => ({
                    ...prev,
                    latitude: loc.lat,
                    longitude: loc.lng,
                  }));
                }}
              />
            </div>
            <p
              style={{ fontSize: "0.8rem", color: "gray", marginTop: "0.5rem" }}
            >
              {formData.latitude
                ? `Selected: ${Number(formData.latitude).toFixed(4)}, ${Number(formData.longitude).toFixed(4)}`
                : "No location selected"}
            </p>
          </div>

          {/* Amenities */}
          <div className="form-group">
            <label
              style={{
                display: "block",
                marginBottom: "0.5rem",
                color: "var(--text-secondary)",
              }}
            >
              Amenities (comma separated)
            </label>
            <textarea
              name="amenities"
              value={formData.amenities}
              onChange={handleChange}
              className="input"
              placeholder="Wifi, AC, Parking, Coffee"
              rows="3"
              style={{
                width: "100%",
                padding: "0.75rem",
                borderRadius: "var(--radius-md)",
                background: "rgba(255,255,255,0.05)",
                border: "1px solid rgba(255,255,255,0.1)",
                color: "white",
                resize: "none",
              }}
            />
          </div>

          <button
            type="submit"
            disabled={loading}
            className="btn btn-primary"
            style={{
              marginTop: "1rem",
              width: "100%",
              display: "flex",
              justifyContent: "center",
              alignItems: "center",
            }}
          >
            {loading ? (
              <Loader2 className="animate-spin" size={20} />
            ) : (
              "Create Listing"
            )}
          </button>
        </form>
      </div>
    </div>
  );
};

export default AddSpaceModal;
