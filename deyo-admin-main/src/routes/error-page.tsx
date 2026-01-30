import { useRouteError, isRouteErrorResponse } from "react-router-dom";

const ErrorPage: React.FC = () => {
  const error = useRouteError();

  let errorMessage = "System unable to connect to the server. Please try again later.";
  if (isRouteErrorResponse(error)) {
    errorMessage = error.statusText || error.data?.message || errorMessage;
  } else if (error instanceof Error) {
    errorMessage = error.message;
  }

  return (
    <div className="text-white text-center mt-20">
      <h1 className="text-4xl font-bold mb-4">Oops!</h1>
      <p className="text-lg">Sorry, an unexpected error has occurred.</p>
      <p className="italic text-gray-400 mt-2">{errorMessage}</p>
    </div>
  );
};

export default ErrorPage;
