// components/GameDetailSkeleton.tsx
const GameDetailSkeleton: React.FC = () => {
  return (
    <div className="space-y-6">
      {/* GameView Skeleton */}
      <div className="h-68 bg-[#242A43] rounded-xl animate-pulse" />

      {/* 4-column cards skeleton */}
      <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-10">
        {Array.from({ length: 4 }).map((_, i) => (
          <div
            key={i}
            className="h-62 bg-[#242A43] rounded-xl animate-pulse"
          />
        ))}
      </div>

      
    </div>
  );
};

export default GameDetailSkeleton;
