import Link from "next/link";
import { Search, Grid3X3, Home } from "lucide-react";

export function Navbar() {
  return (
    <>
      {/* Top bar (desktop) */}
      <header className="hidden sm:flex items-center justify-between px-6 py-4 border-b border-neutral-200 bg-white/90 backdrop-blur-sm sticky top-0 z-30">
        <Link href="/" className="flex items-center gap-2 font-bold text-xl text-neutral-900">
          <span className="text-2xl">🧑‍💼</span>
          <span>Adulting 101</span>
        </Link>
        <nav className="flex items-center gap-6 text-sm font-medium text-neutral-600">
          <Link href="/" className="hover:text-indigo-600 transition-colors">Home</Link>
          <Link href="/category" className="hover:text-indigo-600 transition-colors">Categories</Link>
          <Link href="/search" className="hover:text-indigo-600 transition-colors">Search</Link>
        </nav>
      </header>

      {/* Mobile top bar */}
      <header className="sm:hidden flex items-center justify-between px-4 py-3 border-b border-neutral-200 bg-white/90 backdrop-blur-sm sticky top-0 z-30">
        <Link href="/" className="flex items-center gap-1.5 font-bold text-lg text-neutral-900">
          <span className="text-xl">🧑‍💼</span>
          <span>Adulting 101</span>
        </Link>
        <Link href="/search" aria-label="Search" className="p-2 rounded-xl hover:bg-neutral-100 transition-colors">
          <Search className="w-5 h-5 text-neutral-600" />
        </Link>
      </header>

      {/* Mobile bottom nav */}
      <nav className="sm:hidden fixed bottom-0 left-0 right-0 z-30 bg-white border-t border-neutral-200 flex">
        {[
          { href: "/", icon: Home, label: "Home" },
          { href: "/category", icon: Grid3X3, label: "Browse" },
          { href: "/search", icon: Search, label: "Search" },
        ].map(({ href, icon: Icon, label }) => (
          <Link
            key={href}
            href={href}
            className="flex-1 flex flex-col items-center justify-center gap-1 py-2.5 text-neutral-500 hover:text-indigo-600 transition-colors"
          >
            <Icon className="w-5 h-5" />
            <span className="text-[10px] font-medium">{label}</span>
          </Link>
        ))}
      </nav>
    </>
  );
}
