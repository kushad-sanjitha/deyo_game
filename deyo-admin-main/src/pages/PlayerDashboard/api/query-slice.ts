import { z } from "zod";
import { api } from "../../../utils/api";
import { API_ENDPOINT } from "../../../utils/endpoints-constant";


const SinglePlayerAPISchema = z.object({
  _id: z.string(),
  name: z.string(),
  email: z.string(),
  roles: z.array(z.string()),
  fluttermoji: z.string().nullable(),
  currentLevel: z
    .object({
      _id: z.string(),
      game: z.string(),
      level: z.number(),
      config: z.object({
        totalRounds: z.number(),
        gridSize: z.number(),
        timeLimit: z.number(),
        // relisteningAllowed: z.number(),
        score: z.number(),
        backgroundImage: z.string().url(),
      }),
    })
    .nullable(),
  profilePicture: z.string().nullable(),
  totalScore: z.number(),
  currentRound: z.number(),
  currentScore: z.number(),
  isLevelCompleted: z.boolean(),
  isGameCompleted: z.boolean(),
  createdAt: z.string().optional(),
  updatedAt: z.string().optional(),
  __v: z.number().optional(),
});




const PlayersAPISchema = z.object({
  data: z.array(SinglePlayerAPISchema),
  message: z.string(),
});

const GetAllPlayersRequest = z.void();

const GetAllPlayersResponse = PlayersAPISchema;

const getAllPalyers = api<
  z.infer<typeof GetAllPlayersRequest>,
  z.infer<typeof GetAllPlayersResponse>
>({
  path: API_ENDPOINT.PLAYERS,
  method: "GET",
  requestSchema: GetAllPlayersRequest,
  responseSchema: GetAllPlayersResponse,
});


export const PlayersAPI = {
  getAllPalyers,
};