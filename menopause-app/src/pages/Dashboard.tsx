import { Link } from 'react-router-dom';
import { Activity, ClipboardCheck, BookOpen, Stethoscope, TrendingUp, AlertCircle } from 'lucide-react';
import { format, subDays, parseISO } from 'date-fns';
import { Card, CardContent, CardHeader } from '../components/Card';
import { Button } from '../components/Button';
import { useLocalStorage } from '../hooks/useLocalStorage';
import { SYMPTOM_LABELS } from '../data/symptoms';
import type { SymptomEntry, UserProfile, HealthCheckResult } from '../types';
import { LineChart, Line, XAxis, YAxis, Tooltip, ResponsiveContainer } from 'recharts';

const quickActions = [
  { to: '/tracker', label: 'Log Symptom', icon: Activity, color: 'from-primary-500 to-primary-600' },
  { to: '/health-check', label: 'Health Check', icon: ClipboardCheck, color: 'from-accent-500 to-accent-600' },
  { to: '/resources', label: 'Read Articles', icon: BookOpen, color: 'from-warm-500 to-warm-600' },
  { to: '/providers', label: 'Book Appointment', icon: Stethoscope, color: 'from-purple-500 to-purple-600' },
];

export default function Dashboard() {
  const [profile] = useLocalStorage<UserProfile>('lunawell-profile', {
    name: '',
    stage: 'unsure',
    goals: [],
  });
  const [symptoms] = useLocalStorage<SymptomEntry[]>('lunawell-symptoms', []);
  const [healthChecks] = useLocalStorage<HealthCheckResult[]>('lunawell-health-checks', []);

  const recentSymptoms = [...symptoms]
    .sort((a, b) => b.date.localeCompare(a.date))
    .slice(0, 5);

  const last7Days = Array.from({ length: 7 }, (_, i) => {
    const date = format(subDays(new Date(), 6 - i), 'yyyy-MM-dd');
    const daySymptoms = symptoms.filter((s) => s.date === date);
    const avgSeverity =
      daySymptoms.length > 0
        ? daySymptoms.reduce((sum, s) => sum + s.severity, 0) / daySymptoms.length
        : 0;
    return {
      date: format(parseISO(date), 'EEE'),
      severity: Math.round(avgSeverity * 10) / 10,
    };
  });

  const topSymptoms = Object.entries(
    symptoms.reduce<Record<string, number>>((acc, s) => {
      acc[s.symptom] = (acc[s.symptom] || 0) + 1;
      return acc;
    }, {})
  )
    .sort(([, a], [, b]) => b - a)
    .slice(0, 3);

  const greeting = () => {
    const hour = new Date().getHours();
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl md:text-3xl font-bold text-gray-900">
          {greeting()}{profile.name ? `, ${profile.name}` : ''} 👋
        </h1>
        <p className="text-gray-500 mt-1">Your menopause health at a glance</p>
      </div>

      {/* Quick actions */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
        {quickActions.map(({ to, label, icon: Icon, color }) => (
          <Link key={to} to={to}>
            <Card className="p-4 text-center hover:shadow-md transition-all hover:-translate-y-0.5">
              <div className={`w-12 h-12 mx-auto rounded-xl bg-gradient-to-br ${color} flex items-center justify-center mb-2`}>
                <Icon className="w-6 h-6 text-white" />
              </div>
              <span className="text-sm font-medium text-gray-700">{label}</span>
            </Card>
          </Link>
        ))}
      </div>

      <div className="grid md:grid-cols-2 gap-6">
        {/* Symptom trend chart */}
        <Card>
          <CardHeader>
            <div className="flex items-center justify-between">
              <h2 className="font-semibold text-gray-900 flex items-center gap-2">
                <TrendingUp className="w-5 h-5 text-primary-500" />
                7-Day Symptom Trend
              </h2>
            </div>
          </CardHeader>
          <CardContent>
            {symptoms.length > 0 ? (
              <ResponsiveContainer width="100%" height={200}>
                <LineChart data={last7Days}>
                  <XAxis dataKey="date" tick={{ fontSize: 12 }} />
                  <YAxis domain={[0, 5]} tick={{ fontSize: 12 }} />
                  <Tooltip />
                  <Line
                    type="monotone"
                    dataKey="severity"
                    stroke="#e04488"
                    strokeWidth={2}
                    dot={{ fill: '#e04488', r: 4 }}
                  />
                </LineChart>
              </ResponsiveContainer>
            ) : (
              <div className="text-center py-8 text-gray-400">
                <Activity className="w-10 h-10 mx-auto mb-2 opacity-50" />
                <p className="text-sm">No symptoms logged yet</p>
                <Link to="/tracker">
                  <Button size="sm" className="mt-3">Start Tracking</Button>
                </Link>
              </div>
            )}
          </CardContent>
        </Card>

        {/* Top symptoms */}
        <Card>
          <CardHeader>
            <h2 className="font-semibold text-gray-900">Most Tracked Symptoms</h2>
          </CardHeader>
          <CardContent>
            {topSymptoms.length > 0 ? (
              <div className="space-y-3">
                {topSymptoms.map(([symptom, count]) => {
                  const info = SYMPTOM_LABELS[symptom as keyof typeof SYMPTOM_LABELS];
                  return (
                    <div key={symptom} className="flex items-center gap-3">
                      <span className="text-2xl">{info?.icon}</span>
                      <div className="flex-1">
                        <p className="text-sm font-medium text-gray-800">{info?.label}</p>
                        <div className="w-full bg-primary-100 rounded-full h-2 mt-1">
                          <div
                            className="bg-primary-500 h-2 rounded-full"
                            style={{ width: `${Math.min(100, (count / symptoms.length) * 100 * 2)}%` }}
                          />
                        </div>
                      </div>
                      <span className="text-sm text-gray-500">{count}x</span>
                    </div>
                  );
                })}
              </div>
            ) : (
              <p className="text-sm text-gray-400 text-center py-8">Track symptoms to see patterns</p>
            )}
          </CardContent>
        </Card>
      </div>

      {/* Recent activity & health check */}
      <div className="grid md:grid-cols-2 gap-6">
        <Card>
          <CardHeader>
            <h2 className="font-semibold text-gray-900">Recent Symptom Logs</h2>
          </CardHeader>
          <CardContent>
            {recentSymptoms.length > 0 ? (
              <div className="space-y-3">
                {recentSymptoms.map((entry) => {
                  const info = SYMPTOM_LABELS[entry.symptom];
                  return (
                    <div key={entry.id} className="flex items-center gap-3 py-2 border-b border-gray-50 last:border-0">
                      <span className="text-xl">{info.icon}</span>
                      <div className="flex-1 min-w-0">
                        <p className="text-sm font-medium text-gray-800 truncate">{info.label}</p>
                        <p className="text-xs text-gray-400">{format(parseISO(entry.date), 'MMM d, yyyy')}</p>
                      </div>
                      <span className={`text-xs font-semibold px-2 py-1 rounded-full ${
                        entry.severity >= 4 ? 'bg-red-100 text-red-700' :
                        entry.severity >= 3 ? 'bg-warm-100 text-warm-700' :
                        'bg-green-100 text-green-700'
                      }`}>
                        {entry.severity}/5
                      </span>
                    </div>
                  );
                })}
              </div>
            ) : (
              <p className="text-sm text-gray-400 text-center py-4">No recent logs</p>
            )}
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <h2 className="font-semibold text-gray-900">Health Insights</h2>
          </CardHeader>
          <CardContent className="space-y-4">
            {healthChecks.length > 0 ? (
              <div className="bg-primary-50 rounded-xl p-4">
                <p className="text-sm text-gray-600">Last health check</p>
                <p className="text-2xl font-bold text-primary-700 mt-1">
                  Score: {healthChecks[healthChecks.length - 1].score}/100
                </p>
                <p className="text-xs text-gray-500 mt-1">
                  {format(parseISO(healthChecks[healthChecks.length - 1].date), 'MMM d, yyyy')}
                </p>
              </div>
            ) : (
              <div className="bg-accent-50 rounded-xl p-4 flex items-start gap-3">
                <AlertCircle className="w-5 h-5 text-accent-600 shrink-0 mt-0.5" />
                <div>
                  <p className="text-sm font-medium text-gray-800">Take your first health check</p>
                  <p className="text-xs text-gray-500 mt-1">
                    Answer a few questions to understand where you are in your menopause journey.
                  </p>
                  <Link to="/health-check">
                    <Button size="sm" variant="secondary" className="mt-2">Start Check</Button>
                  </Link>
                </div>
              </div>
            )}

            <div className="bg-warm-50 rounded-xl p-4">
              <p className="text-sm font-medium text-gray-800">💡 Did you know?</p>
              <p className="text-xs text-gray-600 mt-1">
                Tracking symptoms for 2+ weeks helps your healthcare provider make better treatment decisions.
              </p>
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
