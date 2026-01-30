import React, { useEffect, useState } from "react";
import {
  Drawer,
  Button,
  Tooltip,
  InputNumber as AntdInputNumber,
  Grid,
} from "antd";
import { InfoCircleOutlined } from "@ant-design/icons";
import { useForm, FormProvider, Controller } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { LevelData } from "./types";
import BannerUpload from "./BannerUpload";
import GameCanvas from "./GameCanvas";
import { useCreateLevel, useUpdateLevel } from "../api/query";
import { EditLevelFormType, EditLevelSchema } from "./levelSchema";

const { useBreakpoint } = Grid;

interface Props {
  open: boolean;
  level: LevelData;
  onClose: () => void;
}

const EditLevelDrawer: React.FC<Props> = ({ open, level, onClose }) => {
  const screens = useBreakpoint();
  const isMobile = !screens.md;

  const [previewImage, setPreviewImage] = useState(
    level.config.backgroundImage
  );
  const updateLevelMutation = useUpdateLevel();
  const createLevelMutation = useCreateLevel();
  const [imageFile, setImageFile] = useState<File | null>(null);

  const submitBtnRef = React.useRef<HTMLButtonElement>(null);

  const methods = useForm<EditLevelFormType>({
    resolver: zodResolver(EditLevelSchema),
    defaultValues: level.config,
     mode: "onChange",
  });

  const { control, setValue, handleSubmit, reset, watch, formState } = methods;
  const { isValid } = formState;

  const hasImage = !!(previewImage || imageFile);



  useEffect(() => {
    if (level) {
      reset(level.config);
      setPreviewImage(level.config.backgroundImage);
    }
  }, [level, reset]);

  const loading =
    updateLevelMutation.status === "pending" ||
    createLevelMutation.status === "pending";
  // const isCreating = createLevelMutation.status === "pending";
  const actionLabel = level._id === "new" ? "Create" : "Save";
  const loadingLabel = level._id === "new" ? "Creating..." : "Saving...";

  const onSubmit = (data: EditLevelFormType) => {
    const formData = new FormData();
    // formData.append("levelId", level._id);
    if (level.game) {
      const gameId =
        // eslint-disable-next-line @typescript-eslint/no-explicit-any
        typeof level.game === "string" ? level.game : (level.game as any)?._id;
      if (gameId) {
        formData.append("gameId", gameId);
        formData.append("level", String(level.level));
      }
    } else {
      if (level._id && level._id !== "new") {
        formData.append("levelId", level._id);
      }
    }

    formData.append("totalRounds", String(data.totalRounds));
    formData.append("gridSize", String(data.gridSize));
    formData.append("timeLimit", String(data.timeLimit));
    // formData.append("relisteningAllowed", String(data.relisteningAllowed));
    formData.append("score", String(data.score));

    if (imageFile) {
      formData.append("backgroundImage", imageFile);
    }

    if (level.game) {
      createLevelMutation.mutate(formData, {
        onSuccess: () => {
          onClose();
        },
      });
      return;
    }

    updateLevelMutation.mutate(formData, {
      onSuccess: () => {
        onClose();
      },
    });
  };

  const handleImageChange = (file: File | null) => {
    if (!file) return;
    setValue("backgroundImage", file);
    setImageFile(file);
    setPreviewImage(URL.createObjectURL(file));
  };

  return (
    <Drawer
      title={<span className="text-white text-xl">Level {level.level}</span>}
      open={open}
      onClose={loading ? undefined : onClose}
      placement={isMobile ? "bottom" : "right"}
      height={isMobile ? "90vh" : undefined}
      width={isMobile ? "100%" : 600}
      className="dark-modal !bg-[#242A43] max-md:rounded-t-2xl md:rounded-l-2xl"
      closable={!loading}
      footer={
        <div className="mb-4 flex justify-end gap-3">
          <Button
            size="large"
            onClick={onClose}
            disabled={loading}
            className="bg-[#2c2f4a] text-white border-none w-full"
          >
            Cancel
          </Button>
          <Button
            onClick={() => submitBtnRef.current?.click()}
            htmlType="submit"
            loading={loading}
            disabled={loading || !isValid || !hasImage} // 👈 condition here
            className="h-15 px-4 rounded-xl font-medium !text-white !transition-all 
              !duration-200 !ease-in-out !shadow-[0_4px_14px_0_rgba(0,118,255,0.39)] 
              text-lg cursor-pointer !border-none !bg-[#4f46e5] hover:!shadow-lg w-full"
            size="large"
          >
            {loading ? loadingLabel : actionLabel}
          </Button>

        </div>
      }
    >
      <FormProvider {...methods}>
        <form onSubmit={handleSubmit(onSubmit)}>
          <div
            className={`grid grid-cols-1 md:grid-cols-1 gap-6 ${
              loading ? "pointer-events-none opacity-80" : ""
            }`}
          >
            <div className="w-full">
              <GameCanvas
                config={{
                  ...watch(),
                  backgroundImage: previewImage,
                }}
              />
            </div>

            <div className="text-white w-full space-y-4">
              <div>
                <label className="block mb-2 font-medium md:text-sm text-xs whitespace-nowrap">
                  Background Image
                  <Tooltip title="Upload an image to be used as the background for this level.">
                    <InfoCircleOutlined className="ml-2 text-white" />
                  </Tooltip>
                </label>
                <BannerUpload
                  value={watch("backgroundImage")}
                  onChange={handleImageChange}
                />
              </div>

              <div className="grid grid-cols-2 gap-6">
                {[
                  {
                    name: "totalRounds",
                    label: "Total Rounds",
                    tooltip:
                      "The total number of rounds in the game. Each round represents a new challenge for the player.",
                    min: 1,
                  },
                  {
                    name: "gridSize",
                    label: "Grid Size (Letters Count)",
                    tooltip:
                      "The number of letters (or tiles) displayed on the grid. This determines the size of the grid for each round.",
                    min: 1,
                  },
                  {
                    name: "timeLimit",
                    label: "Time Limit (Seconds)",
                    tooltip:
                      "The maximum time (in seconds) allowed for the player to complete each round. A countdown timer will be visible to the player.",
                    min: 1,
                  },
                  // {
                  //   name: "relisteningAllowed",
                  //   label: "Relistening Allowed",
                  //   tooltip:
                  //     "The number of times the player is allowed to relisten to the audio or instructions during a round. Relistening helps the player understand the challenge better.",
                  //   min: 0,
                  // },
                  {
                    name: "score",
                    label: "Score per Round",
                    tooltip:
                      "The score awarded for completing a round. The player earns this score after successfully completing the round's challenge.",
                    min: 0,
                  },
                ].map((field) => (
                  <div key={field.name}>
                    <label className="block mb-2 font-medium md:text-sm text-xs whitespace-nowrap">
                      {field.label}
                      <Tooltip title={field.tooltip}>
                        <InfoCircleOutlined className="ml-2 text-white" />
                      </Tooltip>
                    </label>
                    <Controller
                      name={field.name as keyof EditLevelFormType}
                      control={control}
                      render={({ field: controllerField }) => (
                        <AntdInputNumber
                          {...controllerField}
                          size="large"
                          min={field.min}
                          className="custom-input !w-full !bg-white/6 !text-white"
                          disabled={loading}
                        />
                      )}
                    />
                  </div>
                ))}
              </div>
            </div>
          </div>

          <div className="mt-8 flex justify-end gap-3 bottom-0">
            <button
              type="submit"
              ref={submitBtnRef}
              style={{ display: "none" }}
            ></button>
          </div>
        </form>
      </FormProvider>
    </Drawer>
  );
};

export default EditLevelDrawer;
