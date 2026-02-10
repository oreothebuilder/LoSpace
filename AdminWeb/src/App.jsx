import React from "react";
import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import Login from "./pages/Login";
import ProtectedRoute from "./components/ProtectedRoute";
import Layout from "./layout/Layout";
import Spaces from "./pages/Spaces";
import Home from "./pages/Home";
import Profile from "./pages/Profile";
import Issues from "./pages/Issues";
import Users from "./pages/Users";

import SpaceOnboarding from "./pages/SpaceOnboarding";
import UnderReview from "./pages/UnderReview";
import OnboardingWrapper from "./layout/OnboardingWrapper";

function App() {
  return (
    <Router>
      <Routes>
        <Route path="/login" element={<Login />} />

        {/* Protected + Onboarding Flow Enforced */}
        <Route
          element={
            <ProtectedRoute>
              <OnboardingWrapper />
            </ProtectedRoute>
          }
        >
          {/* Onboarding Routes */}
          <Route path="/onboarding" element={<SpaceOnboarding />} />
          <Route path="/under-review" element={<UnderReview />} />

          {/* Approved App Routes */}
          <Route element={<Layout />}>
            <Route path="/" element={<Home />} />
            <Route path="spaces" element={<Spaces />} />
            <Route
              path="bookings"
              element={
                <div className="animate-fade-in">
                  <h1>Bookings Coming Soon</h1>
                </div>
              }
            />
            <Route path="issues" element={<Issues />} />
            <Route path="profile" element={<Profile />} />
            <Route path="users" element={<Users />} />
            <Route
              path="settings"
              element={
                <div className="animate-fade-in">
                  <h1>Settings Coming Soon</h1>
                </div>
              }
            />
          </Route>
        </Route>
      </Routes>
    </Router>
  );
}

export default App;
