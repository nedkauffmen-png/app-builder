import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./app/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}",
    "./content/**/*.{md,mdx}",
  ],
  theme: {
    extend: {
      fontFamily: {
        sans: [
          "ui-sans-serif",
          "system-ui",
          "-apple-system",
          "Segoe UI",
          "Roboto",
          "Inter",
          "sans-serif",
        ],
      },
      colors: {
        ink: {
          DEFAULT: "#0b0b10",
          soft: "#1c1c25",
        },
        cream: {
          DEFAULT: "#fbf8f3",
          soft: "#f3eee5",
        },
        accent: {
          DEFAULT: "#ff5a5f",
          soft: "#ffd4d6",
        },
        category: {
          money: "#22c55e",
          housing: "#f59e0b",
          health: "#3b82f6",
          work: "#a855f7",
          legal: "#ef4444",
          life: "#06b6d4",
        },
      },
      borderRadius: {
        xl2: "1.25rem",
      },
      boxShadow: {
        card: "0 1px 0 rgba(0,0,0,0.04), 0 8px 24px -12px rgba(0,0,0,0.18)",
        pop: "0 18px 60px -20px rgba(0,0,0,0.35)",
      },
      keyframes: {
        "fade-in-up": {
          "0%": { opacity: "0", transform: "translateY(8px)" },
          "100%": { opacity: "1", transform: "translateY(0)" },
        },
      },
      animation: {
        "fade-in-up": "fade-in-up 0.35s ease-out both",
      },
    },
  },
  plugins: [],
};

export default config;
