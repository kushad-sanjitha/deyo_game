import { Link } from "react-router-dom";
import Logo from "../../assets/logo.svg";
import { ForgotPasswordForm } from "./form";
import { Routes } from "../../utils/routes-constants";
import { IoArrowBack } from "react-icons/io5";
import { useEmailSentStore } from "../../store/emailSent-store";
import EmailIcon from "../../assets/mail.svg";

const ForgotPassword: React.FC = () => {
  const isEmailSent = useEmailSentStore((state) => state.isEmailSent);
  const sentEmail = useEmailSentStore((state) => state.sentEmail);

  return (
    <div className="min-h-screen bg-[#171B2C] flex items-center justify-center md:p-4 p-8">
      <div className="w-full max-w-sm space-y-8">
        <div className="text-center">
          <div className="flex justify-center">
            <img src={Logo} className="h-30 w-30 text-blue-500" alt="" />
          </div>
          {isEmailSent ? null : (
            <h2 className="mt-6 text-3xl font-bold text-white">
              Password Recovery
            </h2>
          )}

          {isEmailSent ? null : (
            <h5 className="my-6 text-md font-light text-white">
              Enter the Email to which your account was registered
            </h5>
          )}
        </div>

        {isEmailSent ? (
          <div className="bg-[#242A43] rounded-lg p-6 text-center text-white w-full">
            <div className="flex justify-center mb-4">
              <img src={EmailIcon} alt="Email Icon" className="h-22 w-22" />
            </div>
            We have sent an email to{" "}
            <span className="font-semibold">{sentEmail}</span> with a
            verification link to reset your password. Please check your inbox.
          </div>
        ) : (
          <ForgotPasswordForm />
        )}

        <div className="text-center">
          <Link
            to={Routes.SIGNIN}
            className="mt-12 text-md font-semibold text-white text-center flex items-center justify-center gap-2"
          >
            <IoArrowBack />
            Return Back
          </Link>
        </div>
      </div>
    </div>
  );
};

export default ForgotPassword;
