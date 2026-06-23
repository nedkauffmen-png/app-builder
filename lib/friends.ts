"use client";

import { useCallback } from "react";
import { useLocalState } from "./storage";

export type Friend = {
  id: string;
  name: string;
  avatar: string;
  addedAt: string;
};

const KEY = "adulting:friends:v1";

function newId() {
  return `f_${Math.random().toString(36).slice(2, 10)}`;
}

export function useFriends() {
  const [friends, setFriends, hydrated] = useLocalState<Friend[]>(KEY, []);

  const addFriend = useCallback(
    (name: string, avatar: string) => {
      const friend: Friend = {
        id: newId(),
        name: name.trim().slice(0, 40) || "Friend",
        avatar: avatar || "🙂",
        addedAt: new Date().toISOString(),
      };
      setFriends((prev) => {
        if (prev.some((f) => f.name.toLowerCase() === friend.name.toLowerCase())) {
          return prev;
        }
        return [friend, ...prev];
      });
      return friend;
    },
    [setFriends],
  );

  const removeFriend = useCallback(
    (id: string) => {
      setFriends((prev) => prev.filter((f) => f.id !== id));
    },
    [setFriends],
  );

  return { friends, addFriend, removeFriend, hydrated };
}
