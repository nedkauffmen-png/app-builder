import Link from "next/link";
import { CATEGORIES, type CategoryKey } from "@/lib/schema";
import { cn } from "@/lib/utils";

const CATEGORY_CLASSES: Record<CategoryKey, string> = {
  money: "bg-emerald-100 text-emerald-900 ring-emerald-300/60",
  housing: "bg-amber-100 text-amber-900 ring-amber-300/60",
  health: "bg-sky-100 text-sky-900 ring-sky-300/60",
  work: "bg-violet-100 text-violet-900 ring-violet-300/60",
  legal: "bg-rose-100 text-rose-900 ring-rose-300/60",
  life: "bg-cyan-100 text-cyan-900 ring-cyan-300/60",
};

export function CategoryPill({
  category,
  as = "link",
  className,
}: {
  category: CategoryKey;
  as?: "link" | "span";
  className?: string;
}) {
  const meta = CATEGORIES[category];
  const classes = cn(
    "pill ring-1",
    CATEGORY_CLASSES[category],
    className,
  );
  const content = (
    <>
      <span aria-hidden>{meta.emoji}</span>
      <span>{meta.label}</span>
    </>
  );
  if (as === "span") {
    return <span className={classes}>{content}</span>;
  }
  return (
    <Link href={`/category/${category}`} className={cn(classes, "hover:brightness-95")}>
      {content}
    </Link>
  );
}
