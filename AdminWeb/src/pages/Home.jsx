import React, { useState } from "react";
import {
  Settings,
  User,
  MoreVertical,
  Clock,
  CheckCircle2,
  UserCheck,
  CheckCircle,
} from "lucide-react";

const Home = () => {
  const [isLive, setIsLive] = useState(true);

  // Mock Data
  const stats = {
    checkIns: 12,
    pending: 3,
    capacity: 42,
    totalCapacity: 50,
  };

  const users = [
    {
      id: 1,
      name: "Sarah Jenkins",
      time: "10:42 AM",
      image: null,
      status: "checked-in",
    },
    {
      id: 2,
      name: "Michael Chen",
      time: "09:15 AM",
      image: null,
      status: "checked-in",
    },
    {
      id: 3,
      name: "Amara Okafor",
      time: "Leaving soon",
      image: null,
      status: "leaving",
    },
  ];

  return (
    <div className="animate-fade-in" style={{ paddingBottom: "80px" }}>
      {" "}
      {/* Padding for mobile nav if needed */}
      {/* Header */}
      <div
        style={{
          display: "flex",
          justifyContent: "space-between",
          alignItems: "flex-start",
          marginBottom: "2rem",
        }}
      >
        <div>
          <h4
            style={{
              margin: 0,
              color: "var(--accent)",
              fontSize: "0.75rem",
              fontWeight: "bold",
              textTransform: "uppercase",
              letterSpacing: "0.05em",
            }}
          >
            Owner Dashboard
          </h4>
          <h1
            style={{
              margin: "0.25rem 0 0",
              fontSize: "2rem",
              fontWeight: "bold",
            }}
          >
            Downtown Hub
          </h1>
        </div>
        <button className="btn btn-outline" style={{ padding: "0.5rem" }}>
          <Settings size={20} />
        </button>
      </div>
      <div
        style={{
          display: "grid",
          gap: "1.5rem",
          gridTemplateColumns: "repeat(auto-fit, minmax(300px, 1fr))",
        }}
      >
        {/* Status Card */}
        <div
          className="glass-panel"
          style={{
            padding: "1.5rem",
            borderRadius: "var(--radius-lg)",
            gridColumn: "1 / -1",
          }}
        >
          <div
            style={{
              display: "flex",
              justifyContent: "space-between",
              alignItems: "center",
              marginBottom: "1rem",
            }}
          >
            <div>
              <h3
                style={{ margin: 0, fontSize: "1.25rem", fontWeight: "bold" }}
              >
                Space Status
              </h3>
              <div
                style={{
                  display: "flex",
                  alignItems: "center",
                  gap: "0.5rem",
                  marginTop: "0.5rem",
                }}
              >
                <div
                  style={{
                    width: "10px",
                    height: "10px",
                    borderRadius: "50%",
                    backgroundColor: isLive
                      ? "var(--accent)"
                      : "var(--text-secondary)",
                    boxShadow: isLive ? "0 0 10px var(--accent)" : "none",
                  }}
                ></div>
                <span
                  style={{
                    color: isLive ? "var(--accent)" : "var(--text-secondary)",
                    fontWeight: "bold",
                    fontSize: "0.875rem",
                  }}
                >
                  {isLive ? "YOU ARE CURRENTLY LIVE" : "OFFLINE"}
                </span>
              </div>
            </div>

            {/* Toggle Switch */}
            <div
              onClick={() => setIsLive(!isLive)}
              style={{
                width: "56px",
                height: "32px",
                backgroundColor: isLive
                  ? "rgba(16, 185, 129, 0.2)"
                  : "var(--bg-secondary)",
                border: `2px solid ${isLive ? "var(--accent)" : "var(--border-color)"}`,
                borderRadius: "16px",
                position: "relative",
                cursor: "pointer",
                transition: "all 0.3s ease",
              }}
            >
              <div
                style={{
                  width: "24px",
                  height: "24px",
                  backgroundColor: isLive
                    ? "var(--accent)"
                    : "var(--text-secondary)",
                  borderRadius: "50%",
                  position: "absolute",
                  top: "2px",
                  left: isLive ? "26px" : "2px",
                  transition: "all 0.3s ease",
                }}
              ></div>
            </div>
          </div>
          <p
            style={{
              margin: 0,
              fontSize: "0.875rem",
              color: "var(--text-secondary)",
              lineHeight: "1.5",
            }}
          >
            While live, your space is visible to nearby users. Toggle off to
            stop new check-ins.
          </p>
        </div>

        {/* Capacity Section */}
        <div
          className="glass-panel"
          style={{
            padding: "1.5rem",
            borderRadius: "var(--radius-lg)",
            gridColumn: "1 / -1",
          }}
        >
          <div
            style={{
              display: "flex",
              justifyContent: "space-between",
              alignItems: "baseline",
              marginBottom: "1rem",
            }}
          >
            <h3 style={{ margin: 0, fontSize: "1.25rem", fontWeight: "bold" }}>
              Current Capacity
            </h3>
            <div
              style={{ fontSize: "0.875rem", color: "var(--text-secondary)" }}
            >
              <span
                style={{
                  fontSize: "1.5rem",
                  fontWeight: "bold",
                  color: "var(--text-primary)",
                }}
              >
                {stats.capacity}
              </span>
              {" / "}
              {stats.totalCapacity} Seats
            </div>
          </div>
          <p
            style={{
              margin: "-0.5rem 0 1rem",
              fontSize: "0.875rem",
              color: "var(--text-secondary)",
            }}
          >
            Based on active check-ins
          </p>

          {/* Progress Bar */}
          <div
            style={{
              width: "100%",
              height: "12px",
              backgroundColor: "rgba(255,255,255,0.1)",
              borderRadius: "6px",
              overflow: "hidden",
            }}
          >
            <div
              style={{
                width: `${(stats.capacity / stats.totalCapacity) * 100}%`,
                height: "100%",
                backgroundColor: "var(--accent)",
                borderRadius: "6px",
                transition: "width 0.5s ease",
                boxShadow: "0 0 10px rgba(16, 185, 129, 0.4)",
              }}
            ></div>
          </div>
        </div>

        {/* Check-ins Today */}
        <div
          className="glass-panel"
          style={{ padding: "1.5rem", borderRadius: "var(--radius-lg)" }}
        >
          <div
            style={{
              display: "flex",
              alignItems: "center",
              gap: "0.75rem",
              marginBottom: "0.5rem",
              color: "var(--accent)",
            }}
          >
            <UserCheck size={20} />
            <span
              style={{
                fontWeight: "bold",
                fontSize: "0.875rem",
                letterSpacing: "0.05em",
              }}
            >
              CHECK-INS TODAY
            </span>
          </div>
          <p
            style={{
              margin: 0,
              fontSize: "3rem",
              fontWeight: "bold",
              lineHeight: "1",
            }}
          >
            {stats.checkIns}
          </p>
        </div>

        {/* Pending */}
        <div
          className="glass-panel"
          style={{ padding: "1.5rem", borderRadius: "var(--radius-lg)" }}
        >
          <div
            style={{
              display: "flex",
              alignItems: "center",
              gap: "0.75rem",
              marginBottom: "0.5rem",
              color: "#fbbf24",
            }}
          >
            <Clock size={20} />
            <span
              style={{
                fontWeight: "bold",
                fontSize: "0.875rem",
                letterSpacing: "0.05em",
              }}
            >
              PENDING
            </span>
          </div>
          <p
            style={{
              margin: 0,
              fontSize: "3rem",
              fontWeight: "bold",
              lineHeight: "1",
            }}
          >
            {stats.pending}
          </p>
        </div>

        {/* Who's Here List */}
        <div
          className="glass-panel"
          style={{
            padding: "1.5rem",
            borderRadius: "var(--radius-lg)",
            gridColumn: "1 / -1",
          }}
        >
          <div
            style={{
              display: "flex",
              justifyContent: "space-between",
              alignItems: "center",
              marginBottom: "1.5rem",
            }}
          >
            <h3 style={{ margin: 0, fontSize: "1.25rem", fontWeight: "bold" }}>
              Who's Here{" "}
              <span style={{ color: "var(--accent)" }}>({stats.capacity})</span>
            </h3>
            <button
              className="btn"
              style={{ color: "var(--accent)", padding: 0, background: "none" }}
            >
              View All
            </button>
          </div>

          <div
            style={{ display: "flex", flexDirection: "column", gap: "1rem" }}
          >
            {users.map((user) => (
              <div
                key={user.id}
                style={{
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "space-between",
                  padding: "1rem",
                  backgroundColor: "rgba(255,255,255,0.03)",
                  borderRadius: "var(--radius-md)",
                }}
              >
                <div
                  style={{ display: "flex", alignItems: "center", gap: "1rem" }}
                >
                  {/* Avatar Placeholder */}
                  <div
                    style={{
                      width: "48px",
                      height: "48px",
                      borderRadius: "50%",
                      backgroundColor: "var(--bg-secondary)",
                      border: "1px solid var(--border-color)",
                      display: "flex",
                      alignItems: "center",
                      justifyContent: "center",
                      overflow: "hidden",
                    }}
                  >
                    <User size={24} color="var(--text-secondary)" />
                  </div>

                  <div>
                    <h4
                      style={{
                        margin: "0 0 0.25rem",
                        fontSize: "1rem",
                        fontWeight: "600",
                      }}
                    >
                      {user.name}
                    </h4>
                    <div
                      style={{
                        display: "flex",
                        alignItems: "center",
                        gap: "0.5rem",
                        fontSize: "0.875rem",
                        color: "var(--text-secondary)",
                      }}
                    >
                      <div
                        style={{
                          width: "6px",
                          height: "6px",
                          borderRadius: "50%",
                          backgroundColor:
                            user.status === "checked-in"
                              ? "var(--accent)"
                              : "#fbbf24",
                        }}
                      ></div>
                      {user.status === "checked-in"
                        ? `Checked in ${user.time}`
                        : user.time}
                    </div>
                  </div>
                </div>

                <button
                  style={{
                    background: "none",
                    border: "none",
                    color: "var(--text-secondary)",
                    cursor: "pointer",
                    padding: "0.5rem",
                  }}
                >
                  <MoreVertical size={20} />
                </button>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Home;
