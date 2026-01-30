import { create } from "zustand";

interface EmailSentState {
  isEmailSent: boolean;
  sentEmail: string; 
  setEmailSent: (value: boolean) => void;
  setSentEmail: (value: string) => void;
}

export const useEmailSentStore = create<EmailSentState>((set) => ({
  isEmailSent: false,
  setEmailSent: (value) => set({ isEmailSent: value }),
  sentEmail: "", // Initialize with an empty string
  setSentEmail: (value) => set({ sentEmail: value }),
}));
