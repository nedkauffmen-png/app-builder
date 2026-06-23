import type { MetadataRoute } from "next";
import { getAllLessons } from "@/lib/lessons";
import { CATEGORY_KEYS } from "@/lib/schema";

export default function sitemap(): MetadataRoute.Sitemap {
  const base = process.env.NEXT_PUBLIC_SITE_URL ?? "https://adulting.example.com";
  const now = new Date();

  const staticEntries: MetadataRoute.Sitemap = [
    { url: `${base}/`, lastModified: now, priority: 1 },
    { url: `${base}/categories`, lastModified: now, priority: 0.7 },
    { url: `${base}/about`, lastModified: now, priority: 0.4 },
  ];

  const categoryEntries: MetadataRoute.Sitemap = CATEGORY_KEYS.map((c) => ({
    url: `${base}/category/${c}`,
    lastModified: now,
    priority: 0.6,
  }));

  const lessonEntries: MetadataRoute.Sitemap = getAllLessons().map((l) => ({
    url: `${base}${l.href}`,
    lastModified: l.publishedAt ? new Date(l.publishedAt) : now,
    priority: 0.9,
  }));

  return [...staticEntries, ...categoryEntries, ...lessonEntries];
}
