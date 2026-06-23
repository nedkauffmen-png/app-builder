import Link from "next/link";

export function SiteFooter() {
  return (
    <footer className="border-t border-black/5 bg-cream-soft/60">
      <div className="container-app flex flex-col gap-2 py-8 text-sm text-ink/70 sm:flex-row sm:items-center sm:justify-between">
        <p>
          Adulting · 3-minute lessons for the stuff school skipped.
        </p>
        <nav className="flex flex-wrap items-center gap-x-4 gap-y-1">
          <Link href="/" className="hover:text-ink">
            Home
          </Link>
          <Link href="/categories" className="hover:text-ink">
            Categories
          </Link>
          <Link href="/about" className="hover:text-ink">
            About
          </Link>
        </nav>
      </div>
    </footer>
  );
}
