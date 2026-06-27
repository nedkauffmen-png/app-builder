import { AlertTriangle } from "lucide-react";

export function Disclaimer({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex items-start gap-3 rounded-xl border border-amber-400/20 bg-amber-400/5 p-3 text-sm text-amber-100">
      <AlertTriangle className="mt-0.5 h-4 w-4 flex-shrink-0 text-amber-300" aria-hidden />
      <p className="leading-snug">{children}</p>
    </div>
  );
}
