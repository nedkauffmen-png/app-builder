export type Difficulty = "beginner" | "intermediate" | "advanced";

export type Category =
  | "Money"
  | "Housing"
  | "Health"
  | "Work"
  | "Life Admin";

export type Step = {
  title: string;
  body: string;
  script?: string; // copy-paste script for awkward conversations
};

export type Lesson = {
  slug: string;
  title: string;
  category: Category;
  durationMin: number;
  difficulty: Difficulty;
  summary: string;
  steps: Step[];
  checklist?: string[];
  disclaimer?: string;
  relatedSlugs: string[];
  emoji: string; // visual shorthand for each lesson card
};
