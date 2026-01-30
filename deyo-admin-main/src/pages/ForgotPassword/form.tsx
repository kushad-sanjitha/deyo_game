import { FC } from "react";
import { zodResolver } from "@hookform/resolvers/zod";
import { FormProvider, SubmitHandler, useForm } from "react-hook-form";
import { useForgotPassword } from "./api/query";
import { Input } from "../../components/input/input";
import { ForgotPasswordFormSchema, ForgotPasswordFormType } from "./schema";
import { Button } from "antd";

export const ForgotPasswordForm: FC = () => {
  const methods = useForm<ForgotPasswordFormType>({
    resolver: zodResolver(ForgotPasswordFormSchema),
  });

  const {
    handleSubmit,
    formState: { errors },
  } = methods;

  const forgotPassword = useForgotPassword();

  const onSubmit: SubmitHandler<ForgotPasswordFormType> = (data) => {
    forgotPassword.mutate(data);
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
        </div>

         <Button
          htmlType="submit"
          loading={forgotPassword.isPending}
          className="!h-15 px-3 py-2 rounded-xl font-medium !text-white !transition-all !duration-200 !ease-in-out !shadow-[0_4px_14px_0_rgba(0,118,255,0.39)] !text-lg cursor-pointer !border-none !bg-[#4f46e5] hover:!shadow-lg w-full"
          size="large"
        >
         Recover Password
        </Button>
      </form>
    </FormProvider>
  );
};
