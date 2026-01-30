// schemas/levelSchema.ts
import { z } from "zod";

export const EditLevelSchema = z.object({
  totalRounds: z.number().min(1),
  gridSize: z.number().min(1),
  timeLimit: z.number().min(1),
  // relisteningAllowed: z.number().min(0),
  score: z.number().min(0),
  backgroundImage: z.union([z.string(), z.instanceof(File)]),
});

export type EditLevelFormType = z.infer<typeof EditLevelSchema>;
