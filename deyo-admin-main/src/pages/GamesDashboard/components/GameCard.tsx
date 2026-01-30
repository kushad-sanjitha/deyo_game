import React from 'react';
import { cn } from '../../../utils/tailwind-merge';
import { useNavigate } from 'react-router-dom';

interface GameCardProps {
  title: string;
  description: string;
  imageSrc: string;
  className?: string;
}

const GameCard: React.FC<GameCardProps> = ({ 
  title, 
  description, 
  imageSrc,
  className
}) => {
  const navigate = useNavigate();

  const formatTitleForUrl = (title: string): string => {
    return title.toLowerCase().replace(/\s+/g, '-');
  };


  return (
    <div
    onClick={() => navigate(`/games/${formatTitleForUrl(title)}`)}
     className={cn(
      "flex sm:flex-row flex-col shadow-lg bg-[#242A43] rounded-lg p-4 overflow-hidden transition-transform hover:scale-[1.02] cursor-pointer items-start",
      className
    )}>
      <div className="sm:w-70 w-full h-50 p-2 rounded-lg overflow-hidden">
        <img 
          src={imageSrc} 
          alt={title}
          className="w-full h-full object-cover rounded-lg" 
        />
      </div>
      <div className="flex flex-col justify-center p-4">
        <h3 className="text-2xl font-bold text-white mb-2">{title}</h3>
        <p className="text-base text-gray-400">{description}</p>
      </div>
    </div>
  );
};

export default GameCard;