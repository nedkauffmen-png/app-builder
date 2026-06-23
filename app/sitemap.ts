import type { MetadataRoute } from "next";
import { getAllLessons, ALL_CATEGORIES } from "@/lib/lessons";

const BASE = process.env.NEXT_PUBLIC_SITE_URL || "https://adulting101.app";

export default function sitemap(): MetadataRoute.Sitemap {
  const lessons = getAllLessons();

  const lessonUrls: MetadataRoute.Sitemap = lessons.map((l) => ({
    url: `${BASE}/lesson/${l.slug}`,
    changeFrequency: "monthly",
    priority: 0.8,
  }));

  const categoryUrls: MetadataRoute.Sitemap = ALL_CATEGORIES.map((c) => ({
    url: `${BASE}/category/${c.toLowerCase().replace(" ", "-")}`,
    changeFrequency: "weekly",
    priority: 0.6,
  }));

  return [
    { url: BASE, changeFrequency: "weekly", priority: 1.0 },
    { url: `${BASE}/search`, changeFrequency: "monthly", priority: 0.5 },
    { url: `${BASE}/category`, changeFrequency: "weekly", priority: 0.7 },
    ...categoryUrls,
    ...lessonUrls,
  ];
}
