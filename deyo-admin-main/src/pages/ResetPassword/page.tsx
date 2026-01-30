import { Link } from "react-router-dom";
import Logo from "../../assets/logo.svg";
import { ResetPasswordForm } from "./form";
import { Routes } from "../../utils/routes-constants";
import { IoArrowBack } from "react-icons/io5";

const ResetPassword: React.FC = () => {
  return (
    <div className="min-h-screen bg-[#171B2C] flex items-center justify-center md:p-4 p-8">
      <div className="w-full max-w-sm space-y-8">
        <div className="text-center">
          <div className="flex justify-center">
            <img src={Logo} className="h-30 w-30 text-blue-500" alt="" />
          </div>
          <h2 className="mt-6 text-3xl font-bold text-white">
            Password Recovery
          </h2>
          <h5 className="my-6 text-md font-light text-white">
            Create a new password for your account
          </h5>
        </div>

        <ResetPasswordForm />

        <div className="text-center">
          <Link
            to={Routes.FORGOTPASSWORD}
            className="mt-12 text-md font-semibold text-white text-center flex items-center justify-center gap-2"
          ><IoArrowBack />
            Return Back
          </Link>
        </div>
      </div>
    </div>
  );
};

export default ResetPassword;
