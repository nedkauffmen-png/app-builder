import type { SymptomCategory } from '../types';

export const SYMPTOM_LABELS: Record<SymptomCategory, { label: string; icon: string; description: string }> = {
  hot_flashes: {
    label: 'Hot Flashes',
    icon: '🔥',
    description: 'Sudden feelings of warmth, often in the face, neck, and chest',
  },
  night_sweats: {
    label: 'Night Sweats',
    icon: '💧',
    description: 'Excessive sweating during sleep that may disrupt rest',
  },
  mood_changes: {
    label: 'Mood Changes',
    icon: '🎭',
    description: 'Irritability, sadness, or emotional ups and downs',
  },
  sleep_issues: {
    label: 'Sleep Issues',
    icon: '😴',
    description: 'Difficulty falling asleep, staying asleep, or poor sleep quality',
  },
  brain_fog: {
    label: 'Brain Fog',
    icon: '🌫️',
    description: 'Difficulty concentrating, forgetfulness, or mental cloudiness',
  },
  joint_pain: {
    label: 'Joint Pain',
    icon: '🦴',
    description: 'Aches and stiffness in joints, especially in the morning',
  },
  weight_changes: {
    label: 'Weight Changes',
    icon: '⚖️',
    description: 'Unexplained weight gain or changes in body composition',
  },
  vaginal_dryness: {
    label: 'Vaginal Dryness',
    icon: '💜',
    description: 'Dryness, discomfort, or pain during intimacy',
  },
  irregular_periods: {
    label: 'Irregular Periods',
    icon: '📅',
    description: 'Changes in cycle length, flow, or skipped periods',
  },
  fatigue: {
    label: 'Fatigue',
    icon: '😩',
    description: 'Persistent tiredness or lack of energy despite rest',
  },
  anxiety: {
    label: 'Anxiety',
    icon: '💭',
    description: 'Increased worry, nervousness, or panic feelings',
  },
  headaches: {
    label: 'Headaches',
    icon: '🤕',
    description: 'More frequent or severe headaches and migraines',
  },
};

export const SEVERITY_LABELS = ['Mild', 'Moderate', 'Noticeable', 'Significant', 'Severe'] as const;

export const MENOPAUSE_STAGES = [
  { value: 'premenopause' as const, label: 'Premenopause', description: 'Regular periods, no menopause symptoms yet' },
  { value: 'perimenopause' as const, label: 'Perimenopause', description: 'Transition phase with changing hormones and symptoms' },
  { value: 'menopause' as const, label: 'Menopause', description: '12 months without a period' },
  { value: 'postmenopause' as const, label: 'Postmenopause', description: 'Years after your last period' },
  { value: 'unsure' as const, label: 'Not Sure', description: 'Still figuring out where I am in my journey' },
];
