import { z } from "zod";
import { api } from "../../../utils/api";
import { API_ENDPOINT } from "../../../utils/endpoints-constant";
import { zfd } from "zod-form-data";



export const SingleLevelAPISchema = z.object({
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
  createdAt: z.string(),
  updatedAt: z.string(),
  __v: z.number(),
});

const LevelAPISchema = z.object({
  data: z.array(SingleLevelAPISchema),
});


const GetLevelsRequest = z.object({
  gameId: z.string().min(1, "Game ID is required"),
});

export const DeleteLevelsRequest = z.object({
  levelId: z.string().min(1, "Level ID is required"),
});

export const DeleteLetterRequest = z.object({
  letterId: z.string().min(1, "Letter ID is required"),
});

export const UpdateLevelFormDataSchema = zfd.formData({
  levelId: zfd.text(),
  totalRounds: zfd.numeric(),
  gridSize: zfd.numeric(),
  timeLimit: zfd.numeric(),
  // relisteningAllowed: zfd.numeric(),
  score: zfd.numeric(),
  backgroundImage: zfd.file(z.instanceof(File).or(z.string())), // handles both existing string or uploaded File
});

export const CreateLevelFormDataSchema = zfd.formData({
  gameId: zfd.text(),
  totalRounds: zfd.numeric(),
  gridSize: zfd.numeric(),
  timeLimit: zfd.numeric(),
  // relisteningAllowed: zfd.numeric(),
  score: zfd.numeric(),
  backgroundImage: zfd.file(z.instanceof(File).or(z.string())), // handles both existing string or uploaded File
});


export const CreateLetterFormDataSchema = zfd.formData({
  letter: zfd.text(),
  audioUrl: zfd.file(z.instanceof(File).or(z.string())),
});


const GetLevelsResponse = LevelAPISchema;

export const UpdateLevelResponse = z.object({
  message: z.string(),
  data: SingleLevelAPISchema,
});


export const CreateLevelResponse = z.object({
  message: z.string(),
  data: SingleLevelAPISchema,
});


export const DeleteLevelResponse = z.object({
  message: z.string(),
});


export const CreateLetterResponse = z.object({
  message: z.string(),
  data: z.object({
    letter: z.string(),
    audioUrl: z.string(),
    _id: z.string(),
    createdAt: z.string(),
    updatedAt: z.string(),
    __v: z.number(),
  }),
});


export const SingleLettersAPISchema = z.object({
  _id: z.string(),
  letter: z.string(),
  audioUrl: z.string(),
  createdAt: z.string(),
  updatedAt: z.string(),
  __v: z.number(),
});

const LettersPISchema = z.object({
  data: z.array(SingleLettersAPISchema),
});

const GetAllLettersRequest = z.void();


const getLevels = api<
  z.infer<typeof GetLevelsRequest>,
  z.infer<typeof GetLevelsResponse>
>({
  path: ({ gameId }) => `/games/${gameId}/levels`,
  method: "GET",
  requestSchema: GetLevelsRequest,
  responseSchema: GetLevelsResponse,
});


const getAllLetters = api<
  z.infer<typeof GetAllLettersRequest>,
  z.infer<typeof LettersPISchema>
>({
  path: API_ENDPOINT.LETTERS,
  method: "GET",
  requestSchema: GetAllLettersRequest,
  responseSchema: LettersPISchema,
});


const createLetters = api<
  FormData,
  z.infer<typeof CreateLetterResponse>
>({
  path: API_ENDPOINT.LETTERS,
  method: "POST",
  requestSchema: CreateLetterFormDataSchema.transform((data) => {
    const formData = new FormData();
    Object.entries(data).forEach(([key, value]) => {
      formData.append(key, value as string | Blob);
    });
    return formData;
  }),
  responseSchema: CreateLetterResponse,
});





const createLevel = api<
  FormData,
  z.infer<typeof UpdateLevelResponse>
>({
  path: API_ENDPOINT.LEVELS,
  method: "POST",
  requestSchema: CreateLevelFormDataSchema.transform((data) => {
    const formData = new FormData();
    Object.entries(data).forEach(([key, value]) => {
      formData.append(key, value as string | Blob);
    });
    return formData;
  }),
  responseSchema: UpdateLevelResponse,
});


const updateLevel = api<
  FormData,
  z.infer<typeof UpdateLevelResponse>
>({
  path: (formData) => {
    const levelId = formData.get("levelId") as string;
    return `${API_ENDPOINT.LEVELS}/${levelId}`;
  },
  method: "PATCH",
  requestSchema: UpdateLevelFormDataSchema.transform((data) => {
    const formData = new FormData();
    Object.entries(data).forEach(([key, value]) => {
      formData.append(key, value as string | Blob);
    });
    return formData;
  }),
  responseSchema: UpdateLevelResponse,
});


const deleteLevel = api<
  z.infer<typeof DeleteLevelsRequest>,
  z.infer<typeof DeleteLevelResponse>
>({
  path: (params) => `${API_ENDPOINT.LEVELS}/${params.levelId}`,
  method: "DELETE",
  requestSchema: DeleteLevelsRequest,
  responseSchema: DeleteLevelResponse,
});


const deleteLetter = api<
  z.infer<typeof DeleteLetterRequest>,
  z.infer<typeof DeleteLevelResponse>
>({
  path: (params) => `${API_ENDPOINT.LETTERS}/${params.letterId}`,
  method: "DELETE",
  requestSchema: DeleteLetterRequest,
  responseSchema: DeleteLevelResponse,
});


export const GameLevelAPI = {
  getLevels,
  updateLevel,
  createLevel,
  deleteLevel,
  getAllLetters,
  createLetters,
  deleteLetter
};