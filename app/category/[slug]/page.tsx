import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowLeft } from "lucide-react";

import {
  CATEGORIES,
  CATEGORY_KEYS,
  type CategoryKey,
} from "@/lib/schema";
import { getLessonsByCategory } from "@/lib/lessons";
import { LessonCard } from "@/components/LessonCard";

export function generateStaticParams() {
  return CATEGORY_KEYS.map((slug) => ({ slug }));
}

function toCategory(slug: string): CategoryKey | null {
  return (CATEGORY_KEYS as readonly string[]).includes(slug)
    ? (slug as CategoryKey)
    : null;
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ slug: string }>;
}): Promise<Metadata> {
  const { slug } = await params;
  const cat = toCategory(slug);
  if (!cat) return {};
  const meta = CATEGORIES[cat];
  return {
    title: `${meta.label} lessons`,
    description: meta.blurb,
    alternates: { canonical: `/category/${cat}` },
    openGraph: {
      title: `${meta.label} lessons`,
      description: meta.blurb,
      url: `/category/${cat}`,
    },
  };
}

export default async function CategoryPage({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  const category = toCategory(slug);
  if (!category) notFound();

  const meta = CATEGORIES[category];
  const lessons = getLessonsByCategory(category);

  return (
    <div className="container-app py-8 sm:py-12">
      <div className="mb-4">
        <Link
          href="/categories"
          className="inline-flex items-center gap-1 text-sm font-medium text-ink/70 hover:text-ink"
        >
          <ArrowLeft className="h-4 w-4" />
          All categories
        </Link>
      </div>

      <header className="mb-8">
        <p className="text-4xl" aria-hidden>
          {meta.emoji}
        </p>
        <h1 className="mt-2 text-3xl font-bold tracking-tight sm:text-4xl">
          {meta.label}
        </h1>
        <p className="mt-2 max-w-2xl text-pretty text-ink/70">{meta.blurb}</p>
      </header>

      {lessons.length === 0 ? (
        <p className="text-ink/60">No lessons here yet — check back soon.</p>
      ) : (
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {lessons.map((l) => (
            <LessonCard key={l.slug} lesson={l} />
          ))}
        </div>
      )}
    </div>
  );
}
