import React, { useState } from "react";
import { Filter, CheckCircle, XCircle, User, HardHat } from "lucide-react";

const Issues = () => {
  const [activeTab, setActiveTab] = useState("active");
  const [expandedId, setExpandedId] = useState(1); // Default first item expanded

  // Lime green accent from the design
  const limeAccent = "#ccff00";

  const tickets = [
    {
      id: 1,
      user: "Alex M.",
      location: "Unit 4B",
      time: "2 days ago",
      description:
        "The WiFi in the conference room keeps dropping out every 10 minutes. Clients are complaining. It seems to happen mostly during video calls.",
      status: "working", // working, fixed, unable
    },
    {
      id: 2,
      user: "Mike R.",
      location: "Desk 05",
      time: "5 hours ago",
      description:
        "AC is blowing hot air instead of cold. It's getting really warm in here.",
      status: "pending",
    },
    {
      id: 3,
      user: "Sarah J.",
      location: "Unit 12",
      time: "3 hours ago",
      description:
        "The coffee machine in the lounge is displaying an error code 503.",
      status: "pending",
    },
    {
      id: 4,
      user: "David K.",
      location: "Unit 1",
      time: "1 hour ago",
      description: "There's a leak in the ceiling near the entrance.",
      status: "pending",
    },
  ];

  return (
    <div
      className="animate-fade-in"
      style={{ paddingBottom: "100px", maxWidth: "600px", margin: "0 auto" }}
    >
      {/* Header */}
      <div
        style={{
          display: "flex",
          justifyContent: "space-between",
          alignItems: "center",
          marginBottom: "1.5rem",
        }}
      >
        <h1 style={{ fontSize: "1.75rem", fontWeight: "bold", margin: 0 }}>
          Support Tickets
        </h1>
        <button
          style={{
            background: "none",
            border: "none",
            color: "white",
            cursor: "pointer",
          }}
        >
          <Filter size={24} style={{ transform: "rotate(90deg)" }} />
        </button>
      </div>

      {/* Tabs */}
      <div
        style={{
          display: "flex",
          backgroundColor: "var(--bg-card)",
          borderRadius: "var(--radius-md)",
          padding: "0.25rem",
          marginBottom: "2rem",
        }}
      >
        <button
          onClick={() => setActiveTab("active")}
          style={{
            flex: 1,
            padding: "0.75rem",
            borderRadius: "var(--radius-sm)",
            border: "none",
            backgroundColor:
              activeTab === "active" ? limeAccent : "transparent",
            color: activeTab === "active" ? "black" : "var(--text-secondary)",
            fontWeight: "bold",
            cursor: "pointer",
            transition: "all 0.2s",
          }}
        >
          Active Issues ({tickets.length})
        </button>
        <button
          onClick={() => setActiveTab("history")}
          style={{
            flex: 1,
            padding: "0.75rem",
            borderRadius: "var(--radius-sm)",
            border: "none",
            backgroundColor:
              activeTab === "history" ? limeAccent : "transparent",
            color: activeTab === "history" ? "black" : "var(--text-secondary)",
            fontWeight: "bold",
            cursor: "pointer",
            transition: "all 0.2s",
          }}
        >
          History
        </button>
      </div>

      {/* Tickets List */}
      <div style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
        {tickets.map((ticket) => (
          <div
            key={ticket.id}
            onClick={() =>
              setExpandedId(expandedId === ticket.id ? null : ticket.id)
            }
            style={{
              backgroundColor: "var(--bg-card)",
              borderRadius: "var(--radius-md)",
              padding: "1.5rem",
              cursor: "pointer",
              border:
                expandedId === ticket.id
                  ? `1px solid ${limeAccent}`
                  : "1px solid transparent",
              transition: "all 0.2s",
            }}
          >
            <div
              style={{
                display: "flex",
                justifyContent: "space-between",
                marginBottom: "0.5rem",
              }}
            >
              <div
                style={{ display: "flex", alignItems: "center", gap: "0.5rem" }}
              >
                <User size={16} color="var(--text-secondary)" />
                <span style={{ fontWeight: "bold" }}>{ticket.user}</span>
              </div>
              <span
                style={{ color: "var(--text-secondary)", fontSize: "0.875rem" }}
              >
                {ticket.time}
              </span>
            </div>

            <div
              style={{
                marginBottom: "1rem",
                color: limeAccent,
                fontSize: "0.875rem",
                fontWeight: "bold",
              }}
            >
              {ticket.location}
            </div>

            {/* Description */}
            <p
              style={{
                color: "#d4d4d8",
                lineHeight: "1.5",
                margin: "0 0 1.5rem",
              }}
            >
              {ticket.description}
            </p>

            {/* Expanded Actions */}
            {expandedId === ticket.id && (
              <div className="animate-fade-in">
                {/* Status Button */}
                <button
                  style={{
                    width: "100%",
                    padding: "0.75rem",
                    marginBottom: "1rem",
                    backgroundColor: "rgba(255, 255, 0, 0.1)",
                    border: "1px solid #665500",
                    borderRadius: "var(--radius-md)",
                    color: "#fbbf24",
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "center",
                    gap: "0.5rem",
                    fontWeight: "bold",
                    cursor: "pointer",
                  }}
                >
                  <HardHat size={18} /> Working on it
                </button>

                {/* Action Buttons Row */}
                <div
                  style={{
                    display: "grid",
                    gridTemplateColumns: "1fr 1fr",
                    gap: "1rem",
                  }}
                >
                  <button
                    style={{
                      padding: "0.75rem",
                      borderRadius: "var(--radius-md)",
                      border: "none",
                      backgroundColor: limeAccent,
                      color: "black",
                      display: "flex",
                      alignItems: "center",
                      justifyContent: "center",
                      gap: "0.5rem",
                      fontWeight: "bold",
                      cursor: "pointer",
                    }}
                  >
                    <CheckCircle size={18} color="black" /> Fixed
                  </button>
                  <button
                    style={{
                      padding: "0.75rem",
                      borderRadius: "var(--radius-md)",
                      border: "none",
                      backgroundColor: "#3f3f46",
                      color: "#a1a1aa",
                      display: "flex",
                      alignItems: "center",
                      justifyContent: "center",
                      gap: "0.5rem",
                      fontWeight: "bold",
                      cursor: "pointer",
                    }}
                  >
                    <XCircle size={18} /> Can't Help
                  </button>
                </div>
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  );
};

export default Issues;
