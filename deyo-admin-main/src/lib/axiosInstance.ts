import axios, {
  AxiosError,
  CreateAxiosDefaults,
  InternalAxiosRequestConfig,
} from "axios";
import { useUserStore } from "../store/user-store";
import { getRefreshToken } from "../services/refresh-token/api";

interface CustomAxiosRequestConfig extends InternalAxiosRequestConfig {
  _retry?: boolean;
}

const baseConfig: CreateAxiosDefaults = {
  baseURL: `${import.meta.env.VITE_BASE_URL}`,
  withCredentials: true,
};

export const instanceWithoutInterceptors = axios.create(baseConfig);

export const instance = axios.create(baseConfig);

instance.defaults.headers.common["X-Auth-Type"] = "jwt";

instance.interceptors.request.use(
  function (config) {
    const accessToken = useUserStore.getState().user?.token;

    if (accessToken) {
      config.headers.Authorization = `Bearer ${accessToken}`;
    }

    return config;
  },
  function (error) {
    return Promise.reject(error);
  }
);

instance.interceptors.response.use(
  function (response) {
    return response;
  },
  async function (error: AxiosError) {
    const originalRequest: CustomAxiosRequestConfig | undefined = error.config;

    if (error?.response?.status === 500) {
      return Promise.reject({ isError: true, errorCode: 500, errorMsg: error.message });
    }
    if (error.code === "ERR_NETWORK") {
      return Promise.reject({
        isError: true,
        errorCode: 'ERR_NETWORK',
        errorMsg: error.message,
      });
    }

    if (
      error.response?.status === 401 &&
      originalRequest &&
      !originalRequest._retry
    ) {
      originalRequest._retry = true;
      try {
        const response = await getRefreshToken();
        const { token } = response;

        useUserStore.setState({ user: { token: token } });
        instance.defaults.headers.common["Authorization"] = `Bearer ${token}`;

        originalRequest.headers.Authorization = `Bearer ${token}`;

        return instance(originalRequest);
      } catch (error) {
        if (error instanceof AxiosError && error.response?.status === 403) {
          useUserStore.getState().removeCredentials();
          return;
        }
      }
    }

    return Promise.reject(error);
  }
);