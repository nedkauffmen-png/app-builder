import { getAllLessons } from "../lib/lessons";

async function main() {
  const lessons = await getAllLessons();
  console.log(`✓ ${lessons.length} lesson(s) validated:`);
  for (const l of lessons) {
    console.log(`  · ${l.slug} — ${l.title} [${l.category}, ${l.steps.length} steps]`);
  }
}

main().catch((err) => {
  console.error("\n✗ Lesson validation failed:\n");
  console.error(err.message ?? err);
  process.exit(1);
});
