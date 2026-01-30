import React, { useEffect } from "react";
import { FaUserCircle } from "react-icons/fa";
import { getDiff } from "../PlayerDashboard/helpers";
import { useGetUser } from "./api/query";
import { Button } from "antd";
import { useBreadcrumb } from "../../context/BreadcrumbContext";
import { useNavigate } from "react-router-dom";

const Profile: React.FC = () => {
  const { data, isLoading } = useGetUser();
  const navigate = useNavigate();

  const { setBreadcrumb } = useBreadcrumb();

  useEffect(() => {
    setBreadcrumb({
      title: "Profile",
      backText: "",
      backLink: "",
    });
  }, []);

  if (isLoading) return <div>Loading...</div>;
  return (
    <div className="w-full mx-auto">
      <div className="bg-[#242A43] rounded-xl shadow-md p-6 flex flex-col sm:flex-row items-start gap-6">
        {/* Avatar */}
        <div>
          {data?.user.profilePicture ? (
            <img
              src={data?.user.profilePicture}
              alt="Admin Avatar"
              className="w-34 h-34 rounded-full object-cover"
            />
          ) : (
            <FaUserCircle className="w-34 h-34 text-gray-400" />
          )}
        </div>

        {/* Info */}
        <div className="text-white flex-1">
          <div className="flex items-center gap-4">
            <h2 className="text-3xl font-semibold mb-2">{data?.user.name}</h2>

            <div className="flex items-center py-3 h-[1.3rem] px-2 space-x-2.5 rounded bg-blue-600/40 text-error text-success text-xs font-medium leading-none w-fit">
              <div className="h-2 w-2 rounded-full bg-current"></div>
              <p className="lowercase first-letter:capitalize">
                Admin
              </p>
            </div>
          </div>
          <p className="text-lg text-gray-300 mb-1">{data?.user.email}</p>

          <p className="text-lg mt-6 text-gray-300">
            <span className="font-medium"> Last activity at </span>{" "}
            {data?.user.lastUpdated ? getDiff(data.user.lastUpdated) : "N/A"}
          </p>
        </div>

        {/* Actions (optional) */}
        <div className="flex flex-col gap-2 items-start">
          <Button
            htmlType="submit"
            onClick={() => navigate(`/profile/${data?.user.name.trim()}`)}
            className="h-15 px-4 rounded-xl font-medium !text-white !transition-all !duration-200 !ease-in-out !shadow-[0_4px_14px_0_rgba(0,118,255,0.39)] text-lg cursor-pointer !border-none !bg-[#4f46e5] hover:!shadow-lg w-full max-w-52"
            size="large"
          >
            Edit Profile
          </Button>
        </div>
      </div>
    </div>
  );
};

export default Profile;
