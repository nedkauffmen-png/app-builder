import Link from "next/link";

export default function NotFound() {
  return (
    <div className="px-4 py-16 text-center">
      <p className="text-5xl" aria-hidden>
        🤷
      </p>
      <h1 className="mt-4 text-2xl font-semibold">We couldn&apos;t find that.</h1>
      <p className="mt-2 text-zinc-400">
        The lesson may have moved or never existed.
      </p>
      <Link
        href="/"
        className="mt-6 inline-flex rounded-full bg-pink-500 px-5 py-2.5 text-sm font-semibold text-white hover:bg-pink-400"
      >
        Back to lessons
      </Link>
    </div>
  );
}
