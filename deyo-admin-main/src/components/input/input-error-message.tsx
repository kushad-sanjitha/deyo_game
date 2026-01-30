import { FC } from "react";
import { InputErrorProps } from "./input";
import { ErrorMessage } from "@hookform/error-message";


export const InputErrorMessage: FC<InputErrorProps> = ({ errors, name }) => {
  return (
    <ErrorMessage
      errors={errors}
      name={name}
      render={({ message }) => <p className="mt-1 text-sm text-red-500">{message}</p>}
    />
  );
};