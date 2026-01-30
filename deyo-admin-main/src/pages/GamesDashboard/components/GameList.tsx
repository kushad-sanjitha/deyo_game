import React from 'react';
import GameCard from './GameCard';

interface Game {
  _id: string;
  name: string;
  description: string;
  banner: string;
}

interface GameListProps {
  games: Game[];
}

const GameList: React.FC<GameListProps> = ({ games }) => {
  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      {games.map((game) => (
        <GameCard
          key={game._id}
          title={game.name}
          description={game.description}
          imageSrc={game.banner}
        />
      ))}
    </div>
  );
};

export default GameList;