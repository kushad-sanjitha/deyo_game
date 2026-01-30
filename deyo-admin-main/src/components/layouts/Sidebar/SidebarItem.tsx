import React from 'react';
import { cn } from '../../../utils/tailwind-merge';

interface SidebarItemProps {
  icon: string | React.ReactNode;
  text: string;
  isActive?: boolean;
  onClick?: () => void;
}

const SidebarItem: React.FC<SidebarItemProps> = ({ 
  icon, 
  text, 
  isActive = false,
  onClick 
}) => {
  return (
    <button
      onClick={onClick}
      className={cn(
        "flex items-center gap-3 w-full px-4 py-3 rounded-xl transition-colors cursor-pointer",
        isActive 
          ? "bg-[#DDF4FF]/13 border border-[#84D8FF] text-white" 
          : "text-gray-400 hover:bg-[#DDF4FF]/13 hover:text-gray-200"
      )}
    >
      <div className="w-6 h-6 flex items-center justify-center">
       {typeof icon === 'string' ? (
         <img src={icon} alt="" />
       ) : (
         icon
       )}
      </div>
      <span className="font-medium">{text}</span>
    </button>
  );
};

export default SidebarItem;