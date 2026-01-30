import React from "react";
import { Dropdown, Menu, Skeleton } from "antd";
import { FiMenu } from "react-icons/fi";
import { useGetUser } from "../../../pages/Profile/api/query";
import { MdKeyboardArrowDown, MdKeyboardArrowLeft } from "react-icons/md";
import { Link } from "react-router-dom";
import { useBreadcrumb } from "../../../context/BreadcrumbContext";
import { useSidebarStore } from "../../../store/sidebar-store";
import { Routes } from "../../../utils/routes-constants";
import { FaUserCircle } from "react-icons/fa";

const Header: React.FC = () => {
  const { data, isError, isLoading } = useGetUser();
  const { title, backLink, backText } = useBreadcrumb();
  const { toggleSidebar } = useSidebarStore();

  const menu = (
    <Menu>
      <Menu.Item key="1">
        <Link to={Routes.PROFILE}>Profile</Link>
      </Menu.Item>
    </Menu>
  );

  return (
    <div className="flex items-center justify-between h-20 px-6 bg-[#242A43]">
      {/* Left section */}
      <div className="flex items-center gap-4">
        <button
          onClick={() => toggleSidebar()}
          className="p-2 rounded-md cursor-pointer hover:bg-gray-700"
        >
          <FiMenu size={24} className="text-white" />
        </button>
        <div className="flex flex-col">
          {backText && backLink && (
            <Link
              to={backLink}
              className="flex items-center gap-1 text-gray-400 hover:text-white text-sm mt-5 -ml-2"
            >
              <MdKeyboardArrowLeft size={20} />
              {backText}
            </Link>
          )}
          <h1 className="md:text-2xl text-xl font-bold text-white">{title}</h1>
        </div>
      </div>

      {/* Right section */}
      <div className="flex items-center gap-4">
        {isLoading ? (
          <Skeleton.Avatar active size="large" shape="circle" />
        ) : (
          <Dropdown overlay={isError ? <Menu /> : menu} placement="bottomRight" arrow>
            <div className="flex items-center gap-2 cursor-pointer text-white">
              {data?.user.profilePicture ? (
                <img
                  src={data?.user.profilePicture}
                  alt="Admin Avatar"
                  className="w-10 h-10 rounded-full object-cover"
                />
              ) : (
                <FaUserCircle className="w-10 h-10 text-gray-400" />
              )}
              <span className="text-white font-medium">
                {data?.user.name || "User"}
              </span>
              <MdKeyboardArrowDown size={24} className="text-white" />
            </div>
          </Dropdown>
        )}
      </div>
    </div>
  );
};

export default Header;
