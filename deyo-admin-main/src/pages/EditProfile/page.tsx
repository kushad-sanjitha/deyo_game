import React, { useEffect, useState } from "react";
import { Input, Button, Upload, GetProp, UploadProps, message } from "antd";
import { LoadingOutlined, PlusOutlined } from "@ant-design/icons";
import {
  useForm,
  Controller,
  FormProvider,
  SubmitHandler,
} from "react-hook-form";
import { useBreadcrumb } from "../../context/BreadcrumbContext";
import { useGetUser, useUpdateUser } from "../Profile/api/query";
import { useNavigate } from "react-router-dom";

type FileType = Parameters<GetProp<UploadProps, "beforeUpload">>[0];

interface EditProfileFormType {
  name: string;
  email: string;
  profilePicture?: File | null;
}

const EditProfile: React.FC = () => {
  const { data, isLoading } = useGetUser();
  const { mutate: updateUser, isPending } = useUpdateUser();
  const { setBreadcrumb } = useBreadcrumb();
  const navigate = useNavigate();

  const methods = useForm<EditProfileFormType>({
    defaultValues: {
      name: "",
      email: "",
    },
  });

  const {
    control,
    setValue,
    handleSubmit,
    reset,
    formState: { errors },
    setError,
    clearErrors,
  } = methods;

  const handleImageUpload = (file: FileType) => {
    const isValid = beforeUpload(file);
    console.log("file", file);
    if (isValid) {
      setFile(file);
      setLoading(true);
      getBase64(file, (url) => {
        setImageUrl(url);
        setLoading(false);
      });
      setValue("profilePicture", file); // ✅ Set in form
      clearErrors("profilePicture"); // ✅ Clear any existing error
    } else {
      setError("profilePicture", {
        type: "manual",
        message: "Only JPG/PNG images under 2MB are allowed.",
      });
    }
    return false; // Prevent default upload
  };

  const [file, setFile] = useState<File | null>(null);
  const [imageUrl, setImageUrl] = useState<string>();
  const [loading, setLoading] = useState(false);

  const getBase64 = (img: FileType, callback: (url: string) => void) => {
    const reader = new FileReader();
    reader.addEventListener("load", () => callback(reader.result as string));
    reader.readAsDataURL(img);
  };

  const beforeUpload = (file: FileType) => {
    const isJpgOrPng = file.type === "image/jpeg" || file.type === "image/png";
    if (!isJpgOrPng) message.error("You can only upload JPG/PNG files!");
    const isLt2M = file.size / 1024 / 1024 < 2;
    if (!isLt2M) message.error("Image must be smaller than 2MB!");
    return isJpgOrPng && isLt2M;
  };

  useEffect(() => {
    setBreadcrumb({
      title: "Edit Profile",
      backText: "Back to Profile",
      backLink: "/profile",
    });

    if (data?.user) {
      reset({
        name: data.user.name,
        email: data.user.email,
      });
      setImageUrl(data?.user?.profilePicture ?? undefined);
    }
  }, [data, reset]);

  const onSubmit: SubmitHandler<EditProfileFormType> = (values) => {
    const formData = new FormData();
    formData.append("name", values.name);
    formData.append("email", values.email);
    if (file) formData.append("profilePicture", file);
    updateUser(formData);
  };

  if (isLoading) return <div>Loading...</div>;

  return (
    <div className="w-full items-end mx-auto bg-[#242A43] p-6 rounded-xl text-white shadow-md">
      <FormProvider {...methods}>
        <form onSubmit={handleSubmit(onSubmit)} className="space-y-6">
          <div className="flex flex-col lg:flex-row justify-start gap-10 mb-8 items-start">
            <div className="max-w-xs w-full">
              <label className="block mb-2 font-medium">Profile Picture</label>
              <Upload
                name="avatar"
                listType="picture-circle"
                className="avatar-uploader"
                showUploadList={false}
                beforeUpload={handleImageUpload}
              >
                {imageUrl ? (
                  <img
                    src={imageUrl}
                    alt="avatar"
                    style={{
                      width: "100%",
                      objectFit: "cover",
                      borderRadius: "50%",
                    }}
                  />
                ) : (
                  <div>
                    {loading ? <LoadingOutlined /> : <PlusOutlined />}
                    <div style={{ marginTop: 8 }}>Upload</div>
                  </div>
                )}
              </Upload>
              {/* ✅ Show validation error if exists */}
              {errors.profilePicture && (
                <p className="text-red-500 text-xs mt-2">
                  {errors.profilePicture.message?.toString()}
                </p>
              )}
            </div>

            <div className="w-full flex space-y-4 lg:gap-10 gap-4 md:flex-row flex-col">
              <div className="max-w-md w-full">
                <label className="block mb-2 font-medium md:text-base text-xs whitespace-nowrap">
                  Name
                </label>
                <Controller
                  name="name"
                  control={control}
                  rules={{ required: "Name is required" }}
                  render={({ field: controllerField }) => (
                    <>
                      <Input
                        {...controllerField}
                        size="large"
                        className={`custom-input !w-full !bg-white/6 !text-white ${
                          errors.name ? "!border-red-500" : ""
                        }`}
                      />
                      {errors.name && (
                        <p className="text-red-500 text-xs mt-1">
                          {errors.name.message}
                        </p>
                      )}
                    </>
                  )}
                />
              </div>

              <div className="max-w-md w-full">
                <label className="block mb-2 font-medium md:text-base text-xs whitespace-nowrap">
                  Email Address
                </label>
                <Controller
                  name="email"
                  control={control}
                  rules={{
                    required: "Email is required",
                    pattern: {
                      value: /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
                      message: "Invalid email address",
                    },
                  }}
                  render={({ field: controllerField }) => (
                    <>
                      <Input
                        {...controllerField}
                        size="large"
                        className={`custom-input !w-full !bg-white/6 !text-white ${
                          errors.email ? "!border-red-500" : ""
                        }`}
                      />
                      {errors.email && (
                        <p className="text-red-500 text-xs mt-1">
                          {errors.email.message}
                        </p>
                      )}
                    </>
                  )}
                />
              </div>
            </div>
          </div>

          <div className="w-full flex justify-end gap-3">
            <Button
              size="large"
              type="default"
              onClick={() => {
                reset();
                navigate("/profile");
              }}
              className="!bg-[#2c2f4a] !text-white !border !border-[#3c3f5a] w-full max-w-52"
            >
              Cancel
            </Button>
            <Button
              htmlType="submit"
              loading={isPending}
              className="h-15 px-4 rounded-xl font-medium !text-white !transition-all !duration-200 !ease-in-out !shadow-[0_4px_14px_0_rgba(0,118,255,0.39)] text-lg cursor-pointer !border-none !bg-[#4f46e5] hover:!shadow-lg w-full max-w-52"
              size="large"
            >
              Save Changes
            </Button>
          </div>
        </form>
      </FormProvider>
    </div>
  );
};

export default EditProfile;
