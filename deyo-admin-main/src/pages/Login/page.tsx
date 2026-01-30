import Logo from "../../assets/logo.svg";
import { SignInForm } from "./form";

const Login: React.FC = () =>  {
  return (
    <div className="min-h-screen bg-[#171B2C] flex items-center justify-center md:p-4 p-8">
      <div className="w-full max-w-sm space-y-8">
        <div className="text-center">
          <div className="flex justify-center">
            <img src={Logo} className="h-30 w-30 text-blue-500" alt="" />
          </div>
          <h2 className="mt-6 text-3xl font-bold text-white">
            Welcome back!
          </h2>
        </div>

        <SignInForm />
      </div>
    </div>
  );
};

export default Login;
