"use client";

import { useMemo, useState } from "react";
import Link from "next/link";
import { Check, Copy, Send, Share2, UserPlus } from "lucide-react";
import { Modal } from "./Modal";
import { Avatar } from "./Avatar";
import { ProfileSetup } from "./ProfileSetup";
import { useFriends } from "@/lib/friends";
import { useProfile } from "@/lib/profile";
import { buildLessonShareUrl } from "@/lib/share-links";
import { cn } from "@/lib/cn";

export function SendToFriend({
  slug,
  title,
  summary,
  className,
}: {
  slug: string;
  title: string;
  summary: string;
  className?: string;
}) {
  const [open, setOpen] = useState(false);
  const { profile } = useProfile();
  const { friends } = useFriends();

  return (
    <>
      <button
        type="button"
        onClick={() => setOpen(true)}
        className={cn(
          "inline-flex items-center gap-2 rounded-full bg-gradient-to-r from-pink-500 to-violet-500 px-4 py-2 text-sm font-semibold text-white shadow-lg shadow-pink-500/20 transition hover:from-pink-400 hover:to-violet-400",
          className,
        )}
      >
        <Send className="h-4 w-4" />
        Send to a friend
      </button>

      <Modal open={open} onClose={() => setOpen(false)} title="Send this lesson">
        {!profile ? (
          <ProfileSetup
            title="First, who's sending it?"
            subtitle="Your friend will see this name on the lesson."
            cta="Save and continue"
          />
        ) : (
          <SendToFriendBody
            slug={slug}
            title={title}
            summary={summary}
            friends={friends}
            profile={profile}
            onClose={() => setOpen(false)}
          />
        )}
      </Modal>
    </>
  );
}

function SendToFriendBody({
  slug,
  title,
  summary,
  friends,
  profile,
  onClose,
}: {
  slug: string;
  title: string;
  summary: string;
  friends: ReturnType<typeof useFriends>["friends"];
  profile: NonNullable<ReturnType<typeof useProfile>["profile"]>;
  onClose: () => void;
}) {
  const url = useMemo(() => {
    const origin = typeof window !== "undefined" ? window.location.origin : "";
    return buildLessonShareUrl({
      origin,
      slug,
      fromName: profile.name,
      fromAvatar: profile.avatar,
    });
  }, [slug, profile.name, profile.avatar]);

  return (
    <div className="flex flex-col gap-4">
      <div className="flex items-center gap-2 text-sm text-zinc-300">
        <Avatar emoji={profile.avatar} size="sm" />
        <span>
          Sending as <strong className="text-white">{profile.name}</strong>
        </span>
      </div>

      <div className="rounded-xl border border-white/10 bg-black/20 p-3">
        <p className="text-xs uppercase tracking-wider text-zinc-500">Lesson</p>
        <p className="mt-1 font-semibold text-white">{title}</p>
        <p className="mt-1 line-clamp-2 text-sm text-zinc-400">{summary}</p>
      </div>

      <CopyLinkRow url={url} />

      <NativeShareButton url={url} title={title} text={summary} />

      <div>
        <p className="mb-2 text-xs uppercase tracking-wider text-zinc-400">
          Your friends ({friends.length})
        </p>
        {friends.length === 0 ? (
          <Link
            href="/friends"
            onClick={onClose}
            className="flex items-center justify-center gap-2 rounded-xl border border-dashed border-white/15 bg-white/5 px-4 py-3 text-sm text-zinc-300 hover:border-white/30 hover:text-white"
          >
            <UserPlus className="h-4 w-4" />
            Add your first friend
          </Link>
        ) : (
          <ul className="flex flex-col gap-1.5">
            {friends.map((f) => (
              <li
                key={f.id}
                className="flex items-center justify-between rounded-xl border border-white/5 bg-white/[0.04] px-3 py-2"
              >
                <div className="flex min-w-0 items-center gap-3">
                  <Avatar emoji={f.avatar} size="sm" />
                  <span className="truncate text-sm text-white">{f.name}</span>
                </div>
                <FriendCopyButton url={url} />
              </li>
            ))}
          </ul>
        )}
      </div>
    </div>
  );
}

function CopyLinkRow({ url }: { url: string }) {
  const [copied, setCopied] = useState(false);
  const copy = async () => {
    try {
      await navigator.clipboard.writeText(url);
      setCopied(true);
      setTimeout(() => setCopied(false), 1500);
    } catch {
      /* ignore */
    }
  };
  return (
    <div className="flex items-stretch gap-2">
      <code className="flex-1 truncate rounded-xl border border-white/10 bg-black/30 px-3 py-2 text-xs text-zinc-300">
        {url}
      </code>
      <button
        type="button"
        onClick={copy}
        className="inline-flex items-center gap-1 rounded-xl border border-white/10 bg-white/10 px-3 text-sm font-medium text-white hover:bg-white/15"
      >
        {copied ? <Check className="h-4 w-4" /> : <Copy className="h-4 w-4" />}
        {copied ? "Copied" : "Copy"}
      </button>
    </div>
  );
}

function NativeShareButton({
  url,
  title,
  text,
}: {
  url: string;
  title: string;
  text: string;
}) {
  const supported =
    typeof navigator !== "undefined" && typeof navigator.share === "function";
  if (!supported) return null;
  return (
    <button
      type="button"
      onClick={async () => {
        try {
          await navigator.share({ url, title, text });
        } catch {
          /* user cancelled */
        }
      }}
      className="inline-flex items-center justify-center gap-2 rounded-xl border border-white/10 bg-white/5 px-4 py-2 text-sm font-medium text-white hover:bg-white/10"
    >
      <Share2 className="h-4 w-4" />
      Share via apps (DMs, TikTok, etc.)
    </button>
  );
}

function FriendCopyButton({ url }: { url: string }) {
  const [copied, setCopied] = useState(false);
  return (
    <button
      type="button"
      onClick={async () => {
        try {
          await navigator.clipboard.writeText(url);
          setCopied(true);
          setTimeout(() => setCopied(false), 1500);
        } catch {
          /* ignore */
        }
      }}
      className="inline-flex items-center gap-1 rounded-full bg-white/10 px-3 py-1 text-xs font-medium text-white hover:bg-white/20"
    >
      {copied ? <Check className="h-3 w-3" /> : <Copy className="h-3 w-3" />}
      {copied ? "Copied" : "Copy link"}
    </button>
  );
}
