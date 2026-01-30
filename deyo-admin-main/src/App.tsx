import Layout from "./components/layouts/layout";
import { BreadcrumbProvider } from "./context/BreadcrumbContext";

const App: React.FC = () => {
  return (
    <BreadcrumbProvider>
      <Layout />
    </BreadcrumbProvider>
  );
};

export default App;
