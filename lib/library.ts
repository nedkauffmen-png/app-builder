"use client";

import { useCallback } from "react";
import { useLocalState } from "./storage";

const BOOKMARKS_KEY = "adulting:bookmarks:v1";
const COMPLETED_KEY = "adulting:completed:v1";
const RECEIVED_KEY = "adulting:received:v1";

export type ReceivedLesson = {
  slug: string;
  fromName: string;
  fromAvatar: string;
  at: string;
};

export function useBookmarks() {
  const [slugs, set, hydrated] = useLocalState<string[]>(BOOKMARKS_KEY, []);
  const has = useCallback((slug: string) => slugs.includes(slug), [slugs]);
  const toggle = useCallback(
    (slug: string) =>
      set((prev) => (prev.includes(slug) ? prev.filter((s) => s !== slug) : [slug, ...prev])),
    [set],
  );
  return { bookmarks: slugs, has, toggle, hydrated };
}

export function useCompleted() {
  const [slugs, set, hydrated] = useLocalState<string[]>(COMPLETED_KEY, []);
  const has = useCallback((slug: string) => slugs.includes(slug), [slugs]);
  const markComplete = useCallback(
    (slug: string) =>
      set((prev) => (prev.includes(slug) ? prev : [slug, ...prev])),
    [set],
  );
  const clear = useCallback((slug: string) => set((prev) => prev.filter((s) => s !== slug)), [set]);
  return { completed: slugs, has, markComplete, clear, hydrated };
}

export function useReceived() {
  const [list, set, hydrated] = useLocalState<ReceivedLesson[]>(RECEIVED_KEY, []);

  const add = useCallback(
    (entry: ReceivedLesson) => {
      set((prev) => {
        const filtered = prev.filter(
          (e) => !(e.slug === entry.slug && e.fromName === entry.fromName),
        );
        return [entry, ...filtered].slice(0, 50);
      });
    },
    [set],
  );

  const remove = useCallback(
    (slug: string, fromName: string) =>
      set((prev) => prev.filter((e) => !(e.slug === slug && e.fromName === fromName))),
    [set],
  );

  return { received: list, add, remove, hydrated };
}
