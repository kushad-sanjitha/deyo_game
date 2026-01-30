import React, { FC } from "react";
import { FieldErrors, useFormContext } from "react-hook-form";
import { InputErrorMessage } from "./input-error-message";
import { IoKeyOutline, IoMailOutline } from "react-icons/io5";
import { FaEye, FaEyeSlash } from "react-icons/fa";

export interface InputErrorProps {
  name: string;
  errors?: FieldErrors;
}

export interface InputProps
  extends InputErrorProps,
    Omit<React.InputHTMLAttributes<HTMLInputElement>, "name"> {
  label: string;
  type?: string;
}

export const Input: FC<InputProps> = ({
  className,
  name,
  label,
  type = "text",
  errors,
  ...props
}) => {
  const { register } = useFormContext();
  const [showPassword, setShowPassword] = React.useState(false);

  const hasError = Object.prototype.hasOwnProperty.call(errors, name);
  const isPassword = type === "password";
  const isEmail = type === "email";

  return (
    <div className="w-full">
      <label
        htmlFor={name}
        className="block text-gray-300 mb-2 text-base font-medium"
      >
        {label}
      </label>
      <div className="relative">
        <div className="absolute left-4 top-1/2 -translate-y-1/2 text-gray-400">
          {isPassword ? (
            <IoKeyOutline size={20} />
          ) : isEmail ? (
            <IoMailOutline size={20} />
          ) : null}
        </div>
        <input
          type={isPassword && showPassword ? "text" : type}
          {...register(name)}
          {...props}
          className={`w-full pl-12 pr-12 py-4 bg-white/6 border border-white rounded-xl 
            focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent
            text-white placeholder-gray-400 ${
              hasError ? "border-red-500" : ""
            } ${className}`}
        />
        {isPassword && (
          <button
            type="button"
            onClick={() => setShowPassword(!showPassword)}
            className="absolute right-4 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-300 cursor-pointer"
          >
            {showPassword ? <FaEye size={20} /> : <FaEyeSlash size={20} />}
          </button>
        )}
      </div>
      <InputErrorMessage name={name} errors={errors} />
    </div>
  );
};
