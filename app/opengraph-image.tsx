import { ImageResponse } from "next/og";

export const runtime = "edge";
export const alt = "Adulting 101 — Micro-lessons for real life";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default function Image() {
  return new ImageResponse(
    (
      <div
        style={{
          background: "linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%)",
          width: "100%",
          height: "100%",
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          justifyContent: "center",
          fontFamily: "sans-serif",
          color: "white",
          gap: 24,
        }}
      >
        <div style={{ fontSize: 100 }}>🧑‍💼</div>
        <div
          style={{
            fontSize: 64,
            fontWeight: 900,
            letterSpacing: "-2px",
            textAlign: "center",
          }}
        >
          Adulting 101
        </div>
        <div
          style={{
            fontSize: 28,
            opacity: 0.85,
            textAlign: "center",
            maxWidth: 800,
            lineHeight: 1.4,
          }}
        >
          Short, embarrassment-free lessons on the stuff no one taught you
        </div>
        <div
          style={{
            display: "flex",
            gap: 16,
            marginTop: 16,
          }}
        >
          {["💰 Money", "🏡 Housing", "🩺 Health", "💼 Work", "📋 Life Admin"].map(
            (cat) => (
              <div
                key={cat}
                style={{
                  background: "rgba(255,255,255,0.15)",
                  borderRadius: 100,
                  padding: "8px 20px",
                  fontSize: 20,
                  border: "1px solid rgba(255,255,255,0.2)",
                }}
              >
                {cat}
              </div>
            )
          )}
        </div>
      </div>
    ),
    { ...size }
  );
}
