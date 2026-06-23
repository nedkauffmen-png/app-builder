import { promises as fs } from "node:fs";
import path from "node:path";
import { LessonSchema } from "../lib/lessons-shared";

async function main() {
  const dir = path.join(process.cwd(), "content", "lessons");
  const entries = await fs.readdir(dir);
  const jsonFiles = entries.filter((f) => f.endsWith(".json"));

  if (jsonFiles.length === 0) {
    console.warn("No lessons found in content/lessons/");
    return;
  }

  const errors: string[] = [];
  const ok: { slug: string; title: string; category: string; steps: number }[] = [];

  for (const file of jsonFiles) {
    const raw = await fs.readFile(path.join(dir, file), "utf8");
    let parsed: unknown;
    try {
      parsed = JSON.parse(raw);
    } catch (err) {
      errors.push(`✗ ${file}: invalid JSON (${(err as Error).message})`);
      continue;
    }
    const result = LessonSchema.safeParse(parsed);
    if (!result.success) {
      errors.push(
        `✗ ${file}:\n${result.error.issues
          .map((i) => `    - ${i.path.join(".")}: ${i.message}`)
          .join("\n")}`,
      );
      continue;
    }
    if (path.basename(file, ".json") !== result.data.slug) {
      errors.push(
        `✗ ${file}: slug "${result.data.slug}" must match filename "${path.basename(
          file,
          ".json",
        )}"`,
      );
      continue;
    }
    ok.push({
      slug: result.data.slug,
      title: result.data.title,
      category: result.data.category,
      steps: result.data.steps.length,
    });
  }

  if (errors.length > 0) {
    console.error(errors.join("\n\n"));
    console.error(`\n${errors.length} lesson(s) invalid.`);
    process.exit(1);
  }

  console.log(`✓ ${ok.length} lesson(s) validated:`);
  for (const l of ok) {
    console.log(`  · ${l.slug} — ${l.title} [${l.category}, ${l.steps} steps]`);
  }
}

main().catch((err) => {
  console.error("\n✗ Lesson validation failed:\n");
  console.error(err?.message ?? err);
  process.exit(1);
});
