import { z } from "zod";
import { API_ENDPOINT } from "../../../utils/endpoints-constant";
import { api } from "../../../utils/api";
import { ForgotPasswordAPIResponseSchema, ForgotPasswordFormSchema } from "../schema";

const ForgotPasswordRequest = ForgotPasswordFormSchema;

const ForgotPasswordResponse = ForgotPasswordAPIResponseSchema;

const forgotPassword = api<
  z.infer<typeof ForgotPasswordRequest>,
  z.infer<typeof ForgotPasswordResponse>
>({
  method: "POST",
  path: API_ENDPOINT.FORGOT_PASSWORD,
  requestSchema: ForgotPasswordRequest,
  responseSchema: ForgotPasswordResponse,
  type: "public"
});

export const ForgotPasswordAPI = {
  forgotPassword,
};