/**
 * Tiny URL-safe payload encoder for friend attribution.
 *
 * We encode `{ n: name, a: avatar }` as URL-safe base64 in a single query
 * param so a shared link survives DMs, Stories, and TikTok bios.
 *
 * Not authenticated — anyone can craft one. That's fine: it's a name on a
 * banner, not auth. When we move to Supabase, swap this for signed tokens.
 */

export type AttributionPayload = {
  n: string; // sender display name
  a: string; // sender avatar emoji
};

function toBase64Url(s: string): string {
  if (typeof window === "undefined") {
    return Buffer.from(s, "utf8")
      .toString("base64")
      .replace(/\+/g, "-")
      .replace(/\//g, "_")
      .replace(/=+$/, "");
  }
  const bytes = new TextEncoder().encode(s);
  let binary = "";
  for (const b of bytes) binary += String.fromCharCode(b);
  return window
    .btoa(binary)
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/, "");
}

function fromBase64Url(s: string): string {
  const padded = s.replace(/-/g, "+").replace(/_/g, "/") + "===".slice((s.length + 3) % 4);
  if (typeof window === "undefined") {
    return Buffer.from(padded, "base64").toString("utf8");
  }
  const binary = window.atob(padded);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return new TextDecoder().decode(bytes);
}

export function encodeAttribution(name: string, avatar: string): string {
  const payload: AttributionPayload = {
    n: name.slice(0, 40),
    a: avatar.slice(0, 8),
  };
  return toBase64Url(JSON.stringify(payload));
}

export function decodeAttribution(token: string): AttributionPayload | null {
  try {
    const parsed = JSON.parse(fromBase64Url(token));
    if (
      parsed &&
      typeof parsed === "object" &&
      typeof parsed.n === "string" &&
      typeof parsed.a === "string"
    ) {
      return { n: parsed.n.slice(0, 40), a: parsed.a.slice(0, 8) };
    }
    return null;
  } catch {
    return null;
  }
}

/** Build a "Sam sent you this lesson" URL. */
export function buildLessonShareUrl(opts: {
  origin: string;
  slug: string;
  fromName: string;
  fromAvatar: string;
}): string {
  const token = encodeAttribution(opts.fromName, opts.fromAvatar);
  return `${opts.origin}/lesson/${opts.slug}?from=${token}`;
}

/** Build a "Sam invited you to Adulting" URL. */
export function buildInviteUrl(opts: {
  origin: string;
  fromName: string;
  fromAvatar: string;
}): string {
  const token = encodeAttribution(opts.fromName, opts.fromAvatar);
  return `${opts.origin}/?invite=${token}`;
}
