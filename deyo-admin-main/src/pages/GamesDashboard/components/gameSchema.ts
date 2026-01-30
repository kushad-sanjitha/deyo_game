// schemas/levelSchema.ts
import { z } from "zod";

export const EditGameSchema = z.object({
  name: z.string().min(1),
  description: z.string().min(1),
  banner: z.union([z.string(), z.instanceof(File)]),
});

export type EditGameFormType = z.infer<typeof EditGameSchema>;
