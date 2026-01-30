import { z } from "zod";
import { AxiosRequestConfig, Method } from "axios";
import { instance, instanceWithoutInterceptors } from "../lib/axiosInstance";

interface APICallPayload<Request, Response> {
  method: Method;
  path: string | ((requestData: Request) => string);
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  requestSchema: z.ZodType<Request, z.ZodTypeDef, any>;
  responseSchema: z.ZodType<Response>;
  type?: "private" | "public";
}

export function api<Request, Response>({
  type = "private",
  method,
  path,
  requestSchema,
  responseSchema,
}: APICallPayload<Request, Response>) {
  return async (requestData: Request) => {
    // ✅ Skip parsing if requestData is FormData
    const isFormData = requestData instanceof FormData;

    if (!isFormData) {
      requestSchema.parse(requestData);
    }

    // Determine the API URL
    const url = typeof path === "function" ? path(requestData) : path;

    // Prepare Axios config
    const config: AxiosRequestConfig = {
      method,
      url,
    };

    if (method === "GET") {
      config.params = requestData;
    } else {
      config.data = requestData;
      if (isFormData) {
        config.headers = {
          "Content-Type": "multipart/form-data",
        };
      }
    }

    // Make API call
    const response =
      type === "private"
        ? await instance(config)
        : await instanceWithoutInterceptors(config);

    // Parse and validate response
    const result = responseSchema.safeParse(response.data);
    if (!result.success) {
      throw new Error(result.error.message);
    }

    return result.data;
  };
}
