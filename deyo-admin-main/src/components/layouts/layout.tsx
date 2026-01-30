import { Outlet } from "react-router-dom";
import Sidebar from "./Sidebar/Sidebar";
import Header from "./header/Header";

const Layout: React.FC = () => {
  return (
    <div className="flex h-screen bg-[#242A43] overflow-hidden">
      <Sidebar />
      <div className="flex-1 flex flex-col overflow-hidden">
        <Header />
        <main className="flex-1 overflow-auto md:px-6 md:pt-6 pb-0 px-4 pt-4 m-4 bg-[#181a2a] md:rounded-4xl rounded-xl custom-scroll">
          <div className="pb-6">
            <Outlet context={{}} />
          </div>
        </main>
      </div>
    </div>
  );
};

export default Layout;
