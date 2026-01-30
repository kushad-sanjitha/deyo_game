import { useQuery } from "@tanstack/react-query";
import { PlayersAPI } from "./query-slice";




export function useGetPlayers() {
  return useQuery({
    queryKey: ["players"],
    queryFn: () => {
      return PlayersAPI.getAllPalyers();
    },
    throwOnError: true,
  });
}


