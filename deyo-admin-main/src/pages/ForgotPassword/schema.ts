import { z } from "zod";

export const ForgotPasswordFormSchema = z.object({
    email: z
        .string()
        .min(1, "Email is required")
        .trim()
        .email({ message: "Invalid Email" })
        .toLowerCase(),
});

export type ForgotPasswordFormType = z.infer<typeof ForgotPasswordFormSchema>;

export type ForgotPasswordFieldName = keyof ForgotPasswordFormType;

export const ForgotPasswordAPIResponseSchema = z.object({
    message: z.string(),
});