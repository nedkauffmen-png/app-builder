import Link from "next/link";
import { Search } from "lucide-react";

export function SiteHeader() {
  return (
    <header className="sticky top-0 z-30 border-b border-black/5 bg-cream/85 backdrop-blur supports-[backdrop-filter]:bg-cream/70">
      <div className="container-app flex h-14 items-center justify-between">
        <Link
          href="/"
          className="flex items-center gap-2 text-base font-bold tracking-tight"
        >
          <span
            aria-hidden
            className="inline-flex h-7 w-7 items-center justify-center rounded-lg bg-ink text-cream text-sm"
          >
            A
          </span>
          <span>Adulting</span>
        </Link>
        <nav className="flex items-center gap-1 text-sm">
          <Link
            href="/categories"
            className="rounded-md px-2.5 py-1.5 text-ink/80 hover:bg-black/5 hover:text-ink"
          >
            Categories
          </Link>
          <Link
            href="/search"
            aria-label="Search lessons"
            className="inline-flex items-center gap-1.5 rounded-md px-2.5 py-1.5 text-ink/80 hover:bg-black/5 hover:text-ink"
          >
            <Search className="h-4 w-4" />
            <span className="hidden sm:inline">Search</span>
          </Link>
        </nav>
      </div>
    </header>
  );
}
