import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "About",
  description:
    "Adulting is a small library of 3-minute lessons for the practical stuff school never covered.",
};

export default function AboutPage() {
  return (
    <div className="container-app prose-lesson max-w-2xl py-10 sm:py-14">
      <h1 className="text-3xl font-bold tracking-tight sm:text-4xl">About</h1>
      <p>
        Adulting is a small library of 3-minute lessons for the practical
        things school never quite covered — filing taxes, reading a lease,
        negotiating a job offer, picking insurance.
      </p>
      <p>
        Each lesson is plain English, copy-paste scripts where it helps, and a
        short checklist you can keep. No course, no signup, no upsell.
      </p>
      <h2 className="mt-8 text-xl font-semibold">A note on accuracy</h2>
      <p>
        These lessons are educational, not professional advice. Taxes, legal
        matters, and health decisions are deeply personal — when the stakes are
        real, talk to a licensed professional in your jurisdiction.
      </p>
    </div>
  );
}
