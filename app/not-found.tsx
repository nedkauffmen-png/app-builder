import Link from "next/link";

export default function NotFound() {
  return (
    <div className="container-app py-20 text-center">
      <p className="text-6xl">🤷</p>
      <h1 className="mt-4 text-2xl font-bold">Nothing here yet.</h1>
      <p className="mt-2 text-ink/70">
        That lesson doesn&apos;t exist (yet). Try the homepage.
      </p>
      <Link
        href="/"
        className="mt-6 inline-block rounded-full bg-ink px-5 py-2 text-sm font-semibold text-cream"
      >
        Back home
      </Link>
    </div>
  );
}
