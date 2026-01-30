import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { GamesAPI, UpdateGameResponse } from "./query-slice";
import { AxiosError } from "axios";
import { toast } from "sonner";
import { z } from "zod";


interface ErrorResponse {
  message: string;
}


export function useGetGames() {
  return useQuery({
    queryKey: ["games"],
    queryFn: () => {
      return GamesAPI.getAllGames();
    },
    throwOnError: true,
  });
}


export function useUpdateGame() {
  const queryClient = useQueryClient();

  return useMutation<z.infer<typeof UpdateGameResponse>, AxiosError<ErrorResponse>, FormData>({
    mutationFn: async (data: FormData) => {
      return GamesAPI.updateGame(data);
    },
    onSuccess: (data) => {
      console.log('data', data);

      toast.success(data.message);

      // Optionally, invalidate the query to ensure data is refreshed
      queryClient.invalidateQueries({ queryKey: ["games"] });
    },
    onError: (error) => {
      console.error(error.response?.data.message);
    },
  });
}
