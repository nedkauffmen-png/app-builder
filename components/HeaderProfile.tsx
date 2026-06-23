"use client";

import Link from "next/link";
import { User } from "lucide-react";
import { Avatar } from "./Avatar";
import { useProfile } from "@/lib/profile";

export function HeaderProfile() {
  const { profile, hydrated } = useProfile();

  if (!hydrated) {
    return <span className="h-7 w-7 rounded-full bg-white/5" aria-hidden />;
  }

  if (!profile) {
    return (
      <Link
        href="/me"
        className="inline-flex items-center gap-1.5 rounded-full border border-white/10 bg-white/5 px-3 py-1.5 text-xs font-medium text-zinc-200 hover:bg-white/10"
      >
        <User className="h-3.5 w-3.5" />
        Sign in
      </Link>
    );
  }

  return (
    <Link
      href="/me"
      aria-label="Your profile"
      className="inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/5 px-1 py-1 pr-3 text-sm text-zinc-100 hover:bg-white/10"
    >
      <Avatar emoji={profile.avatar} size="sm" />
      <span className="hidden max-w-[12ch] truncate font-medium sm:inline">
        {profile.name}
      </span>
    </Link>
  );
}
