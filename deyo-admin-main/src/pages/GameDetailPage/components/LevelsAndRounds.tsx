import React, { useState } from "react";
import { LevelData } from "./types";
import EditLevelDrawer from "./EditLevelDrawer";
import { TbTargetArrow } from "react-icons/tb";
import { BsUiChecksGrid } from "react-icons/bs";
import { IoMdStopwatch } from "react-icons/io";
// import { LuSquarePlay } from "react-icons/lu";
import { LiaTrophySolid } from "react-icons/lia";
import { FiPlus, FiTrash2 } from "react-icons/fi";
import { useDeleteLevel } from "../api/query";

interface Props {
  levels: LevelData[];
}

const LevelsAndRounds: React.FC<Props> = ({ levels }) => {
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [selectedLevel, setSelectedLevel] = useState<LevelData | null>(null);
  const [deletingId, setDeletingId] = useState<string | null>(null);
  const [confirmOpen, setConfirmOpen] = useState(false);

  const deleteLevel = useDeleteLevel();

  const askRemoveLevel = (levelId: string) => {
    setDeletingId(levelId);
    setConfirmOpen(true);
  };

  const handleCardClick = (level: LevelData) => {
    setSelectedLevel(level);
    setIsModalOpen(true);
  };

  const handleAddClick = () => {
    const newLevel: LevelData = {
      game: levels[0]?.game,
      level: levels.length + 1,
      config: {
        totalRounds: 0,
        gridSize: 0,
        timeLimit: 0,
        // relisteningAllowed: 0,
        score: 0,
        backgroundImage: "",
      },
      currentLevel: null,
      currentScore: 0,
      totalScore: 0,
      currentRound: 0,
      name: "",
    } as unknown as LevelData;

    setSelectedLevel(newLevel);
    setIsModalOpen(true);
  };

  return (
    <div className="text-white">
      <h2 className="md:text-2xl text-xl font-semibold md:mb-8 mb-4">
        Levels & Rounds
      </h2>
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
        {levels.map((level) => (
          <div
            key={level._id}
            onClick={() => handleCardClick(level)}
            className="relative group rounded-xl overflow-hidden shadow-lg bg-[#242A43] cursor-pointer hover:scale-[1.02] transition"
          >
            <button
              onClick={(e) => {
                e.stopPropagation();
                if (deletingId !== level._id) askRemoveLevel(level._id);
              }}
              className={`absolute top-3 right-3 z-10 rounded-md p-2 bg-black/50 text-white transition-opacity opacity-0 group-hover:opacity-100 hover:bg-red-600`}
              title="Delete level"
              disabled={deletingId === level._id}
            >
              {deletingId === level._id ? (
                <svg className="w-5 h-5 animate-spin" viewBox="0 0 24 24">
                  <circle
                    className="opacity-25"
                    cx="12"
                    cy="12"
                    r="10"
                    stroke="currentColor"
                    strokeWidth="4"
                    fill="none"
                  />
                  <path
                    className="opacity-75"
                    fill="currentColor"
                    d="M4 12a8 8 0 018-8v4a4 4 0 00-4 4H4z"
                  ></path>
                </svg>
              ) : (
                <FiTrash2 className="w-5 h-5 cursor-pointer" />
              )}
            </button>

            <div className="relative flex flex-col items-start justify-center pb-0 p-6">
              <h3 className="text-xl font-bold mb-2">Level {level.level}</h3>
              <div
                className="h-40 w-full bg-cover rounded-xl"
                style={{
                  backgroundImage: `url(${level.config.backgroundImage})`,
                }}
              />
            </div>

            <div className="p-6">
              <div className="gap-2 flex flex-col">
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2 text-gray-400">
                    <TbTargetArrow />
                    <span className="text-sm">Total Rounds</span>
                  </div>

                  <div>
                    <span className="text-sm">{level.config.totalRounds}</span>
                  </div>
                </div>
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2 text-gray-400">
                    <BsUiChecksGrid size={16} />
                    <span className="text-sm">Letters Count</span>
                  </div>

                  <div>
                    <span className="text-sm">{level.config.gridSize}</span>
                  </div>
                </div>
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2 text-gray-400">
                    <IoMdStopwatch size={18} />
                    <span className="text-sm">Time Limit</span>
                  </div>

                  <div>
                    <span className="text-sm">{level.config.timeLimit}</span>
                  </div>
                </div>
                {/* <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2 text-gray-400">
                    <LuSquarePlay size={18} />
                    <span className="text-sm">Relistening Allowed</span>
                  </div>

                  <div>
                    <span className="text-sm">
                      {level.config.relisteningAllowed}
                    </span>
                  </div>
                </div> */}
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2 text-gray-400">
                    <LiaTrophySolid size={18} />
                    <span className="text-sm">Score</span>
                  </div>

                  <div>
                    <span className="text-sm">{level.config.score}</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        ))}
        <div
          key="add-new-level"
          onClick={handleAddClick}
          className="rounded-xl overflow-hidden border-2 border-dashed border-white/10 flex flex-col items-center justify-center p-6 cursor-pointer hover:bg-white/2 transition"
        >
          <div className="flex flex-col items-center gap-4">
            <div className="h-40 w-full flex items-center justify-center bg-transparent rounded-xl">
              <div className="flex items-center justify-center w-20 h-20 bg-white/6 rounded-full">
                <FiPlus className="w-8 h-8 text-white" />
              </div>
            </div>

            <div className="text-center">
              <h3 className="text-lg font-semibold">Add New Level</h3>
              <p className="text-sm text-gray-400">
                Click to create a new level
              </p>
            </div>
          </div>
        </div>
      </div>

      {selectedLevel && (
        <EditLevelDrawer
          open={isModalOpen}
          level={selectedLevel}
          onClose={() => setIsModalOpen(false)}
        />
      )}

      {confirmOpen && (
        <div className="fixed inset-0 flex items-center justify-center bg-black/50 z-50">
          <div className="bg-[#242A43] rounded-xl shadow-lg p-6 w-[90%] max-w-md">
            <h3 className="text-lg font-semibold mb-4 text-white">
              Delete Level
            </h3>
            <p className="text-gray-300 mb-6">
              Are you sure you want to delete this level? This action cannot be
              undone.
            </p>
            <div className="flex justify-end gap-3">
              <button
                onClick={() => setConfirmOpen(false)}
                className="px-4 py-2 rounded-lg bg-gray-600 hover:bg-gray-500 text-white cursor-pointer"
              >
                Cancel
              </button>
              <button
                onClick={async () => {
                  if (!deletingId) return;
                  try {
                    setDeletingId(deletingId);
                    await deleteLevel.mutateAsync({ levelId: deletingId });
                  } catch (err) {
                    console.error("Failed to delete level", err);
                  } finally {
                    setDeletingId(null);
                    setConfirmOpen(false);
                  }
                }}
                className="px-4 py-2 rounded-lg bg-red-600 hover:bg-red-500 text-white cursor-pointer"
              >
                Delete
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default LevelsAndRounds;
