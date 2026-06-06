export type MenopauseStage = 'premenopause' | 'perimenopause' | 'menopause' | 'postmenopause' | 'unsure';

export type SymptomCategory =
  | 'hot_flashes'
  | 'night_sweats'
  | 'mood_changes'
  | 'sleep_issues'
  | 'brain_fog'
  | 'joint_pain'
  | 'weight_changes'
  | 'vaginal_dryness'
  | 'irregular_periods'
  | 'fatigue'
  | 'anxiety'
  | 'headaches';

export interface SymptomEntry {
  id: string;
  date: string;
  symptom: SymptomCategory;
  severity: 1 | 2 | 3 | 4 | 5;
  notes?: string;
}

export interface HealthCheckResult {
  id: string;
  date: string;
  score: number;
  stage: MenopauseStage;
  recommendations: string[];
}

export interface UserProfile {
  name: string;
  age?: number;
  stage: MenopauseStage;
  lastPeriod?: string;
  goals: string[];
}

export interface HealthcareProvider {
  id: string;
  name: string;
  title: string;
  specialty: string;
  location: string;
  rating: number;
  reviewCount: number;
  acceptsTelehealth: boolean;
  nextAvailable: string;
  bio: string;
  imageColor: string;
}

export interface ResourceArticle {
  id: string;
  title: string;
  category: string;
  summary: string;
  readTime: string;
  content: string;
}

export interface AppointmentRequest {
  id: string;
  providerId: string;
  providerName: string;
  date: string;
  type: 'telehealth' | 'in-person';
  reason: string;
  status: 'pending' | 'confirmed';
  createdAt: string;
}
