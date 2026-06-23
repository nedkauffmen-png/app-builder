import { z } from "zod";
import type { CategorySlug } from "./lessons-shared";

export const ChallengeSchema = z.object({
  slug: z
    .string()
    .min(1)
    .regex(/^[a-z0-9-]+$/, "slug must be kebab-case"),
  title: z.string().min(3).max(120),
  category: z.enum(["money", "housing", "health", "career", "relationships"]),
  xp: z.number().int().min(1).default(100),
  difficulty: z.enum(["beginner", "intermediate", "advanced"]).default("beginner"),
  durationLabel: z.string().max(40),
  description: z.string().min(10).max(400),
  steps: z.array(z.string().min(2).max(300)).min(1).max(10),
  verificationHint: z.string().max(300),
  relatedLessonSlug: z.string().optional(),
  tags: z.array(z.string()).optional(),
});

export type Challenge = z.infer<typeof ChallengeSchema>;

const CHALLENGE_DATA: Challenge[] = [
  {
    slug: "create-a-budget",
    title: "Create a budget this week",
    category: "money",
    xp: 100,
    difficulty: "beginner",
    durationLabel: "This week",
    description:
      "Build a simple monthly budget. Knowing where your money goes is the first step to controlling it.",
    steps: [
      "Open a new spreadsheet or grab a budgeting app (YNAB, Mint, or just Google Sheets).",
      "List every income source and what lands in your account monthly.",
      "List every fixed expense: rent, subscriptions, phone, insurance.",
      "Estimate your variable expenses from last month: food, transport, entertainment.",
      "Calculate: income − (fixed + variable). That's your leftover.",
      "Set one savings goal, even if it's just $25/month.",
    ],
    verificationHint:
      "You're done when you can answer: 'How much money do I have left at the end of the month?' without guessing.",
    relatedLessonSlug: "read-pay-stub",
    tags: ["budgeting", "personal finance"],
  },
  {
    slug: "negotiate-a-bill",
    title: "Negotiate one monthly bill",
    category: "money",
    xp: 100,
    difficulty: "beginner",
    durationLabel: "Today or this week",
    description:
      "Call one provider — internet, phone, or insurance — and ask for a lower rate. Most people who call get one.",
    steps: [
      "Pick a bill you pay every month: internet, phone, streaming, gym, insurance.",
      "Look up the current best deals from competitors for the same service.",
      "Call the company's retention or loyalty department (not the main line).",
      "Script: 'I've been a customer for [X] years. I found [competitor] is offering [price]. Can you match it or do better?'",
      "Be ready to say 'I may need to cancel then' — they almost always escalate.",
      "If they say no, ask to speak to a supervisor or call back tomorrow for a different rep.",
    ],
    verificationHint:
      "Win = any reduction, credit, or better plan. Even $10/month is $120/year.",
    tags: ["negotiation", "bills", "money"],
  },
  {
    slug: "open-savings-account",
    title: "Open a high-yield savings account",
    category: "money",
    xp: 100,
    difficulty: "beginner",
    durationLabel: "30 minutes",
    description:
      "A high-yield savings account (HYSA) pays 4–5% APY on your money. A regular savings account pays 0.01%. Move your emergency fund.",
    steps: [
      "Compare current rates on NerdWallet or Bankrate — search 'best HYSA rates'.",
      "Pick one of the top options (Ally, Marcus by Goldman Sachs, SoFi, and others regularly top the list).",
      "Sign up online — you need your SSN, a government ID, and your existing bank account number.",
      "Transfer at least a small amount to open it (often $1–100 minimum).",
      "Set up automatic transfers: even $25 per paycheck starts the habit.",
    ],
    verificationHint:
      "Done when your new account is open and you've made at least one transfer. The rate difference compounds over years — this is one of the best 30-minute money moves.",
    relatedLessonSlug: "read-pay-stub",
    tags: ["savings", "HYSA", "banking"],
  },
  {
    slug: "build-your-resume",
    title: "Build or update your resume",
    category: "career",
    xp: 100,
    difficulty: "beginner",
    durationLabel: "This weekend",
    description:
      "A clean, honest one-page resume opens doors. Most people's resumes have fixable problems that take an hour to solve.",
    steps: [
      "Use a clean template — search 'ATS-friendly resume template'. Avoid heavy graphics.",
      "Start with: Name, Email, LinkedIn/GitHub, City (no full address needed).",
      "For each job, write 2–4 bullet points starting with action verbs: 'Managed', 'Built', 'Reduced', 'Increased'.",
      "Add numbers wherever you can: '10 customers per day', 'reduced wait time by 20%', 'managed $5k budget'.",
      "Skills section: list real skills, not 'hard worker' or 'Microsoft Word'.",
      "Keep it one page unless you have 10+ years of experience.",
      "Run it through a free ATS scanner (Jobscan free tier) before you send it anywhere.",
    ],
    verificationHint:
      "Done when a friend can read it in 30 seconds and tell you what you do and what makes you good at it.",
    tags: ["resume", "job search", "career"],
  },
  {
    slug: "find-three-apartments",
    title: "Research 3 apartments in your area",
    category: "housing",
    xp: 50,
    difficulty: "beginner",
    durationLabel: "A few hours",
    description:
      "Even if you're not moving soon, knowing what apartments actually cost in your area is real financial information.",
    steps: [
      "Open Zillow, Apartments.com, and Facebook Marketplace Rentals.",
      "Filter for: your preferred bedroom count, max budget, must-haves (laundry, parking, pets).",
      "Find 3 listings you'd actually consider. Screenshot or save them.",
      "For each, write down: monthly rent, deposit amount, utilities included, pet policy, lease length.",
      "Calculate your 'all-in' first month: rent + deposit + any move-in fees.",
      "Compare against 30% of your take-home pay — that's the traditional 'affordable' benchmark.",
    ],
    verificationHint:
      "You've done this challenge when you could tell someone exactly what a 1-bedroom costs in your neighborhood and what you'd need saved for first + last + deposit.",
    relatedLessonSlug: "read-a-lease",
    tags: ["apartments", "housing", "renting"],
  },
  {
    slug: "schedule-annual-checkup",
    title: "Schedule your annual checkup",
    category: "health",
    xp: 50,
    difficulty: "beginner",
    durationLabel: "Today — it takes 5 minutes",
    description:
      "Your insurance covers one annual 'preventive care' visit for free. Most people skip it. Don't.",
    steps: [
      "Find your insurance card and confirm you have a primary care doctor (or look one up if you don't — see the lesson).",
      "Call or use the patient portal to request an annual wellness visit or physical.",
      "Mention 'preventive care' so the office codes it correctly — this is what makes it $0.",
      "Ask how long the appointment will be (usually 30–60 min).",
      "While you have them on the phone, mention 1–2 things you've been meaning to ask about.",
    ],
    verificationHint:
      "Done when you have a confirmed appointment on your calendar. Even 6 weeks out counts.",
    relatedLessonSlug: "schedule-doctor-appointment",
    tags: ["healthcare", "preventive care", "insurance"],
  },
];

export function getAllChallenges(): Challenge[] {
  return CHALLENGE_DATA;
}

export function getChallengeBySlug(slug: string): Challenge | null {
  return CHALLENGE_DATA.find((c) => c.slug === slug) ?? null;
}

export function getChallengesByCategory(category: CategorySlug): Challenge[] {
  return CHALLENGE_DATA.filter((c) => c.category === category);
}
