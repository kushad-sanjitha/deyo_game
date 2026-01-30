import { z } from "zod";

export const RefreshTokenAPIRequestSchema = z.void()

export const RefreshTokenAPIResponseSchema = z.object({
    token: z.string()
});