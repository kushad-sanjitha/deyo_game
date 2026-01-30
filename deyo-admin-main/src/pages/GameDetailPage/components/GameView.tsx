import { Button } from "antd";
import React, { useEffect, useState } from "react";
import { FaPencilAlt } from "react-icons/fa";
import BannerUpload from "./BannerUpload";
import { useUpdateGame } from "../../GamesDashboard/api/query";

interface GameViewProps {
  selectedGame: {
    name: string;
    description: string;
    status: "active" | "inactive";
    _id: string;
    createdAt: string;
    updatedAt: string;
    levels: {
      _id: string;
      game: string;
      level: number;
      config: {
        totalRounds: number;
        // eslint-disable-next-line @typescript-eslint/no-explicit-any
        [key: string]: any;
        backgroundImage: string;
      };
    }[];
    banner?: string;
    __v?: number;
  };
}

const GameView: React.FC<GameViewProps> = ({ selectedGame }) => {
  const [isEditing, setIsEditing] = useState(false);
  const [editedName, setEditedName] = useState(selectedGame.name);
  const [editedDesc, setEditedDesc] = useState(selectedGame.description);
  const [editedBanner, setEditedBanner] = useState(selectedGame.banner || "");
  const [imageFile, setImageFile] = useState<File | null>(null);

  const updateGameMutation = useUpdateGame();

  useEffect(() => {
    setEditedName(selectedGame.name);
    setEditedDesc(selectedGame.description);
    setEditedBanner(selectedGame.banner || "");
  }, [selectedGame]);

  const handleImageChange = (file: File | null) => {
    if (!file) return;
    setImageFile(file);
    setEditedBanner(URL.createObjectURL(file));
  };

  const handleSubmit = (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();

    const formData = new FormData();
    formData.append("gameId", selectedGame._id);
    formData.append("name", editedName);
    formData.append("description", editedDesc);

    // If new image file is uploaded
    if (imageFile) {
      formData.append("banner", imageFile);
    } else if (editedBanner && typeof editedBanner === "string") {
      // If no new file but existing image string (optional, based on your backend logic)
      formData.append("banner", editedBanner);
    }

    updateGameMutation.mutate(formData);
    setIsEditing(false);
  };

  return (
    <div className="shadow-lg bg-[#242A43] rounded-lg md:p-6 p-4 mb-10 relative flex items-start justify-between">
      <form onSubmit={handleSubmit} className="w-full">
        <div className="flex max-sm:flex-col-reverse gap-8 items-start">
          {isEditing ? (
            <div className="space-y-3">
              <div className="rounded-lg overflow-hidden flex items-start">
                {editedBanner ? (
                  <BannerUpload
                    value={editedBanner}
                    onChange={handleImageChange}
                  />
                ) : (
                  <span className="text-gray-500 text-sm">
                    No Image Selected
                  </span>
                )}
              </div>
            </div>
          ) : (
            editedBanner && (
              <div className="rounded-lg overflow-hidden">
                <img
                  src={editedBanner}
                  alt="Game Banner"
                  className="h-full object-cover"
                />
              </div>
            )
          )}

          <div className="flex-1 font-semibold">
            {isEditing ? (
              <>
                <input
                  type="text"
                  className="md:text-3xl text-2xl bg-transparent border-b border-gray-500 text-white w-full mb-2 focus:outline-none"
                  value={editedName}
                  onChange={(e) => setEditedName(e.target.value)}
                />
                <textarea
                  className="w-full bg-transparent text-gray-300 border border-gray-500 rounded p-2 focus:outline-none"
                  rows={3}
                  value={editedDesc}
                  onChange={(e) => setEditedDesc(e.target.value)}
                />
              </>
            ) : (
              <>
                <h2 className="md:text-3xl text-2xl text-white">
                  {editedName}
                </h2>
                <p className="text-gray-400 mt-1 md:text-lg text-sm">
                  {editedDesc}
                </p>
              </>
            )}
          </div>
        </div>

        {!isEditing && (
          <button
            type="button"
            onClick={() => setIsEditing(true)}
            className="text-blue-400 hover:text-blue-500 flex items-center gap-2 cursor-pointer absolute top-6 right-6"
            title="Edit"
          >
            <FaPencilAlt size={16} />
            <span className="text-lg font-semibold">Edit</span>
          </button>
        )}

        {isEditing && (
          <div className="bottom-4 right-6 flex justify-end gap-3 mt-6">
            <Button
              size="large"
              type="default"
              onClick={() => {
                setEditedName(selectedGame.name);
                setEditedDesc(selectedGame.description);
                setEditedBanner(selectedGame.banner || "");
                setIsEditing(false);
              }}
              className="!bg-[#2c2f4a] !text-white !border !border-[#3c3f5a] w-full max-w-52"
            >
              Cancel
            </Button>
            <Button
              htmlType="submit"
              className="h-15 px-4 rounded-xl font-medium !text-white !transition-all !duration-200 !ease-in-out !shadow-[0_4px_14px_0_rgba(0,118,255,0.39)] text-lg cursor-pointer !border-none !bg-[#4f46e5] hover:!shadow-lg w-full max-w-52"
              size="large"
            >
              Save
            </Button>
          </div>
        )}
      </form>
    </div>
  );
};

export default GameView;
