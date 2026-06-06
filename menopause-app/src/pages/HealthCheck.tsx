import { useState } from 'react';
import { format } from 'date-fns';
import { CheckCircle, ChevronRight, RotateCcw } from 'lucide-react';
import { Card, CardContent, CardHeader } from '../components/Card';
import { Button } from '../components/Button';
import { useLocalStorage } from '../hooks/useLocalStorage';
import { MENOPAUSE_STAGES } from '../data/symptoms';
import type { HealthCheckResult, MenopauseStage } from '../types';

interface Question {
  id: string;
  text: string;
  options: { label: string; value: number; stage?: MenopauseStage }[];
}

const QUESTIONS: Question[] = [
  {
    id: 'age',
    text: 'What is your age?',
    options: [
      { label: 'Under 40', value: 0 },
      { label: '40-44', value: 10 },
      { label: '45-49', value: 20 },
      { label: '50-54', value: 25 },
      { label: '55+', value: 20 },
    ],
  },
  {
    id: 'periods',
    text: 'How would you describe your menstrual cycles?',
    options: [
      { label: 'Regular, no changes', value: 0, stage: 'premenopause' },
      { label: 'Slightly irregular', value: 15, stage: 'perimenopause' },
      { label: 'Very irregular or skipped periods', value: 25, stage: 'perimenopause' },
      { label: 'No period for 12+ months', value: 30, stage: 'menopause' },
      { label: 'No period for several years', value: 25, stage: 'postmenopause' },
    ],
  },
  {
    id: 'hot_flashes',
    text: 'How often do you experience hot flashes or night sweats?',
    options: [
      { label: 'Never', value: 0 },
      { label: 'Rarely (few times a month)', value: 10 },
      { label: 'Sometimes (few times a week)', value: 20 },
      { label: 'Often (daily)', value: 30 },
      { label: 'Very frequently (multiple times daily)', value: 35 },
    ],
  },
  {
    id: 'sleep',
    text: 'How is your sleep quality?',
    options: [
      { label: 'Excellent', value: 0 },
      { label: 'Good', value: 5 },
      { label: 'Fair — some disruptions', value: 15 },
      { label: 'Poor — frequent waking', value: 25 },
      { label: 'Very poor — insomnia', value: 30 },
    ],
  },
  {
    id: 'mood',
    text: 'Have you noticed mood changes (irritability, anxiety, sadness)?',
    options: [
      { label: 'No changes', value: 0 },
      { label: 'Mild, manageable', value: 10 },
      { label: 'Moderate, affecting daily life', value: 20 },
      { label: 'Significant, hard to manage', value: 30 },
    ],
  },
  {
    id: 'brain_fog',
    text: 'Do you experience brain fog or difficulty concentrating?',
    options: [
      { label: 'Not at all', value: 0 },
      { label: 'Occasionally', value: 10 },
      { label: 'Frequently', value: 20 },
      { label: 'Daily, significantly impacting work/life', value: 25 },
    ],
  },
  {
    id: 'physical',
    text: 'Are you experiencing physical changes (weight gain, joint pain, vaginal dryness)?',
    options: [
      { label: 'None', value: 0 },
      { label: 'One symptom', value: 10 },
      { label: 'Two symptoms', value: 20 },
      { label: 'Three or more symptoms', value: 30 },
    ],
  },
];

function getRecommendations(score: number, stage: MenopauseStage): string[] {
  const recs: string[] = [];

  if (stage === 'perimenopause' || stage === 'menopause') {
    recs.push('Consider scheduling a visit with a menopause-informed healthcare provider');
  }

  if (score >= 60) {
    recs.push('Your symptoms appear significant — professional evaluation is recommended');
    recs.push('Track symptoms daily for 2 weeks before your appointment');
  } else if (score >= 30) {
    recs.push('Lifestyle changes like regular exercise and sleep hygiene may help');
    recs.push('Keep tracking symptoms to identify patterns and triggers');
  } else {
    recs.push('Continue monitoring your health and maintain healthy habits');
    recs.push('Reassess in 3-6 months or if new symptoms develop');
  }

  recs.push('Read our educational resources to learn more about your stage');
  recs.push('Consider joining a menopause support community');

  return recs;
}

function determineStage(answers: Record<string, { value: number; stage?: MenopauseStage }>): MenopauseStage {
  const stageVotes: Record<MenopauseStage, number> = {
    premenopause: 0,
    perimenopause: 0,
    menopause: 0,
    postmenopause: 0,
    unsure: 0,
  };

  Object.values(answers).forEach((a) => {
    if (a.stage) stageVotes[a.stage]++;
  });

  const top = Object.entries(stageVotes).sort(([, a], [, b]) => b - a)[0];
  return top[1] > 0 ? (top[0] as MenopauseStage) : 'unsure';
}

