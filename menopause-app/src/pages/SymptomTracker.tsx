import { useState } from 'react';
import { format } from 'date-fns';
import { Plus, Trash2, Calendar } from 'lucide-react';
import { Card, CardContent, CardHeader } from '../components/Card';
import { Button } from '../components/Button';
import { SeveritySlider } from '../components/SeveritySlider';
import { useLocalStorage } from '../hooks/useLocalStorage';
import { SYMPTOM_LABELS } from '../data/symptoms';
import type { SymptomEntry, SymptomCategory } from '../types';

export default function SymptomTracker() {
  const [symptoms, setSymptoms] = useLocalStorage<SymptomEntry[]>('lunawell-symptoms', []);
  const [selectedSymptom, setSelectedSymptom] = useState<SymptomCategory | null>(null);
  const [severity, setSeverity] = useState<1 | 2 | 3 | 4 | 5>(3);
  const [notes, setNotes] = useState('');
  const [date, setDate] = useState(format(new Date(), 'yyyy-MM-dd'));
  const [showForm, setShowForm] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedSymptom) return;

    const entry: SymptomEntry = {
      id: crypto.randomUUID(),
      date,
      symptom: selectedSymptom,
      severity,
      notes: notes.trim() || undefined,
    };

    setSymptoms([...symptoms, entry]);
    setSelectedSymptom(null);
    setSeverity(3);
    setNotes('');
    setShowForm(false);
  };

  const handleDelete = (id: string) => {
    setSymptoms(symptoms.filter((s) => s.id !== id));
  };

  const sortedSymptoms = [...symptoms].sort((a, b) => b.date.localeCompare(a.date));

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl md:text-3xl font-bold text-gray-900">Symptom Tracker</h1>
          <p className="text-gray-500 mt-1">Log and monitor your menopause symptoms over time</p>
        </div>
        <Button onClick={() => setShowForm(!showForm)}>
          <Plus className="w-4 h-4" />
          Log Symptom
        </Button>
      </div>

      {showForm && (
        <Card>
          <CardHeader>
            <h2 className="font-semibold text-gray-900">Log a New Symptom</h2>
          </CardHeader>
          <CardContent>
            <form onSubmit={handleSubmit} className="space-y-5">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Date</label>
                <div className="relative">
                  <Calendar className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-gray-400" />
                  <input
                    type="date"
                    value={date}
                    onChange={(e) => setDate(e.target.value)}
                    max={format(new Date(), 'yyyy-MM-dd')}
                    className="w-full pl-10 pr-4 py-2.5 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary-300 focus:border-primary-400 outline-none"
                  />
                </div>
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Symptom</label>
                <div className="grid grid-cols-2 md:grid-cols-3 gap-2">
                  {(Object.entries(SYMPTOM_LABELS) as [SymptomCategory, typeof SYMPTOM_LABELS[SymptomCategory]][]).map(
                    ([key, info]) => (
                      <button
                        key={key}
                        type="button"
                        onClick={() => setSelectedSymptom(key)}
                        className={`flex items-center gap-2 p-3 rounded-xl border-2 text-left transition-all text-sm ${
                          selectedSymptom === key
                            ? 'border-primary-500 bg-primary-50'
                            : 'border-gray-100 hover:border-primary-200'
                        }`}
                      >
                        <span className="text-xl">{info.icon}</span>
                        <span className="font-medium text-gray-700">{info.label}</span>
                      </button>
                    )
                  )}
                </div>
              </div>

              {selectedSymptom && (
                <p className="text-sm text-gray-500 bg-gray-50 rounded-lg p-3">
                  {SYMPTOM_LABELS[selectedSymptom].description}
                </p>
              )}

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Severity</label>
                <SeveritySlider value={severity} onChange={setSeverity} />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Notes (optional)</label>
                <textarea
                  value={notes}
                  onChange={(e) => setNotes(e.target.value)}
                  placeholder="Any triggers, time of day, or additional details..."
                  rows={3}
                  className="w-full px-4 py-2.5 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary-300 focus:border-primary-400 outline-none resize-none"
                />
              </div>

              <div className="flex gap-3">
                <Button type="submit" disabled={!selectedSymptom}>Save Entry</Button>
                <Button type="button" variant="ghost" onClick={() => setShowForm(false)}>Cancel</Button>
              </div>
            </form>
          </CardContent>
        </Card>
      )}

      {/* Symptom history */}
      <Card>
        <CardHeader>
          <h2 className="font-semibold text-gray-900">Symptom History ({symptoms.length} entries)</h2>
        </CardHeader>
        <CardContent>
          {sortedSymptoms.length > 0 ? (
            <div className="space-y-2">
              {sortedSymptoms.map((entry) => {
                const info = SYMPTOM_LABELS[entry.symptom];
                return (
                  <div
                    key={entry.id}
                    className="flex items-center gap-4 p-4 rounded-xl bg-gray-50 hover:bg-primary-50/50 transition-colors"
                  >
                    <span className="text-2xl">{info.icon}</span>
                    <div className="flex-1 min-w-0">
                      <div className="flex items-center gap-2">
                        <p className="font-medium text-gray-800">{info.label}</p>
                        <span className={`text-xs font-semibold px-2 py-0.5 rounded-full ${
                          entry.severity >= 4 ? 'bg-red-100 text-red-700' :
                          entry.severity >= 3 ? 'bg-warm-100 text-warm-700' :
                          'bg-green-100 text-green-700'
                        }`}>
                          {entry.severity}/5
                        </span>
                      </div>
                      <p className="text-xs text-gray-400 mt-0.5">{entry.date}</p>
                      {entry.notes && (
                        <p className="text-sm text-gray-500 mt-1 truncate">{entry.notes}</p>
                      )}
                    </div>
                    <button
                      onClick={() => handleDelete(entry.id)}
                      className="p-2 text-gray-400 hover:text-red-500 transition-colors"
                      aria-label="Delete entry"
                    >
                      <Trash2 className="w-4 h-4" />
                    </button>
                  </div>
                );
              })}
            </div>
          ) : (
            <div className="text-center py-12 text-gray-400">
              <p className="text-lg mb-1">No symptoms logged yet</p>
              <p className="text-sm">Start tracking to identify patterns and share with your doctor</p>
            </div>
          )}
        </CardContent>
      </Card>
    </div>
  );
}
