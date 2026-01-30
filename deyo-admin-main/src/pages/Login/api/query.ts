import { z } from "zod";
import { AxiosError } from "axios";
import { useMutation } from "@tanstack/react-query";
import { toast } from "sonner";
import { useUserStore } from "../../../store/user-store";
import { SignInAPIResponseSchema, SignInFormType } from "../schema";
import { SignInAPI } from "./query-slice";

interface ErrorResponse {
  message: string;
}

export function useSignIn() {
  const { setCredentials } = useUserStore();
  return useMutation<
    z.infer<typeof SignInAPIResponseSchema>,
    AxiosError<ErrorResponse>,
    SignInFormType
  >({
    mutationFn: (user) => SignInAPI.signIn(user),
    onSuccess: (data) => {
      const { token, message } = data;

      setCredentials({
        token: token,
      });

      toast.success(message);
    },
    onError: (error) => {
      const errorMessage = error.response?.data.message;

      toast.error(errorMessage);
    },
  });
}