export default function HealthCheck() {
  const [healthChecks, setHealthChecks] = useLocalStorage<HealthCheckResult[]>('lunawell-health-checks', []);
  const [currentQ, setCurrentQ] = useState(0);
  const [answers, setAnswers] = useState<Record<string, { value: number; stage?: MenopauseStage }>>({});
  const [result, setResult] = useState<HealthCheckResult | null>(null);
  const [started, setStarted] = useState(false);

  const handleAnswer = (questionId: string, option: Question['options'][0]) => {
    const newAnswers = { ...answers, [questionId]: { value: option.value, stage: option.stage } };
    setAnswers(newAnswers);

    if (currentQ < QUESTIONS.length - 1) {
      setCurrentQ(currentQ + 1);
    } else {
      const totalScore = Math.min(100, Object.values(newAnswers).reduce((sum, a) => sum + a.value, 0));
      const stage = determineStage(newAnswers);
      const newResult: HealthCheckResult = {
        id: crypto.randomUUID(),
        date: format(new Date(), 'yyyy-MM-dd'),
        score: totalScore,
        stage,
        recommendations: getRecommendations(totalScore, stage),
      };
      setResult(newResult);
      setHealthChecks([...healthChecks, newResult]);
    }
  };

  const reset = () => {
    setCurrentQ(0);
    setAnswers({});
    setResult(null);
    setStarted(false);
  };

  const stageInfo = MENOPAUSE_STAGES.find((s) => s.value === result?.stage);

  if (!started && !result) {
    return (
      <div className="space-y-6 max-w-2xl mx-auto">
        <div className="text-center">
          <h1 className="text-2xl md:text-3xl font-bold text-gray-900">Menopause Health Check</h1>
          <p className="text-gray-500 mt-2">
            Answer {QUESTIONS.length} questions to understand where you are in your menopause journey
          </p>
        </div>

        <Card>
          <CardContent className="pt-6">
            <div className="space-y-4">
              <div className="bg-primary-50 rounded-xl p-4">
                <p className="text-sm text-gray-700">
                  This assessment is for informational purposes only and does not replace professional medical advice.
                  Always consult a healthcare provider for diagnosis and treatment.
                </p>
              </div>

              {healthChecks.length > 0 && (
                <div className="bg-accent-50 rounded-xl p-4">
                  <p className="text-sm font-medium text-gray-800">Previous check</p>
                  <p className="text-xs text-gray-500 mt-1">
                    Score: {healthChecks[healthChecks.length - 1].score}/100 on{' '}
                    {healthChecks[healthChecks.length - 1].date}
                  </p>
                </div>
              )}

              <Button size="lg" className="w-full" onClick={() => setStarted(true)}>
                Start Health Check
                <ChevronRight className="w-4 h-4" />
              </Button>
            </div>
          </CardContent>
        </Card>
      </div>
    );
  }

  if (result) {
    return (
      <div className="space-y-6 max-w-2xl mx-auto">
        <div className="text-center">
          <CheckCircle className="w-16 h-16 text-green-500 mx-auto mb-4" />
          <h1 className="text-2xl md:text-3xl font-bold text-gray-900">Your Results</h1>
        </div>

        <Card>
          <CardContent className="pt-6 space-y-6">
            <div className="text-center">
              <div className="inline-flex items-center justify-center w-32 h-32 rounded-full bg-gradient-to-br from-primary-100 to-primary-200 mb-4">
                <span className="text-4xl font-bold text-primary-700">{result.score}</span>
              </div>
              <p className="text-sm text-gray-500">Symptom Impact Score (out of 100)</p>
            </div>

            <div className="bg-primary-50 rounded-xl p-5 text-center">
              <p className="text-sm text-gray-500">Likely Stage</p>
              <p className="text-xl font-bold text-primary-700 mt-1">{stageInfo?.label}</p>
              <p className="text-sm text-gray-600 mt-2">{stageInfo?.description}</p>
            </div>

            <div>
              <h3 className="font-semibold text-gray-900 mb-3">Personalized Recommendations</h3>
              <ul className="space-y-2">
                {result.recommendations.map((rec, i) => (
                  <li key={i} className="flex items-start gap-2 text-sm text-gray-700">
                    <CheckCircle className="w-4 h-4 text-primary-500 shrink-0 mt-0.5" />
                    {rec}
                  </li>
                ))}
              </ul>
            </div>

            <div className="flex gap-3">
              <Button onClick={reset} variant="outline">
                <RotateCcw className="w-4 h-4" />
                Take Again
              </Button>
              <Button onClick={() => window.location.href = '/providers'} variant="secondary">
                Find a Provider
              </Button>
            </div>
          </CardContent>
        </Card>
      </div>
    );
  }

  const question = QUESTIONS[currentQ];
  const progress = ((currentQ + 1) / QUESTIONS.length) * 100;

  return (
    <div className="space-y-6 max-w-2xl mx-auto">
      <div>
        <div className="flex items-center justify-between mb-2">
          <span className="text-sm text-gray-500">Question {currentQ + 1} of {QUESTIONS.length}</span>
          <span className="text-sm font-medium text-primary-600">{Math.round(progress)}%</span>
        </div>
        <div className="w-full bg-primary-100 rounded-full h-2">
          <div
            className="bg-primary-500 h-2 rounded-full transition-all duration-300"
            style={{ width: `${progress}%` }}
          />
        </div>
      </div>

      <Card>
        <CardHeader>
          <h2 className="text-lg font-semibold text-gray-900">{question.text}</h2>
        </CardHeader>
        <CardContent>
          <div className="space-y-2">
            {question.options.map((option) => (
              <button
                key={option.label}
                onClick={() => handleAnswer(question.id, option)}
                className="w-full text-left p-4 rounded-xl border-2 border-gray-100 hover:border-primary-300 hover:bg-primary-50 transition-all text-sm font-medium text-gray-700"
              >
                {option.label}
              </button>
            ))}
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
