/**
 * Standalone CLI to validate every lesson on disk against the Zod schema.
 * Run: `npm run validate-content`
 */
import fs from "node:fs";
import path from "node:path";
import matter from "gray-matter";
import { LessonFrontmatterSchema } from "../lib/schema";

const CONTENT_DIR = path.join(process.cwd(), "content", "lessons");

function main() {
  if (!fs.existsSync(CONTENT_DIR)) {
    console.error(`No content directory at ${CONTENT_DIR}`);
    process.exit(1);
  }

  const files = fs
    .readdirSync(CONTENT_DIR)
    .filter((f) => f.endsWith(".md") || f.endsWith(".mdx"));

  let failures = 0;
  for (const file of files) {
    const filePath = path.join(CONTENT_DIR, file);
    const { data } = matter(fs.readFileSync(filePath, "utf8"));
    const parsed = LessonFrontmatterSchema.safeParse(data);

    if (!parsed.success) {
      failures++;
      console.error(`\n✗ ${file}`);
      for (const issue of parsed.error.issues) {
        const where = issue.path.join(".") || "(root)";
        console.error(`  - ${where}: ${issue.message}`);
      }
      continue;
    }

    const baseName = path.basename(file, path.extname(file));
    if (baseName !== parsed.data.slug) {
      failures++;
      console.error(
        `\n✗ ${file}: filename must be "${parsed.data.slug}${path.extname(file)}"`,
      );
      continue;
    }

    console.log(`✓ ${file}`);
  }

  if (failures > 0) {
    console.error(`\n${failures} lesson(s) failed validation.`);
    process.exit(1);
  }

  console.log(`\nAll ${files.length} lessons valid.`);
}

main();
