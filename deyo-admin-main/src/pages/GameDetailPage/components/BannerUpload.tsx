import React, { useEffect, useState } from "react";
import { PlusOutlined } from "@ant-design/icons";
import { Upload, Image } from "antd";
import type { UploadFile, UploadProps } from "antd";
import { RcFile } from "antd/es/upload";

interface BannerUploadProps {
  value?: File | string; // Can be a File object or image URL
  onChange?: (image: File | null) => void;
}

const BannerUpload: React.FC<BannerUploadProps> = ({ value, onChange }) => {
  const [fileList, setFileList] = useState<UploadFile[]>([]);
  const [previewOpen, setPreviewOpen] = useState(false);
  const [previewImage, setPreviewImage] = useState<string>("");

  // Get base64 preview for file (only for preview purpose, not submission)
  const getBase64 = (file: File): Promise<string> =>
    new Promise((resolve, reject) => {
      const reader = new FileReader();
      reader.readAsDataURL(file);
      reader.onload = () => resolve(reader.result as string);
      reader.onerror = reject;
    });

  const handlePreview = async (file: UploadFile) => {
    if (!file.url && !file.preview) {
      file.preview = await getBase64(file.originFileObj as File);
    }
    setPreviewImage(file.url || (file.preview as string));
    setPreviewOpen(true);
  };

  const handleChange: UploadProps["onChange"] = async ({ fileList }) => {
    const newFile = fileList.slice(-1)[0]; // Keep only the latest one
    setFileList(newFile ? [newFile] : []);
    onChange?.(newFile?.originFileObj || null);
  };

  useEffect(() => {
    if (typeof value === "string") {
      setFileList([
        {
          uid: "-1",
          name: "banner.png",
          status: "done",
          url: value,
        },
      ]);
    } else if (value instanceof File) {
      getBase64(value).then((base64) => {
        setFileList([
          {
            uid: "-1",
            name: value.name,
            status: "done",
            originFileObj: {
              ...value,
              uid: "-1",
              lastModifiedDate: value.lastModified ? new Date(value.lastModified) : undefined,
            } as RcFile,
            url: base64,
          },
        ]);
      });
    } else {
      setFileList([]);
    }
  }, [value]);

  return (
    <>
      <Upload
        listType="picture-card"
        showUploadList={{ showRemoveIcon: true }}
        fileList={fileList}
        onPreview={handlePreview}
        onChange={handleChange}
        accept="image/*"
        maxCount={1}
        beforeUpload={() => false} // prevent automatic upload
      >
     
          <div className="text-white w-full">
            <PlusOutlined />
            <div style={{ marginTop: 8 }}>Upload</div>
          </div>
      </Upload>

      <Image
        wrapperStyle={{ display: "none" }}
        preview={{
          visible: previewOpen,
          onVisibleChange: (visible) => setPreviewOpen(visible),
          afterOpenChange: (visible) => !visible && setPreviewImage(""),
        }}
        src={previewImage}
      />
    </>
  );
};

export default BannerUpload;
