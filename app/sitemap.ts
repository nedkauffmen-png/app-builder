import type { MetadataRoute } from "next";
import { CATEGORIES, getAllLessons } from "@/lib/lessons";

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const base = process.env.NEXT_PUBLIC_SITE_URL ?? "https://adulting.example.com";
  const lessons = await getAllLessons();
  const now = new Date();

  return [
    { url: `${base}/`, lastModified: now, changeFrequency: "weekly", priority: 1 },
    ...CATEGORIES.map((c) => ({
      url: `${base}/category/${c.slug}`,
      lastModified: now,
      changeFrequency: "weekly" as const,
      priority: 0.7,
    })),
    ...lessons.map((l) => ({
      url: `${base}/lesson/${l.slug}`,
      lastModified: l.updatedAt ? new Date(l.updatedAt) : now,
      changeFrequency: "monthly" as const,
      priority: 0.9,
    })),
  ];
}
