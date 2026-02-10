import React from "react";
import { NavLink, useNavigate } from "react-router-dom";
import {
  Home,
  Calendar,
  Settings,
  LogOut,
  User,
  AlertCircle,
  MapPin,
  Users,
} from "lucide-react";
import { auth } from "../lib/firebase";

const Sidebar = ({ isOpen, onClose }) => {
  const navigate = useNavigate();

  const handleLogout = async () => {
    await auth.signOut();
    navigate("/login");
  };

  const navItems = [
    { icon: Home, label: "Home", path: "/" },
    { icon: MapPin, label: "Spaces", path: "/spaces" },
    { icon: Calendar, label: "Bookings", path: "/bookings" },
    { icon: AlertCircle, label: "Issues", path: "/issues" },
    { icon: User, label: "Profile", path: "/profile" },
    { icon: Users, label: "Users", path: "/users" },
    { icon: Settings, label: "Settings", path: "/settings" },
  ];

  return (
    <>
      <div
        className={`sidebar-overlay ${isOpen ? "active" : ""}`}
        onClick={onClose}
      />

      <aside className={`sidebar ${isOpen ? "open" : ""}`}>
        <div
          style={{
            padding: "1.5rem",
            borderBottom: "1px solid var(--border-color)",
            marginBottom: "1rem",
          }}
        >
          <h2
            style={{
              fontSize: "1.5rem",
              fontWeight: "800",
              margin: 0,
              background: "linear-gradient(to right, #fff, #a1a1aa)",
              WebkitBackgroundClip: "text",
              WebkitTextFillColor: "transparent",
            }}
          >
            LoSpace
          </h2>
        </div>

        <nav
          style={{
            display: "flex",
            flexDirection: "column",
            gap: "0.5rem",
            padding: "0 1rem",
            flex: 1,
          }}
        >
          {navItems.map((item) => (
            <NavLink
              key={item.path}
              to={item.path}
              onClick={() => onClose && onClose()}
              style={({ isActive }) => ({
                display: "flex",
                alignItems: "center",
                gap: "0.75rem",
                padding: "0.75rem 1rem",
                borderRadius: "var(--radius-md)",
                textDecoration: "none",
                color: isActive ? "white" : "var(--text-secondary)",
                backgroundColor: isActive ? "var(--primary)" : "transparent",
                transition: "all 0.2s ease",
                fontWeight: isActive ? 500 : 400,
              })}
            >
              <item.icon size={20} />
              {item.label}
            </NavLink>
          ))}
        </nav>

        <div style={{ padding: "1rem" }}>
          <button
            onClick={handleLogout}
            className="btn btn-outline"
            style={{
              width: "100%",
              justifyContent: "flex-start",
              gap: "0.75rem",
              borderColor: "transparent",
              color: "var(--danger)",
            }}
          >
            <LogOut size={20} />
            Logout
          </button>
        </div>
      </aside>
    </>
  );
};

export default Sidebar;
