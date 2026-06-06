import { SEVERITY_LABELS } from '../data/symptoms';

interface SeveritySliderProps {
  value: number;
  onChange: (value: 1 | 2 | 3 | 4 | 5) => void;
}

export function SeveritySlider({ value, onChange }: SeveritySliderProps) {
  return (
    <div>
      <div className="flex justify-between mb-2">
        {SEVERITY_LABELS.map((label, i) => (
          <button
            key={label}
            type="button"
            onClick={() => onChange((i + 1) as 1 | 2 | 3 | 4 | 5)}
            className={`text-xs font-medium transition-colors ${
              value === i + 1 ? 'text-primary-600' : 'text-gray-400'
            }`}
          >
            {label}
          </button>
        ))}
      </div>
      <input
        type="range"
        min={1}
        max={5}
        value={value}
        onChange={(e) => onChange(Number(e.target.value) as 1 | 2 | 3 | 4 | 5)}
        className="w-full h-2 rounded-full appearance-none bg-primary-100 accent-primary-600 cursor-pointer"
      />
      <p className="text-center text-sm font-semibold text-primary-600 mt-2">
        {SEVERITY_LABELS[value - 1]}
      </p>
    </div>
  );
}
