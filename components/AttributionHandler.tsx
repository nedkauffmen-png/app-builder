"use client";

import { useEffect, useState } from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { X } from "lucide-react";
import { Avatar } from "./Avatar";
import { Modal } from "./Modal";
import { ProfileSetup } from "./ProfileSetup";
import { useFriends } from "@/lib/friends";
import { useProfile } from "@/lib/profile";
import { useReceived } from "@/lib/library";
import { decodeAttribution } from "@/lib/share-links";

/**
 * Reads ?from= and ?invite= from the URL and:
 *   - shows a "Sam sent you this" banner on lesson pages
 *   - records the share in the local "received from friends" list
 *   - for invites, prompts the new user to set a profile, then auto-adds
 *     the inviter as their first friend
 *
 * Renders globally inside the root layout. Strips the params from the URL
 * after handling so a later refresh doesn't re-trigger anything.
 */
export function AttributionHandler() {
  const params = useSearchParams();
  const router = useRouter();
  const pathname = usePathname();

  const fromToken = params.get("from");
  const inviteToken = params.get("invite");

  const { profile, hydrated: profileHydrated } = useProfile();
  const { addFriend, hydrated: friendsHydrated } = useFriends();
  const { add: recordReceived, hydrated: receivedHydrated } = useReceived();

  const [banner, setBanner] = useState<{
    fromName: string;
    fromAvatar: string;
  } | null>(null);
  const [inviteModal, setInviteModal] = useState<{
    fromName: string;
    fromAvatar: string;
  } | null>(null);

  const ready = profileHydrated && friendsHydrated && receivedHydrated;

  // Handle ?from=
  useEffect(() => {
    if (!ready || !fromToken) return;
    const decoded = decodeAttribution(fromToken);
    if (!decoded) {
      stripParam("from");
      return;
    }
    setBanner({ fromName: decoded.n, fromAvatar: decoded.a });
    const slug = pathname?.startsWith("/lesson/")
      ? pathname.split("/lesson/")[1]?.split("/")[0]
      : null;
    if (slug) {
      recordReceived({
        slug,
        fromName: decoded.n,
        fromAvatar: decoded.a,
        at: new Date().toISOString(),
      });
    }
    stripParam("from");
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [ready, fromToken]);

  // Handle ?invite=
  useEffect(() => {
    if (!ready || !inviteToken) return;
    const decoded = decodeAttribution(inviteToken);
    if (!decoded) {
      stripParam("invite");
      return;
    }

    if (profile) {
      addFriend(decoded.n, decoded.a);
      setBanner({ fromName: decoded.n, fromAvatar: decoded.a });
      stripParam("invite");
    } else {
      setInviteModal({ fromName: decoded.n, fromAvatar: decoded.a });
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [ready, inviteToken, profile]);

  function stripParam(name: string) {
    if (typeof window === "undefined") return;
    const url = new URL(window.location.href);
    url.searchParams.delete(name);
    router.replace(url.pathname + (url.search ? url.search : "") + url.hash, {
      scroll: false,
    });
  }

  return (
    <>
      {banner && (
        <div className="border-b border-pink-400/20 bg-gradient-to-r from-pink-500/15 via-fuchsia-500/10 to-violet-500/15 px-4 py-2.5">
          <div className="mx-auto flex max-w-screen-md items-center gap-3">
            <Avatar emoji={banner.fromAvatar} size="sm" />
            <p className="flex-1 text-sm text-zinc-100">
              <strong className="text-white">{banner.fromName}</strong> sent you this.
            </p>
            <button
              type="button"
              aria-label="Dismiss"
              onClick={() => setBanner(null)}
              className="rounded-full p-1 text-zinc-300 hover:bg-white/10 hover:text-white"
            >
              <X className="h-4 w-4" />
            </button>
          </div>
        </div>
      )}

      <Modal
        open={!!inviteModal}
        onClose={() => {
          setInviteModal(null);
          stripParam("invite");
        }}
        title={inviteModal ? `${inviteModal.fromName} invited you` : ""}
      >
        {inviteModal && (
          <div className="flex flex-col gap-4">
            <div className="flex items-center gap-3 rounded-xl border border-white/10 bg-white/5 p-3">
              <Avatar emoji={inviteModal.fromAvatar} size="lg" />
              <div>
                <p className="text-sm text-zinc-300">From</p>
                <p className="text-base font-semibold text-white">{inviteModal.fromName}</p>
              </div>
            </div>
            <ProfileSetup
              title="Set up your profile to accept"
              subtitle={`We'll add ${inviteModal.fromName} as your first friend.`}
              cta="Accept invite"
              onSaved={() => {
                addFriend(inviteModal.fromName, inviteModal.fromAvatar);
                setBanner({
                  fromName: inviteModal.fromName,
                  fromAvatar: inviteModal.fromAvatar,
                });
                setInviteModal(null);
                stripParam("invite");
              }}
            />
          </div>
        )}
      </Modal>
    </>
  );
}
