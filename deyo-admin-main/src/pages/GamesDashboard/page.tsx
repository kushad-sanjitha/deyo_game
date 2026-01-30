import GameList from "./components/GameList";
import { useGetGames } from "./api/query";
import { useEffect } from "react";
import { useBreadcrumb } from "../../context/BreadcrumbContext";
import { Skeleton } from "antd";

const GameDashboard: React.FC = () => {
  const { data, isLoading } = useGetGames();

  const { setBreadcrumb } = useBreadcrumb();

  useEffect(() => {
    setBreadcrumb({
      title: "Games",
      backText: "",
      backLink: "",
    });
  }, []);

  if (isLoading) {
    return (
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        {[1, 2].map((key) => (
          <div
            key={key}
            className="p-6 rounded-xl bg-[#242A43] shadow-md text-white"
          >
            <div className="mt-4">
              <Skeleton
                active
                paragraph={{ rows: 2 }}
                title={{ width: "50%" }}
              />
            </div>
          </div>
        ))}
      </div>
    );
  }

  return (
    <GameList
      games={(data?.data || []).map((game) => ({
        ...game,
        banner: game.banner || "",
      }))}
    />
  );
};

export default GameDashboard;
