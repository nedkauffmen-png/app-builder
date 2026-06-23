import { ImageResponse } from "next/og";

export const alt = "Adulting — the stuff school didn't teach you";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default function OG() {
  return new ImageResponse(
    (
      <div
        style={{
          width: "100%",
          height: "100%",
          display: "flex",
          flexDirection: "column",
          justifyContent: "space-between",
          padding: 72,
          backgroundColor: "#0b0b10",
          backgroundImage:
            "radial-gradient(900px 500px at 80% 0%, rgba(124,92,255,0.45), transparent 60%), radial-gradient(800px 500px at 0% 100%, rgba(255,90,138,0.45), transparent 60%)",
          color: "white",
          fontFamily: "ui-sans-serif, system-ui, sans-serif",
        }}
      >
        <div style={{ display: "flex", alignItems: "center", gap: 16 }}>
          <div
            style={{
              width: 56,
              height: 56,
              borderRadius: 16,
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              background: "linear-gradient(135deg,#ff5a8a,#7c5cff)",
              fontSize: 32,
              fontWeight: 900,
            }}
          >
            A
          </div>
          <div style={{ fontSize: 32, fontWeight: 700 }}>Adulting</div>
        </div>

        <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
          <div style={{ fontSize: 72, fontWeight: 800, lineHeight: 1.05 }}>
            The stuff school didn&apos;t teach you.
          </div>
          <div style={{ fontSize: 32, color: "#d4d4d8" }}>
            Short, judgment-free lessons. One idea per card.
          </div>
        </div>
      </div>
    ),
    { ...size },
  );
}
