import { z } from "zod";
import { api } from "../../../utils/api";
import { API_ENDPOINT } from "../../../utils/endpoints-constant";
import { zfd } from "zod-form-data";


const UserAPISchema = z.object({
  message: z.string(),
  user: z.object({
    id: z.string(),
    name: z.string(),
    email: z.string(),
    // roles: z.array(z.string()),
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
    lastUpdated: z.string().optional(),
  }),
});

const GetLoggedUserRequest = z.void();


export const UpdateUserDataSchema = zfd.formData({
  name: zfd.text(),
  email: zfd.text(),
  profilePicture: zfd.file(z.instanceof(File).or(z.string())), // handles both existing string or uploaded File
});


export const GetLoggeUserResponse = UserAPISchema;

const getUser = api<
  z.infer<typeof GetLoggedUserRequest>,
  z.infer<typeof GetLoggeUserResponse>
>({
  path: API_ENDPOINT.USER,
  method: "GET",
  requestSchema: GetLoggedUserRequest,
  responseSchema: GetLoggeUserResponse,
});

const updateUser = api<
  FormData,
  z.infer<typeof GetLoggeUserResponse>
>({
  path: API_ENDPOINT.USER,
  method: "PUT",
  requestSchema: UpdateUserDataSchema.transform((data) => {
    const formData = new FormData();
    Object.entries(data).forEach(([key, value]) => {
      formData.append(key, value as string | Blob);
    });
    return formData;
  }),
  responseSchema: GetLoggeUserResponse,
});

export const UserAPI = {
  getUser,
  updateUser
};