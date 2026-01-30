import { createBrowserRouter } from "react-router-dom";
import ErrorPage from "./error-page";
import { PrivateRoute, PublicRoute } from "./route-guard";
import { Routes } from "../utils/routes-constants";
import Login from "../pages/Login/page";
import GamesDashboard from "../pages/GamesDashboard/page";
import PlayersDashboard from "../pages/PlayerDashboard/page";
import App from "../App";
import GameDetailPage from "../pages/GameDetailPage/page";
import ForgotPassword from "../pages/ForgotPassword/page";
import ResetPassword from "../pages/ResetPassword/page";
import Profile from "../pages/Profile/page";
import EditProfile from "../pages/EditProfile/page";

export const router = createBrowserRouter([
  {
    path: "/",
    element: (
      <PrivateRoute>
        <App />
      </PrivateRoute>
    ),
    errorElement: <ErrorPage />,
    children: [
      {
        index: true,
        element: <GamesDashboard />,
        errorElement: <ErrorPage />,
      },
      {
        path: Routes.PROFILE,
        element: (
          <PrivateRoute>
            <Profile />
          </PrivateRoute>
        ),
         errorElement: <ErrorPage />,
      },
      {
        path: Routes.PROFILE_EDIT,
        element: (
          <PrivateRoute>
            <EditProfile />
          </PrivateRoute>
        ),
         errorElement: <ErrorPage />,
      },
      {
        path: Routes.PLAYERS,
        element: (
          <PrivateRoute>
           <PlayersDashboard />
          </PrivateRoute>
        ),
         errorElement: <ErrorPage />,
      },
      {
        path: Routes.GAME_DETAIL,
        element: (
          <PrivateRoute>
           <GameDetailPage />
          </PrivateRoute>
        ),
         errorElement: <ErrorPage />,
      },
      {
        path: "*",
        element: <ErrorPage />,
      },
    ],
  },
  {
    path: Routes.SIGNIN,
    element: (
      <PublicRoute>
        <Login />
      </PublicRoute>
    ),
  },
  {
    path: Routes.FORGOTPASSWORD,
    element: (
      <PublicRoute>
        <ForgotPassword />
      </PublicRoute>
    ),
  },
  {
    path: Routes.RESETPASSWORD,
    element: (
      <PublicRoute>
        <ResetPassword />
      </PublicRoute>
    ),
  },
]);
