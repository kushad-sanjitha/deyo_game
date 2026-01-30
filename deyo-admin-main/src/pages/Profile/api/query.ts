import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { GetLoggeUserResponse, UserAPI } from "./query-slice";
import { AxiosError } from "axios";
import { z } from "zod";
import { toast } from "sonner";

interface ErrorResponse {
    message: string;
}


export function useGetUser() {
  return useQuery({
    queryKey: ["profile"],
    queryFn: () => {
      return UserAPI.getUser();
    },
    // throwOnError: true,
  });
}


export function useUpdateUser() {
  const queryClient = useQueryClient();

  return useMutation<z.infer<typeof GetLoggeUserResponse>, AxiosError<ErrorResponse>, FormData>({
    mutationFn: async (data: FormData) => {
      return UserAPI.updateUser(data);
    },
    onSuccess: (data) => {
      console.log('data', data);

      toast.success(data.message);

      // Optionally, invalidate the query to ensure data is refreshed
      queryClient.invalidateQueries({ queryKey: ["profile"] });
    },
    onError: (error) => {
      console.error(error.response?.data.message);
    },
  });
}