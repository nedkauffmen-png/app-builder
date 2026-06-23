"use client";

import { useState } from "react";
import { AVATAR_OPTIONS, createProfile, useProfile } from "@/lib/profile";
import { Avatar } from "./Avatar";
import { cn } from "@/lib/cn";

export function ProfileSetup({
  title = "Set up your profile",
  subtitle = "Used only on this device. We don't have accounts yet.",
  cta = "Save",
  onSaved,
  defaultName,
}: {
  title?: string;
  subtitle?: string;
  cta?: string;
  onSaved?: () => void;
  defaultName?: string;
}) {
  const { profile, setProfile } = useProfile();
  const [name, setName] = useState(defaultName ?? profile?.name ?? "");
  const [avatar, setAvatar] = useState<string>(profile?.avatar ?? AVATAR_OPTIONS[0]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!name.trim()) return;
    setProfile(createProfile(name, avatar));
    onSaved?.();
  };

  return (
    <form onSubmit={handleSubmit} className="flex flex-col gap-4">
      <div>
        <h2 className="text-lg font-semibold text-white">{title}</h2>
        <p className="mt-1 text-sm text-zinc-400">{subtitle}</p>
      </div>

      <div className="flex items-center gap-3">
        <Avatar emoji={avatar} size="xl" />
        <div className="flex-1">
          <label className="mb-1 block text-xs uppercase tracking-wider text-zinc-400">
            Your name
          </label>
          <input
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="What should friends call you?"
            maxLength={40}
            autoFocus
            className="w-full rounded-xl border border-white/10 bg-black/30 px-3 py-2 text-white placeholder:text-zinc-500 focus:border-pink-400/60 focus:outline-none"
          />
        </div>
      </div>

      <div>
        <label className="mb-2 block text-xs uppercase tracking-wider text-zinc-400">
          Pick an avatar
        </label>
        <div className="grid grid-cols-8 gap-1.5">
          {AVATAR_OPTIONS.map((emoji) => (
            <button
              key={emoji}
              type="button"
              onClick={() => setAvatar(emoji)}
              aria-label={`Choose ${emoji}`}
              className={cn(
                "grid h-10 place-items-center rounded-lg border text-xl transition",
                avatar === emoji
                  ? "border-pink-400 bg-pink-400/15"
                  : "border-white/10 bg-white/5 hover:border-white/30",
              )}
            >
              {emoji}
            </button>
          ))}
        </div>
      </div>

      <button
        type="submit"
        disabled={!name.trim()}
        className="mt-2 inline-flex items-center justify-center rounded-full bg-pink-500 px-5 py-2.5 text-sm font-semibold text-white shadow-lg shadow-pink-500/20 transition hover:bg-pink-400 disabled:cursor-not-allowed disabled:opacity-50"
      >
        {cta}
      </button>
    </form>
  );
}
