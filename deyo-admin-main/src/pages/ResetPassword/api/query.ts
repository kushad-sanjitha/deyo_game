import { z } from "zod";
import { AxiosError } from "axios";
import { useMutation } from "@tanstack/react-query";
import { toast } from "sonner";
import { ResetPasswordAPI } from "./query-slice";
import { ResetPasswordAPIResponseSchema, ResetPasswordFormType } from "../schema";
import { useNavigate } from "react-router-dom";
import { Routes } from "../../../utils/routes-constants";

interface ErrorResponse {
  message: string;
}

export function useResetPassword() {
  const navigate = useNavigate()
  return useMutation<
    z.infer<typeof ResetPasswordAPIResponseSchema>,
    AxiosError<ErrorResponse>,
    ResetPasswordFormType
  >({
    mutationFn: (user) => ResetPasswordAPI.resetPassword(user),
    onSuccess: (data) => {
      const { message } = data;

      navigate(Routes.SIGNIN)

      toast.success(message);
    },
    onError: (error) => {
      const errorMessage = error.response?.data.message;

      toast.error(errorMessage);
    },
  });
  
}