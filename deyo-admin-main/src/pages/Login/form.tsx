import { FC } from "react";
import { zodResolver } from "@hookform/resolvers/zod";
import { FormProvider, SubmitHandler, useForm } from "react-hook-form";
import { useSignIn } from "./api/query";
import { SignInFormSchema, SignInFormType } from "./schema";
import { Input } from "../../components/input/input";
import { Link } from "react-router-dom";
import { Routes } from "../../utils/routes-constants";
import { Button } from "antd";

export const SignInForm: FC = () => {
  const methods = useForm<SignInFormType>({
    resolver: zodResolver(SignInFormSchema),
  });

  const {
    handleSubmit,
    formState: { errors },
  } = methods;

  const signIn = useSignIn();

  const onSubmit: SubmitHandler<SignInFormType> = (data) => {
    signIn.mutate(data);
  };

  return (
    <FormProvider {...methods}>
      <form className="mt-8 space-y-6" onSubmit={handleSubmit(onSubmit)}>
        <div className="space-y-4">
          <Input
            type="email"
            label="Email"
            name="email"
            placeholder="Enter your email"
            errors={errors}
          />
          <Input
            type="password"
            label="Password"
            name="password"
            placeholder="Password"
            errors={errors}
          />
        </div>

        <div className="flex items-center justify-end">
          <Link
            to={Routes.FORGOTPASSWORD}
            className="text-base text-gray-400 hover:text-blue-500 transition-colors"
          >
            Forgot Password?
          </Link>
        </div>

        <Button
          htmlType="submit"
          loading={signIn.isPending}
          className="!h-15 px-3 py-2 rounded-xl font-medium !text-white !transition-all !duration-200 !ease-in-out !shadow-[0_4px_14px_0_rgba(0,118,255,0.39)] !text-lg cursor-pointer !border-none !bg-[#4f46e5] hover:!shadow-lg w-full"
          size="large"
        >
          Sign In
        </Button>
      </form>
    </FormProvider>
  );
};
