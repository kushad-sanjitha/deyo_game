import { useEffect } from "react";
import { useBreadcrumb } from "../../context/BreadcrumbContext";
import PlayersList from "./components/PlayersList";

const PlayersDashboard: React.FC = () => {
  const { setBreadcrumb } = useBreadcrumb();

  useEffect(() => {
    setBreadcrumb({
      title: "Players",
      backText: "",
      backLink: "",
    });
  }, []);

  return (
    <>
      <PlayersList />
    </>
  );
};

export default PlayersDashboard;
