import { FC } from "react";
import { zodResolver } from "@hookform/resolvers/zod";
import { FormProvider, SubmitHandler, useForm } from "react-hook-form";
import { Input } from "../../components/input/input";
import { ResetPasswordFormSchema, ResetPasswordFormType } from "./schema";
import { useResetPassword } from "./api/query";
import { Button } from "antd";
// import { useResetPassword } from "./api/query";

export const ResetPasswordForm: FC = () => {
  const methods = useForm<ResetPasswordFormType>({
    resolver: zodResolver(ResetPasswordFormSchema),
    mode: "onTouched",
    defaultValues: {
      newPassword: "",
      confirmpassword: "",
      token: "",
      email: "",
    },
  });

  const {
    handleSubmit,
    formState: { errors },
  } = methods;

  console.log('errors', errors);

  const resetPassword = useResetPassword();
  const onSubmit: SubmitHandler<ResetPasswordFormType> = (data) => {
    console.log("5173", data);
    resetPassword.mutate({
      newPassword: data.newPassword,
      confirmpassword: data.confirmpassword,
      token: new URLSearchParams(window.location.search).get("token") || "",
      email: new URLSearchParams(window.location.search).get("email") || "",
    });
  };

  return (
    <FormProvider {...methods}>
      <form className="mt-8 space-y-6" onSubmit={handleSubmit(onSubmit)}>
        <div className="space-y-4">
          <Input
            type="password"
            label="New Password"
            name="newPassword"
            placeholder="Enter new password"
            errors={errors}
          />
          <Input
            type="password"
            label="Confirm Password"
            name="confirmpassword"
            placeholder="Confirm new password"
            errors={errors}
          />
        </div>
         <Button
          htmlType="submit"
          loading={resetPassword.isPending}
          className="!h-15 px-3 py-2 rounded-xl font-medium !text-white !transition-all !duration-200 !ease-in-out !shadow-[0_4px_14px_0_rgba(0,118,255,0.39)] !text-lg cursor-pointer !border-none !bg-[#4f46e5] hover:!shadow-lg w-full"
          size="large"
        >
         Create new password
        </Button>
      </form>
    </FormProvider>
  );
};
