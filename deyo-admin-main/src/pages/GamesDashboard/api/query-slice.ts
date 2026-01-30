import { z } from "zod";
import { api } from "../../../utils/api";
import { API_ENDPOINT } from "../../../utils/endpoints-constant";
import { zfd } from "zod-form-data";


const SingleGameAPISchema = z.object({
  _id: z.string(),
  name: z.string(),
  description: z.string(),
  status: z.enum(["active", "inactive"]),
  createdAt: z.string(),
  updatedAt: z.string(),
  __v: z.number().optional(),
  banner: z.string().optional(),
  levels: z.array(
    z.object({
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
  ),
});

const GameAPISchema = z.object({
  data: z.array(SingleGameAPISchema),
});

export const UpdateGameResponse = z.object({
  message: z.string(),
  data: SingleGameAPISchema,
});

const GetAllGamesRequest = z.void();

export const UpdateGameFormDataSchema = zfd.formData({
  gameId: zfd.text(),
  name: zfd.text(),
  description: zfd.text(),
  banner: zfd.file(z.instanceof(File).or(z.string())), // handles both existing string or uploaded File
});


const GetAllGamesResponse = GameAPISchema;

const getAllGames = api<
  z.infer<typeof GetAllGamesRequest>,
  z.infer<typeof GetAllGamesResponse>
>({
  path: API_ENDPOINT.GAMES,
  method: "GET",
  requestSchema: GetAllGamesRequest,
  responseSchema: GetAllGamesResponse,
});

const updateGame = api<
  FormData,
  z.infer<typeof UpdateGameResponse>
>({
  path: (formData) => {
    const gameId = formData.get("gameId") as string;
    return `${API_ENDPOINT.GAMES}/${gameId}`;
  },
  method: "PATCH",
  requestSchema: UpdateGameFormDataSchema.transform((data) => {
    const formData = new FormData();
    Object.entries(data).forEach(([key, value]) => {
      formData.append(key, value as string | Blob);
    });
    return formData;
  }),
  responseSchema: UpdateGameResponse,
});

export const GamesAPI = {
  getAllGames,
  updateGame
};