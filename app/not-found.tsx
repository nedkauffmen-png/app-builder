import Link from "next/link";

export default function NotFound() {
  return (
    <div className="max-w-md mx-auto px-4 py-20 text-center space-y-4">
      <p className="text-6xl">🤷</p>
      <h2 className="text-2xl font-extrabold text-neutral-900">
        Page not found
      </h2>
      <p className="text-neutral-500 text-sm">
        That lesson might have moved, or it doesn&apos;t exist yet.
      </p>
      <div className="flex gap-3 justify-center pt-2">
        <Link
          href="/"
          className="rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white px-4 py-2.5 text-sm font-semibold transition-colors"
        >
          Back to home
        </Link>
        <Link
          href="/search"
          className="rounded-xl border border-neutral-200 bg-white hover:bg-neutral-50 text-neutral-700 px-4 py-2.5 text-sm font-semibold transition-colors"
        >
          Search lessons
        </Link>
      </div>
    </div>
  );
}
