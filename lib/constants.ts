import type { Category } from "./types";

export const ALL_CATEGORIES: Category[] = [
  "Money",
  "Housing",
  "Health",
  "Work",
  "Life Admin",
];

export const CATEGORY_META: Record<
  Category,
  {
    color: string;
    bg: string;
    border: string;
    emoji: string;
    description: string;
  }
> = {
  Money: {
    emoji: "💰",
    color: "text-emerald-700",
    bg: "bg-emerald-50",
    border: "border-emerald-200",
    description: "Budgeting, taxes, credit, banking, and investing basics",
  },
  Housing: {
    emoji: "🏡",
    color: "text-orange-700",
    bg: "bg-orange-50",
    border: "border-orange-200",
    description: "Leases, renters insurance, moving, and tenant rights",
  },
  Health: {
    emoji: "🩺",
    color: "text-rose-700",
    bg: "bg-rose-50",
    border: "border-rose-200",
    description: "Insurance, finding doctors, prescriptions, and mental health",
  },
  Work: {
    emoji: "💼",
    color: "text-blue-700",
    bg: "bg-blue-50",
    border: "border-blue-200",
    description:
      "Paychecks, benefits, salary negotiation, and workplace basics",
  },
  "Life Admin": {
    emoji: "📋",
    color: "text-violet-700",
    bg: "bg-violet-50",
    border: "border-violet-200",
    description:
      "Voting, car insurance, groceries, and everyday adulting tasks",
  },
};
