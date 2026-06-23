import Link from "next/link";
import { CATEGORY_META } from "@/lib/constants";
import type { Category } from "@/lib/types";
import { cn } from "@/lib/utils";

type Props = {
  category: Category;
  asLink?: boolean;
  size?: "sm" | "md";
};

export function CategoryBadge({ category, asLink = false, size = "md" }: Props) {
  const meta = CATEGORY_META[category];
  const classes = cn(
    "inline-flex items-center gap-1 rounded-full font-semibold",
    meta.bg,
    meta.color,
    meta.border,
    "border",
    size === "sm" ? "text-xs px-2 py-0.5" : "text-sm px-3 py-1"
  );

  const content = (
    <>
      <span>{meta.emoji}</span>
      <span>{category}</span>
    </>
  );

  if (asLink) {
    return (
      <Link
        href={`/category/${category.toLowerCase().replace(" ", "-")}`}
        className={cn(classes, "hover:opacity-80 transition-opacity")}
      >
        {content}
      </Link>
    );
  }

  return <span className={classes}>{content}</span>;
}
