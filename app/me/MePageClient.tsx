"use client";

import Link from "next/link";
import { LogOut, Pencil, Trash2, Users } from "lucide-react";
import { useMemo, useState } from "react";
import { Avatar } from "@/components/Avatar";
import { LessonCard } from "@/components/LessonCard";
import { Modal } from "@/components/Modal";
import { ProfileSetup } from "@/components/ProfileSetup";
import { useProfile } from "@/lib/profile";
import { useBookmarks, useCompleted, useReceived } from "@/lib/library";
import type { Lesson } from "@/lib/lessons-shared";

export function MePageClient({ lessons }: { lessons: Lesson[] }) {
  const { profile, setProfile, hydrated } = useProfile();
  const [editing, setEditing] = useState(false);
  const { bookmarks } = useBookmarks();
  const { completed } = useCompleted();
  const { received, remove: removeReceived } = useReceived();

  const lessonBySlug = useMemo(() => new Map(lessons.map((l) => [l.slug, l])), [lessons]);
  const bookmarkLessons = bookmarks.map((s) => lessonBySlug.get(s)).filter(Boolean) as Lesson[];
  const completedLessons = completed.map((s) => lessonBySlug.get(s)).filter(Boolean) as Lesson[];

  if (!hydrated) {
    return <div className="p-8 text-center text-zinc-400">Loading…</div>;
  }

  if (!profile) {
    return (
      <div className="px-4 py-8">
        <h1 className="text-2xl font-bold tracking-tight">Set up your profile</h1>
        <p className="mt-1 text-zinc-300">
          So friends know who sent them that lesson.
        </p>
        <div className="mt-6 rounded-2xl border border-white/10 bg-white/[0.04] p-5">
          <ProfileSetup
            title="Pick a name and an avatar"
            subtitle="Stored on this device only. No accounts yet."
            cta="Save profile"
          />
        </div>
      </div>
    );
  }

  return (
    <div className="px-4 py-6">
      <section className="mb-8 flex items-center gap-4 rounded-2xl border border-white/10 bg-gradient-to-br from-white/[0.08] to-white/[0.02] p-5">
        <Avatar emoji={profile.avatar} size="xl" />
        <div className="min-w-0 flex-1">
          <p className="text-xs uppercase tracking-wider text-zinc-400">Hello</p>
          <h1 className="truncate text-2xl font-bold text-white">{profile.name}</h1>
          <p className="mt-1 text-xs text-zinc-400">
            {bookmarkLessons.length} saved · {completedLessons.length} done · {received.length} from friends
          </p>
        </div>
        <div className="flex flex-col gap-2">
          <button
            type="button"
            onClick={() => setEditing(true)}
            className="inline-flex items-center gap-1 rounded-full border border-white/10 bg-white/5 px-3 py-1.5 text-xs text-white hover:bg-white/10"
          >
            <Pencil className="h-3.5 w-3.5" /> Edit
          </button>
          <button
            type="button"
            onClick={() => {
              if (confirm("Sign out and forget this profile on this device?")) {
                setProfile(null);
              }
            }}
            className="inline-flex items-center gap-1 rounded-full border border-white/10 bg-white/5 px-3 py-1.5 text-xs text-zinc-300 hover:bg-white/10"
          >
            <LogOut className="h-3.5 w-3.5" /> Sign out
          </button>
        </div>
      </section>

      <Link
        href="/friends"
        className="mb-8 flex items-center justify-between rounded-2xl border border-white/10 bg-white/[0.03] p-4 transition hover:border-white/20 hover:bg-white/[0.06]"
      >
        <div className="flex items-center gap-3">
          <span className="grid h-10 w-10 place-items-center rounded-full bg-violet-400/15 text-violet-200">
            <Users className="h-5 w-5" />
          </span>
          <div>
            <p className="font-semibold text-white">Friends</p>
            <p className="text-xs text-zinc-400">Manage friends + copy invite link</p>
          </div>
        </div>
        <span className="text-zinc-400">→</span>
      </Link>

      <Section
        title="From your friends"
        subtitle="Lessons people sent you, in order received."
        empty="Nothing yet. Lessons your friends share with you will appear here."
      >
        {received.length > 0 && (
          <ul className="flex flex-col gap-2">
            {received.map((r) => {
              const lesson = lessonBySlug.get(r.slug);
              if (!lesson) return null;
              return (
                <li
                  key={`${r.slug}-${r.fromName}-${r.at}`}
                  className="flex items-center gap-3 rounded-xl border border-white/10 bg-white/[0.04] p-3"
                >
                  <Avatar emoji={r.fromAvatar} size="md" />
                  <div className="min-w-0 flex-1">
                    <p className="text-xs text-zinc-400">
                      <strong className="text-zinc-200">{r.fromName}</strong> ·{" "}
                      {timeAgo(r.at)}
                    </p>
                    <Link
                      href={`/lesson/${lesson.slug}`}
                      className="block truncate font-medium text-white hover:text-pink-200"
                    >
                      {lesson.title}
                    </Link>
                  </div>
                  <button
                    type="button"
                    aria-label="Dismiss"
                    onClick={() => removeReceived(r.slug, r.fromName)}
                    className="rounded-full p-2 text-zinc-400 hover:bg-white/10 hover:text-white"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </li>
              );
            })}
          </ul>
        )}
      </Section>

      <Section
        title="Saved"
        subtitle="Bookmark lessons to come back to."
        empty="Nothing saved yet. Hit the Save button on any lesson."
      >
        {bookmarkLessons.length > 0 && (
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            {bookmarkLessons.map((l) => (
              <LessonCard key={l.slug} lesson={l} />
            ))}
          </div>
        )}
      </Section>

      <Section
        title="Completed"
        subtitle="Lessons you've finished start-to-end."
        empty="Finish a lesson by swiping through every card."
      >
        {completedLessons.length > 0 && (
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            {completedLessons.map((l) => (
              <LessonCard key={l.slug} lesson={l} variant="compact" />
            ))}
          </div>
        )}
      </Section>

      <Modal open={editing} onClose={() => setEditing(false)} title="Edit profile">
        <ProfileSetup
          title="Update your name or avatar"
          subtitle="Changes apply to future shares and invites."
          cta="Save"
          onSaved={() => setEditing(false)}
        />
      </Modal>
    </div>
  );
}

function Section({
  title,
  subtitle,
  empty,
  children,
}: {
  title: string;
  subtitle?: string;
  empty: string;
  children?: React.ReactNode;
}) {
  return (
    <section className="mb-8">
      <header className="mb-3">
        <h2 className="text-base font-semibold text-white">{title}</h2>
        {subtitle && <p className="text-xs text-zinc-400">{subtitle}</p>}
      </header>
      {children ? (
        children
      ) : (
        <p className="rounded-xl border border-dashed border-white/10 bg-white/[0.02] px-4 py-6 text-sm text-zinc-400">
          {empty}
        </p>
      )}
    </section>
  );
}

function timeAgo(iso: string): string {
  const then = new Date(iso).getTime();
  const diff = Date.now() - then;
  const min = Math.floor(diff / 60000);
  if (min < 1) return "just now";
  if (min < 60) return `${min}m ago`;
  const hr = Math.floor(min / 60);
  if (hr < 24) return `${hr}h ago`;
  const d = Math.floor(hr / 24);
  if (d < 30) return `${d}d ago`;
  return new Date(iso).toLocaleDateString();
}
