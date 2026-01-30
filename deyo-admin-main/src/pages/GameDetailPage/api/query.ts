import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { z } from "zod";
import { AxiosError } from "axios";
import { CreateLetterResponse, GameLevelAPI, UpdateLevelResponse } from "./query-slice";
import { toast } from "sonner";

interface ErrorResponse {
  message: string;
}

interface DeleteLevelInput {
  levelId: string;
}

interface DeleteLetterInput {
  letterId: string;
}


export function useGetLetters() {
  return useQuery({
    queryKey: ["letters-sounds"],
    queryFn: () => {
      return GameLevelAPI.getAllLetters();
    },
    throwOnError: true,
  });
}


// Define the mutation hook to delete a task
export function useUpdateLevel() {
  const queryClient = useQueryClient();

  return useMutation<z.infer<typeof UpdateLevelResponse>, AxiosError<ErrorResponse>, FormData>({
    mutationFn: async (data: FormData) => {
      return GameLevelAPI.updateLevel(data);
    },
    onSuccess: (data) => {

      toast.success(data.message);

      // Optionally, invalidate the query to ensure data is refreshed
      queryClient.invalidateQueries({ queryKey: ["game-details"] });
    },
    onError: (error) => {
      console.error(error.response?.data.message);
    },
  });
}

export function useCreateLevel() {
  const queryClient = useQueryClient();

  return useMutation<z.infer<typeof UpdateLevelResponse>, AxiosError<ErrorResponse>, FormData>({
    mutationFn: async (data: FormData) => {
      return GameLevelAPI.createLevel(data);
    },
    onSuccess: (data) => {
      toast.success(data.message);

      // Optionally, invalidate the query to ensure data is refreshed
      queryClient.invalidateQueries({ queryKey: ["game-details"] });
    },
    onError: (error: AxiosError<ErrorResponse>) => {
      console.error(error.response?.data.message);
    },
  });
}


export function useCreateLetter() {
  const queryClient = useQueryClient();

  return useMutation<z.infer<typeof CreateLetterResponse>, AxiosError<ErrorResponse>, FormData>({
    mutationFn: async (data: FormData) => {
      return GameLevelAPI.createLetters(data);
    },
    onSuccess: (data) => {
      toast.success(data.message);

      // Optionally, invalidate the query to ensure data is refreshed
      queryClient.invalidateQueries({ queryKey: ["letters-sounds"] });
    },
    onError: (error: AxiosError<ErrorResponse>) => {
      console.error(error.response?.data.message);
    },
  });
}


export function useDeleteLevel() {
  const queryClient = useQueryClient();

  return useMutation<{ message: string }, AxiosError<ErrorResponse>, DeleteLevelInput>({
    mutationFn: async (data: DeleteLevelInput) => {
      return GameLevelAPI.deleteLevel({ levelId: data.levelId });
    },
    onSuccess: (data) => {
      toast.success(data.message);
      queryClient.invalidateQueries({ queryKey: ["game-details"] });
    },
    onError: (error) => {
      console.error(error.response?.data.message);
    },
  });
}



export function useDeleteLetter() {
  const queryClient = useQueryClient();

  return useMutation<{ message: string }, AxiosError<ErrorResponse>, DeleteLetterInput>({
    mutationFn: async (data: DeleteLetterInput) => {
      return GameLevelAPI.deleteLetter({ letterId: data.letterId });
    },
    onSuccess: (data) => {
      toast.success(data.message);
      queryClient.invalidateQueries({ queryKey: ["letters-sounds"] });
    },
    onError: (error) => {
      console.error(error.response?.data.message);
    },
  });
}

