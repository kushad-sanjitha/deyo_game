import React, { useState } from "react";
import { useCreateLetter, useGetLetters, useDeleteLetter } from "../api/query";
import { Input, Upload, Button, message } from "antd";
import {
  UploadOutlined,
  PlusOutlined,
  DeleteOutlined,
} from "@ant-design/icons";

const LettersSounds: React.FC = () => {
  const { data, isLoading, refetch } = useGetLetters();
  const createLetterMutation = useCreateLetter();
  const deleteLetter = useDeleteLetter();

  // Add Modal States
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [letter, setLetter] = useState("");
  const [audioFile, setAudioFile] = useState<File | null>(null);
  const [isSubmitting, setIsSubmitting] = useState(false);

  // Delete Confirm States
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [deletingId, setDeletingId] = useState<string | null>(null);

  // 🔹 Open Add Modal
  const handleOpenModal = () => setIsModalOpen(true);
  const handleCloseModal = () => {
    setIsModalOpen(false);
    setLetter("");
    setAudioFile(null);
  };

  // 🔹 Handle Add Submit
  const handleSubmit = async () => {
    if (!letter || !audioFile) {
      message.warning("Please fill all fields before submitting!");
      return;
    }

    const formData = new FormData();
    formData.append("letter", letter);
    formData.append("audioUrl", audioFile);

    try {
      setIsSubmitting(true);
      await createLetterMutation.mutateAsync(formData);
      message.success("Letter added successfully!");
      handleCloseModal();
      await refetch();
    } catch (error) {
      console.error(error);
      message.error("Failed to add letter. Please try again.");
    } finally {
      setIsSubmitting(false);
    }
  };

  // 🔹 Handle Delete Confirm
  const handleDelete = async () => {
    if (!deletingId) return;
    try {
      await deleteLetter.mutateAsync({ letterId: deletingId });
      message.success("Letter deleted successfully!");
      await refetch();
    } catch (err) {
      console.error("Failed to delete letter", err);
      message.error("Failed to delete letter. Please try again.");
    } finally {
      setDeletingId(null);
      setConfirmOpen(false);
    }
  };

  return (
    <div className="text-white">
      <h2 className="md:text-2xl text-xl font-semibold md:my-8 my-4">
        Letters & Sounds
      </h2>

      {/* Grid Layout */}
      <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
        {/* ➕ Add New Letter Card */}
        <div
          onClick={handleOpenModal}
          className="bg-[#1E2135] hover:bg-[#2a2e47] cursor-pointer transition p-4 rounded-lg shadow-md flex flex-col items-center justify-center min-h-[180px]"
        >
          <PlusOutlined className="text-3xl mb-2 text-blue-500" />
          <h3 className="text-lg font-semibold">Add New Letter</h3>
        </div>

        {/* 🧩 Letters */}
        {isLoading ? (
          <p>Loading...</p>
        ) : (
          // eslint-disable-next-line @typescript-eslint/no-explicit-any
          data?.data.map((item: any) => (
            <div
              key={item._id}
              className="relative bg-[#1E2135] p-4 rounded-lg shadow-md flex flex-col items-center"
            >
              {/* Delete Button (top-right corner) */}
              <button
                onClick={() => {
                  setDeletingId(item._id);
                  setConfirmOpen(true);
                }}
                className="absolute top-2 right-2 text-red-500 hover:text-red-400"
                title="Delete Letter"
              >
                <DeleteOutlined />
              </button>

              <div className="text-4xl font-bold mb-4">{item.letter}</div>
              <audio controls className="w-full">
                <source src={item.audioUrl} type="audio/mpeg" />
                Your browser does not support the audio element.
              </audio>
            </div>
          ))
        )}
      </div>

      {/* ✨ Add New Letter Modal */}
      {isModalOpen && (
        <div className="fixed inset-0 flex items-center justify-center bg-black/50 z-50">
          <div className="bg-[#242A43] rounded-xl shadow-lg p-6 w-[90%] max-w-md">
            <h3 className="text-lg font-semibold mb-4 text-white">
              Add New Letter
            </h3>

            <div className="flex flex-col gap-4 mt-4">
              <Input
                placeholder="Enter letter"
                value={letter}
                onChange={(e) => setLetter(e.target.value)}
                className="!bg-[#1E2235] !text-white !border-none !rounded-lg placeholder:text-gray-400"
              />

              <Upload
                beforeUpload={(file) => {
                  setAudioFile(file);
                  return false;
                }}
                maxCount={1}
                accept="audio/*"
                showUploadList={{
                  showRemoveIcon: true,
                  showPreviewIcon: false,
                }}
                onRemove={() => setAudioFile(null)}
              >
                <Button
                  icon={<UploadOutlined />}
                  className="!bg-[#1E2235] !text-white hover:!bg-[#2F3553]"
                >
                  {audioFile ? "Change Audio" : "Upload Audio"}
                </Button>
              </Upload>
            </div>

            <div className="flex justify-end gap-3 mt-6">
              <button
                onClick={handleCloseModal}
                className="px-4 py-2 rounded-lg bg-gray-600 hover:bg-gray-500 text-white cursor-pointer"
              >
                Cancel
              </button>
              <button
                onClick={handleSubmit}
                disabled={isSubmitting}
                className={`px-4 py-2 rounded-lg bg-blue-600 hover:bg-blue-500 text-white cursor-pointer ${
                  isSubmitting ? "opacity-70 cursor-not-allowed" : ""
                }`}
              >
                {isSubmitting ? "Saving..." : "Save"}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* 🗑️ Confirm Delete Popup */}
      {confirmOpen && (
        <div className="fixed inset-0 flex items-center justify-center bg-black/50 z-50">
          <div className="bg-[#242A43] rounded-xl shadow-lg p-6 w-[90%] max-w-md">
            <h3 className="text-lg font-semibold mb-4 text-white">
              Delete Letter
            </h3>
            <p className="text-gray-300 mb-6">
              Are you sure you want to delete this letter? This action cannot be
              undone.
            </p>
            <div className="flex justify-end gap-3">
              <button
                onClick={() => setConfirmOpen(false)}
                className="px-4 py-2 rounded-lg bg-gray-600 hover:bg-gray-500 text-white cursor-pointer"
              >
                Cancel
              </button>
              <button
                onClick={handleDelete}
                className="px-4 py-2 rounded-lg bg-red-600 hover:bg-red-500 text-white cursor-pointer"
              >
                Delete
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default LettersSounds;
