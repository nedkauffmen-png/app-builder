import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronLeft } from "lucide-react";
import { LessonCard } from "@/components/LessonCard";
import { CATEGORIES, getCategory, getLessonsByCategory } from "@/lib/lessons";
// CATEGORIES now includes "career" and "relationships"; generateStaticParams covers all of them

type Params = { slug: string };

export function generateStaticParams(): Params[] {
  return CATEGORIES.map((c) => ({ slug: c.slug }));
}

export async function generateMetadata({
  params,
}: {
  params: Promise<Params>;
}): Promise<Metadata> {
  const { slug } = await params;
  const cat = getCategory(slug);
  if (!cat) return { title: "Category not found" };
  return {
    title: `${cat.title} lessons`,
    description: cat.blurb,
    alternates: { canonical: `/category/${cat.slug}` },
    openGraph: {
      title: `${cat.title} lessons · Adulting`,
      description: cat.blurb,
      url: `/category/${cat.slug}`,
    },
  };
}

export default async function CategoryPage({
  params,
}: {
  params: Promise<Params>;
}) {
  const { slug } = await params;
  const cat = getCategory(slug);
  if (!cat) notFound();

  const lessons = await getLessonsByCategory(cat.slug);

  return (
    <div className="px-4 py-6">
      <Link
        href="/"
        className="inline-flex items-center gap-1 text-sm text-zinc-300 hover:text-white"
      >
        <ChevronLeft className="h-4 w-4" /> Home
      </Link>

      <header className="mb-8 mt-4">
        <span className="text-4xl" aria-hidden>
          {cat.emoji}
        </span>
        <h1 className="mt-2 text-3xl font-bold tracking-tight">{cat.title}</h1>
        <p className="mt-1 text-zinc-300">{cat.blurb}</p>
      </header>

      {lessons.length === 0 ? (
        <p className="rounded-xl border border-white/10 bg-white/5 p-6 text-zinc-300">
          No lessons here yet. Check back soon — or{" "}
          <Link href="/" className="text-pink-300 underline">
            browse all lessons
          </Link>
          .
        </p>
      ) : (
        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
          {lessons.map((l) => (
            <LessonCard key={l.slug} lesson={l} />
          ))}
        </div>
      )}
    </div>
  );
}
