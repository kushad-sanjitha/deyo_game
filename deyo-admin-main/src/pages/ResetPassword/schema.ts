import { z } from "zod";

export const ResetPasswordFormSchema = z
  .object({
    newPassword: z
      .string()
      .trim()
      .min(6, { message: "Password must be at least 6 characters long" }),
    confirmpassword: z
      .string()
      .trim()
      .min(6, { message: "Password must be at least 6 characters long" }),
    token: z
      .string(),
    email: z
      .string(),
  })
  .refine((data) => data.newPassword === data.confirmpassword, {
    path: ["confirmpassword"],
    message: "Passwords do not match",
  });

export type ResetPasswordFormType = z.infer<typeof ResetPasswordFormSchema>;
export type ResetPasswordFieldName = keyof ResetPasswordFormType;

export const ResetPasswordAPIResponseSchema = z.object({
  message: z.string(),
});
