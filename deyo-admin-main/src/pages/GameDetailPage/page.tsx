import React, { useEffect, useMemo } from "react";
import { useParams } from "react-router-dom";
import { useBreadcrumb } from "../../context/BreadcrumbContext";
import LevelsAndRounds from "./components/LevelsAndRounds";
import { useQuery } from "@tanstack/react-query";
import { GameLevelAPI } from "./api/query-slice";
import { useGetGames } from "../GamesDashboard/api/query";
import GameView from "./components/GameView";
import GameDetailSkeleton from "./components/GameDetailSkeleton";
import LettersSounds from "./components/LettersSounds";

// Helper function to slugify the title
const slugifyTitle = (title: string): string => {
  return title.toLowerCase().replace(/\s+/g, "-");
};

const GameDetailPage: React.FC = () => {
  const { id } = useParams(); // Get slug from URL
  const { setBreadcrumb } = useBreadcrumb();
  const { data, isLoading } = useGetGames();

  // Find selected game based on slug
  const selectedGame = useMemo(() => {
    return data?.data.find((game) => slugifyTitle(game.name) === id);
  }, [data, id]);

  // Fetch game levels if selected game exists
  const {
    data: gameDetails,
    isLoading: isGameDetailsLoading,
  } = useQuery({
    queryKey: ["game-details", selectedGame?._id],
    enabled: !!selectedGame?._id,
    queryFn: () =>
      GameLevelAPI.getLevels({
        gameId: selectedGame!._id,
      }),
       throwOnError: true,
  });

  // Set breadcrumb when selected game changes
  useEffect(() => {
    if (selectedGame) {
      setBreadcrumb({
        title: selectedGame.name,
        backText: "Back to games",
        backLink: "/",
      });
    }
  }, [selectedGame]);

  // Show loading state
  if (isLoading || isGameDetailsLoading) return <GameDetailSkeleton />;


  // Show details if game is found
  return (
    <div className="p-0">
      {selectedGame && <GameView selectedGame={selectedGame} />}
      <LevelsAndRounds levels={gameDetails?.data || []} />
      <LettersSounds />
    </div>
  );
};

export default GameDetailPage;
