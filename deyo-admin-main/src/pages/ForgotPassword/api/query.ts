import { z } from "zod";
import { AxiosError } from "axios";
import { useMutation } from "@tanstack/react-query";
import { toast } from "sonner";
import { ForgotPasswordAPI } from "./query-slice";
import { ForgotPasswordAPIResponseSchema, ForgotPasswordFormType } from "../schema";
import { useEmailSentStore } from "../../../store/emailSent-store";

interface ErrorResponse {
  message: string;
}

export function useForgotPassword() {
  const setEmailSent = useEmailSentStore((state) => state.setEmailSent);
  const setSentEmail = useEmailSentStore((state) => state.setSentEmail);
  return useMutation<
    z.infer<typeof ForgotPasswordAPIResponseSchema>,
    AxiosError<ErrorResponse>,
    ForgotPasswordFormType
  >({
    mutationFn: (user) => ForgotPasswordAPI.forgotPassword(user),
    onSuccess: (data, variables) => {
      const { message } = data;
      setEmailSent(true); // Set email sent state to true
      setSentEmail(variables.email); // Set the sent email address

      toast.success(message);
    },
    onError: (error) => {
      const errorMessage = error.response?.data.message;

      toast.error(errorMessage);
    },
  });
}