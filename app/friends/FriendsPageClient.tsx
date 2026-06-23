"use client";

import Link from "next/link";
import { useMemo, useState } from "react";
import { Check, Copy, Plus, Share2, Trash2, UserPlus } from "lucide-react";
import { Avatar } from "@/components/Avatar";
import { Modal } from "@/components/Modal";
import { ProfileSetup } from "@/components/ProfileSetup";
import { useFriends } from "@/lib/friends";
import { useProfile, AVATAR_OPTIONS } from "@/lib/profile";
import { buildInviteUrl } from "@/lib/share-links";
import { cn } from "@/lib/cn";

export function FriendsPageClient() {
  const { profile, hydrated: profileHydrated } = useProfile();
  const { friends, addFriend, removeFriend, hydrated: friendsHydrated } = useFriends();
  const [adding, setAdding] = useState(false);

  const inviteUrl = useMemo(() => {
    if (!profile) return null;
    const origin = typeof window !== "undefined" ? window.location.origin : "";
    return buildInviteUrl({
      origin,
      fromName: profile.name,
      fromAvatar: profile.avatar,
    });
  }, [profile]);

  if (!profileHydrated || !friendsHydrated) {
    return <div className="p-8 text-center text-zinc-400">Loading…</div>;
  }

  if (!profile) {
    return (
      <div className="px-4 py-8">
        <h1 className="text-2xl font-bold">Set up your profile first</h1>
        <p className="mt-1 text-zinc-300">
          So friends can see who&apos;s inviting them.
        </p>
        <div className="mt-6 rounded-2xl border border-white/10 bg-white/[0.04] p-5">
          <ProfileSetup cta="Save and continue" />
        </div>
      </div>
    );
  }

  return (
    <div className="px-4 py-6">
      <header className="mb-6">
        <h1 className="text-2xl font-bold tracking-tight">Friends</h1>
        <p className="mt-1 text-sm text-zinc-300">
          Add the people you want to send lessons to. Or send them your invite link.
        </p>
      </header>

      <section className="mb-8 rounded-2xl border border-white/10 bg-gradient-to-br from-pink-500/15 via-fuchsia-500/10 to-violet-500/15 p-5">
        <p className="text-xs uppercase tracking-wider text-pink-200">Your invite link</p>
        <p className="mt-1 text-sm text-zinc-200">
          Send this to anyone. They&apos;ll see you as <strong>{profile.name}</strong>.
        </p>
        {inviteUrl && <InviteRow url={inviteUrl} name={profile.name} />}
      </section>

      <section className="mb-4 flex items-center justify-between">
        <h2 className="text-sm font-medium uppercase tracking-wider text-zinc-400">
          Your friends ({friends.length})
        </h2>
        <button
          type="button"
          onClick={() => setAdding(true)}
          className="inline-flex items-center gap-1.5 rounded-full bg-pink-500 px-3 py-1.5 text-sm font-semibold text-white hover:bg-pink-400"
        >
          <Plus className="h-4 w-4" /> Add friend
        </button>
      </section>

      {friends.length === 0 ? (
        <button
          type="button"
          onClick={() => setAdding(true)}
          className="flex w-full items-center justify-center gap-2 rounded-2xl border border-dashed border-white/15 bg-white/[0.03] p-8 text-sm text-zinc-300 hover:border-white/30 hover:text-white"
        >
          <UserPlus className="h-4 w-4" />
          Add your first friend
        </button>
      ) : (
        <ul className="flex flex-col gap-2">
          {friends.map((f) => (
            <li
              key={f.id}
              className="flex items-center gap-3 rounded-xl border border-white/10 bg-white/[0.04] p-3"
            >
              <Avatar emoji={f.avatar} size="md" />
              <div className="min-w-0 flex-1">
                <p className="truncate font-medium text-white">{f.name}</p>
                <p className="text-xs text-zinc-500">added {fmtDate(f.addedAt)}</p>
              </div>
              <Link
                href="/"
                className="hidden rounded-full border border-white/10 px-3 py-1.5 text-xs text-zinc-200 hover:bg-white/10 sm:inline-flex"
              >
                Find lesson →
              </Link>
              <button
                type="button"
                aria-label={`Remove ${f.name}`}
                onClick={() => {
                  if (confirm(`Remove ${f.name}?`)) removeFriend(f.id);
                }}
                className="rounded-full p-2 text-zinc-400 hover:bg-white/10 hover:text-white"
              >
                <Trash2 className="h-4 w-4" />
              </button>
            </li>
          ))}
        </ul>
      )}

      <Modal open={adding} onClose={() => setAdding(false)} title="Add a friend">
        <AddFriendForm
          onAdd={(name, avatar) => {
            addFriend(name, avatar);
            setAdding(false);
          }}
        />
      </Modal>
    </div>
  );
}

function AddFriendForm({
  onAdd,
}: {
  onAdd: (name: string, avatar: string) => void;
}) {
  const [name, setName] = useState("");
  const [avatar, setAvatar] = useState<string>(AVATAR_OPTIONS[0]);
  return (
    <form
      onSubmit={(e) => {
        e.preventDefault();
        if (!name.trim()) return;
        onAdd(name, avatar);
      }}
      className="flex flex-col gap-4"
    >
      <div className="flex items-center gap-3">
        <Avatar emoji={avatar} size="xl" />
        <div className="flex-1">
          <label className="mb-1 block text-xs uppercase tracking-wider text-zinc-400">
            Their name
          </label>
          <input
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="e.g. Alex"
            maxLength={40}
            autoFocus
            className="w-full rounded-xl border border-white/10 bg-black/30 px-3 py-2 text-white placeholder:text-zinc-500 focus:border-pink-400/60 focus:outline-none"
          />
        </div>
      </div>
      <div>
        <label className="mb-2 block text-xs uppercase tracking-wider text-zinc-400">
          Avatar
        </label>
        <div className="grid grid-cols-8 gap-1.5">
          {AVATAR_OPTIONS.map((emoji) => (
            <button
              key={emoji}
              type="button"
              onClick={() => setAvatar(emoji)}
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
        className="mt-1 inline-flex items-center justify-center rounded-full bg-pink-500 px-5 py-2.5 text-sm font-semibold text-white hover:bg-pink-400 disabled:opacity-50"
      >
        Add friend
      </button>
    </form>
  );
}

function InviteRow({ url, name }: { url: string; name: string }) {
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
  const supportsShare =
    typeof navigator !== "undefined" && typeof navigator.share === "function";
  return (
    <div className="mt-3 flex flex-col gap-2">
      <code className="block truncate rounded-xl border border-white/10 bg-black/40 px-3 py-2 text-xs text-zinc-200">
        {url}
      </code>
      <div className="flex gap-2">
        <button
          type="button"
          onClick={copy}
          className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-xl bg-white/10 px-3 py-2 text-sm font-medium text-white hover:bg-white/15"
        >
          {copied ? <Check className="h-4 w-4" /> : <Copy className="h-4 w-4" />}
          {copied ? "Copied" : "Copy"}
        </button>
        {supportsShare && (
          <button
            type="button"
            onClick={async () => {
              try {
                await navigator.share({
                  url,
                  title: "Adulting",
                  text: `${name} invited you to Adulting.`,
                });
              } catch {
                /* user cancelled */
              }
            }}
            className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-xl bg-white/10 px-3 py-2 text-sm font-medium text-white hover:bg-white/15"
          >
            <Share2 className="h-4 w-4" /> Share
          </button>
        )}
      </div>
    </div>
  );
}

function fmtDate(iso: string) {
  return new Date(iso).toLocaleDateString();
}
