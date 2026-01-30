import { z } from "zod";
import { API_ENDPOINT } from "../../../utils/endpoints-constant";
import { api } from "../../../utils/api";
import { ResetPasswordAPIResponseSchema, ResetPasswordFormSchema } from "../schema";

const ResetPasswordRequest = ResetPasswordFormSchema;

const ResetPasswordResponse = ResetPasswordAPIResponseSchema;

const resetPassword = api<
  z.infer<typeof ResetPasswordRequest>,
  z.infer<typeof ResetPasswordResponse>
>({
  method: "POST",
  path: API_ENDPOINT.RESET_PASSWORD,
  requestSchema: ResetPasswordRequest,
  responseSchema: ResetPasswordResponse,
  type: "public"
});

export const ResetPasswordAPI = {
  resetPassword,
};