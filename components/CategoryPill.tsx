import Link from "next/link";
import { cn } from "@/lib/cn";
import { getCategory } from "@/lib/lessons-shared";

const CATEGORY_STYLES: Record<string, string> = {
  money: "bg-emerald-400/10 text-emerald-300 ring-emerald-400/20",
  housing: "bg-pink-400/10 text-pink-300 ring-pink-400/20",
  health: "bg-sky-400/10 text-sky-300 ring-sky-400/20",
};

export function CategoryPill({
  slug,
  asLink = true,
  className,
}: {
  slug: string;
  asLink?: boolean;
  className?: string;
}) {
  const cat = getCategory(slug);
  if (!cat) return null;

  const classes = cn(
    "inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-xs font-medium ring-1 ring-inset",
    CATEGORY_STYLES[slug] ?? "bg-white/5 text-zinc-300 ring-white/10",
    className,
  );

  const content = (
    <>
      <span aria-hidden>{cat.emoji}</span>
      <span>{cat.title}</span>
    </>
  );

  if (!asLink) return <span className={classes}>{content}</span>;
  return (
    <Link href={`/category/${cat.slug}`} className={classes}>
      {content}
    </Link>
  );
}
