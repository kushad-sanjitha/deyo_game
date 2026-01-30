// src/context/BreadcrumbContext.tsx
import React, { createContext, useContext, useState } from "react";

interface BreadcrumbContextType {
  title: string;
  backText: string;
  backLink: string;
  setBreadcrumb: (data: { title: string; backText: string; backLink: string }) => void;
}

const BreadcrumbContext = createContext<BreadcrumbContextType | undefined>(undefined);

export const BreadcrumbProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [breadcrumb, setBreadcrumbState] = useState({
    title: "",
    backText: "",
    backLink: "",
  });

  const setBreadcrumb = (data: { title: string; backText: string; backLink: string }) => {
    setBreadcrumbState(data);
  };

  return (
    <BreadcrumbContext.Provider value={{ ...breadcrumb, setBreadcrumb }}>
      {children}
    </BreadcrumbContext.Provider>
  );
};

// eslint-disable-next-line react-refresh/only-export-components
export const useBreadcrumb = () => {
  const context = useContext(BreadcrumbContext);
  if (!context) throw new Error("useBreadcrumb must be used inside BreadcrumbProvider");
  return context;
};
