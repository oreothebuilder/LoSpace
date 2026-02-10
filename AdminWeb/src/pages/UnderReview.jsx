import React from "react";
import { Clock, ShieldCheck } from "lucide-react";

const UnderReview = () => {
  return (
    <div
      style={{
        minHeight: "100vh",
        display: "flex",
        flexDirection: "column",
        alignItems: "center",
        justifyContent: "center",
        background: "#0a0a0a",
        color: "white",
        textAlign: "center",
        padding: "2rem",
      }}
    >
      <div
        style={{
          background: "rgba(188, 255, 0, 0.1)",
          padding: "2rem",
          borderRadius: "50%",
          marginBottom: "2rem",
        }}
      >
        <Clock size={64} color="#BCFF00" />
      </div>

      <h1
        style={{ fontSize: "2.5rem", fontWeight: "bold", marginBottom: "1rem" }}
      >
        Profile Under Review
      </h1>

      <p
        style={{
          maxWidth: "500px",
          color: "#888",
          fontSize: "1.1rem",
          lineHeight: "1.6",
        }}
      >
        Thank you for submitting your details. Our team is currently verifying
        your profile and space information.
      </p>

      <div
        style={{
          marginTop: "3rem",
          padding: "1.5rem",
          background: "#1a1a1a",
          borderRadius: "12px",
          display: "flex",
          alignItems: "center",
          gap: "1rem",
          maxWidth: "400px",
        }}
      >
        <ShieldCheck color="#BCFF00" size={24} />
        <div style={{ textAlign: "left" }}>
          <h3 style={{ fontWeight: "bold", marginBottom: "0.25rem" }}>
            What happens next?
          </h3>
          <p style={{ fontSize: "0.9rem", color: "#666" }}>
            We will get back to you shortly via email or phone once verification
            is complete.
          </p>
        </div>
      </div>

      <button
        className="btn"
        style={{
          marginTop: "3rem",
          background: "transparent",
          border: "1px solid #333",
          color: "#666",
        }}
        onClick={() => {
          // Optional logout
          import("../lib/firebase").then(({ auth }) => auth.signOut());
        }}
      >
        Sign Out
      </button>
    </div>
  );
};

export default UnderReview;
