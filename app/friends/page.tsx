import type { Metadata } from "next";
import { FriendsPageClient } from "./FriendsPageClient";

export const metadata: Metadata = {
  title: "Friends",
  description: "Add friends and share lessons with them.",
  robots: { index: false, follow: false },
};

export default function FriendsPage() {
  return <FriendsPageClient />;
}
