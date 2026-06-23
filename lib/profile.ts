"use client";

import { useLocalState } from "./storage";

export const AVATAR_OPTIONS = [
  "🦊", "🐼", "🐧", "🦄", "🐙", "🐝", "🐯", "🦁",
  "🐸", "🐶", "🐱", "🦉", "🦋", "🐢", "🐳", "🦕",
] as const;

export type Profile = {
  name: string;
  avatar: string;
  createdAt: string;
};

const KEY = "adulting:profile:v1";

export function useProfile() {
  const [profile, setProfile, hydrated] = useLocalState<Profile | null>(KEY, null);
  return { profile, setProfile, hydrated };
}

export function createProfile(name: string, avatar: string): Profile {
  return {
    name: name.trim().slice(0, 40) || "Friend",
    avatar: avatar || AVATAR_OPTIONS[0],
    createdAt: new Date().toISOString(),
  };
}
