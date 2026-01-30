import React, { useEffect, useState } from "react";
import { cn } from "../../../utils/tailwind-merge";
import SidebarItem from "./SidebarItem";
import { FiLogOut } from "react-icons/fi";
import GamesIcon from "../../../assets/games.svg";
import PlayersIcon from "../../../assets/players.svg";
import Logo from "../../../assets/logo-admin.svg";
import { useLogOut } from "../../../services/logout/api";
import { useNavigate, useLocation } from "react-router-dom";
import { Routes } from "../../../utils/routes-constants";
import { useSidebarStore } from "../../../store/sidebar-store";
import { useUserStore } from "../../../store/user-store";

interface SidebarProps {
  className?: string;
}

const menuItems = [
  { id: "games", icon: GamesIcon, text: "Games", path: Routes.GAMES },
  { id: "players", icon: PlayersIcon, text: "Players", path: Routes.PLAYERS },
];

const Sidebar: React.FC<SidebarProps> = ({ className }) => {
  const location = useLocation();
  const navigate = useNavigate();
  const [activeItem, setActiveItem] = useState("");
  const { isOpen, closeSidebar } = useSidebarStore();
  const { removeCredentials } = useUserStore();

  const logoutMutation = useLogOut();

  const handleLogout = () => {
    removeCredentials();
    navigate(Routes.SIGNIN);
    logoutMutation.mutate();
  };

  const handleNavigate = (item: { id: string; path: string }) => {
    // setActiveItem(item.id);
    navigate(item.path);
    closeSidebar();
  };

  useEffect(() => {
    const currentItem = [...menuItems]
      .sort((a, b) => b.path.length - a.path.length) // match longer paths first
      .find((item) => location.pathname.startsWith(item.path));

    if (currentItem) {
      setActiveItem(currentItem.id);
    } else {
      setActiveItem("");
    }
  }, [location.pathname]);

  return (
    <>
      {/* Sidebar */}
      <div
        className={cn(
          "fixed lg:static top-0 left-0 h-full bg-[#242A43] w-64 transform transition-transform duration-300 ease-in-out",
          isOpen ? "translate-x-0 z-[9999]" : "-translate-x-full",
          "lg:translate-x-0 lg:flex lg:flex-col",
          className
        )}
      >
        {/* Content wrapper to control layout */}
        <div className="flex flex-col h-full p-6">
          {/* Header */}
          <div className="flex items-center justify-center gap-6 mb-8">
            <img src={Logo} alt="Deyo Logo" className="h-12" />
          </div>

          {/* Navigation */}
          <div className="flex flex-col space-y-1 gap-4 flex-grow">
            {menuItems.map((item) => (
              <SidebarItem
                key={item.id}
                icon={item.icon}
                text={item.text}
                isActive={activeItem === item.id}
                onClick={() => handleNavigate(item)}
              />
            ))}
          </div>

          {/* Footer section: logout + copyright */}
          <div className="mt-4">
            <SidebarItem
              icon={<FiLogOut className="w-5 h-5" />}
              text={"Log Out"}
              onClick={handleLogout}
            />
            <div className="mt-6 text-xs text-gray-500">
              All rights reserved © 2025
            </div>
          </div>
        </div>
      </div>

      {/* Optional backdrop */}
      {isOpen && (
        <div
          className="fixed inset-0 bg-black/30 z-30 lg:hidden"
          onClick={closeSidebar}
        />
      )}
    </>
  );
};

export default Sidebar;
