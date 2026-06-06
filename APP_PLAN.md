# LunaWell Menopause App — Product Plan

## Executive Summary

**LunaWell** is a comprehensive menopause health companion designed to empower women during perimenopause, menopause, and postmenopause. The app provides symptom tracking, health assessments, evidence-based education, and connections to menopause-informed healthcare professionals — all in one supportive, accessible platform.

---

## Problem Statement

Millions of women navigate menopause with limited support, fragmented information, and difficulty finding providers who understand their needs. Common challenges include:

- **Lack of awareness** — Many women don't recognize perimenopause symptoms or know what stage they're in
- **Symptom isolation** — Hot flashes, mood changes, and brain fog feel invisible and hard to discuss
- **Information overload** — Conflicting advice about hormone therapy, supplements, and lifestyle changes
- **Provider gaps** — Shortage of menopause-trained clinicians; long wait times for specialists
- **Data disconnect** — Symptom patterns aren't captured or shared effectively with healthcare teams

---

## Target Users

| Persona | Description | Primary Needs |
|---------|-------------|---------------|
| **Sarah, 47** | Perimenopausal, irregular periods, hot flashes | Understand what's happening, track symptoms, find a doctor |
| **Maria, 52** | Recently menopausal, severe symptoms | Manage symptoms, explore treatment options, mental health support |
| **Jennifer, 58** | Postmenopausal, focused on long-term health | Bone/heart health monitoring, preventive care, community |
| **Healthcare Provider** | OB/GYN, NP, or internist | Structured patient symptom data, efficient consultations |

---

## Core Features (MVP — Built)

### 1. Dashboard
- Personalized greeting and health overview
- 7-day symptom severity trend chart
- Most-tracked symptoms breakdown
- Recent symptom logs
- Health check score summary
- Quick-action shortcuts to all features

### 2. Symptom Tracker
- 12 common menopause symptoms with descriptions:
  - Hot flashes, night sweats, mood changes, sleep issues
  - Brain fog, joint pain, weight changes, vaginal dryness
  - Irregular periods, fatigue, anxiety, headaches
- 5-point severity scale (Mild → Severe)
- Date selection and optional notes
- Full symptom history with delete capability
- Local storage persistence

### 3. Menopause Health Check
- 7-question interactive assessment covering:
  - Age, menstrual patterns, hot flashes, sleep, mood, brain fog, physical changes
- Symptom impact score (0–100)
- Likely menopause stage determination (premenopause → postmenopause)
- Personalized recommendations based on results
- Historical check tracking

### 4. Learn & Resources
- 6 evidence-based articles:
  - Understanding Perimenopause
  - Managing Hot Flashes
  - Bone Health During Menopause
  - Heart Health in Menopause
  - Mental Health & Menopause
  - Hormone Therapy Guide
- Category filtering (Basics, Symptoms, Health, Wellbeing, Treatment)
- Crisis support resources (988, Crisis Text Line)
- Medical disclaimer on all content

### 5. Healthcare Professional Connection
- Provider directory with 6 sample specialists:
  - Menopause endocrinologists, nurse practitioners, psychologists, nutritionists
- Search by name, specialty, or location
- Telehealth filter
- Provider profiles with ratings, bio, availability
- Appointment request flow (telehealth or in-person)
- Appointment history tracking

---

## Architecture

```
┌─────────────────────────────────────────────────────┐
│                    LunaWell App                      │
├──────────┬──────────┬──────────┬──────────┬─────────┤
│Dashboard │ Tracker  │ Health   │ Resources│Providers│
│          │          │ Check    │          │         │
├──────────┴──────────┴──────────┴──────────┴─────────┤
│              React + TypeScript (Vite)               │
├─────────────────────────────────────────────────────┤
│         Local Storage (MVP) → API (Future)           │
└─────────────────────────────────────────────────────┘
```

**Current Stack:** React 19, TypeScript, Vite, Tailwind CSS v4, React Router, Recharts

---

## Roadmap

### Phase 1: MVP (Complete)
- [x] Symptom tracking with local persistence
- [x] Health check questionnaire
- [x] Educational content library
- [x] Provider directory with booking flow
- [x] Responsive dashboard with charts
- [x] Mobile-friendly navigation

### Phase 2: User Accounts & Backend
- [ ] User authentication (email, Google, Apple Sign-In)
- [ ] Cloud data sync across devices
- [ ] User profile with menopause stage, goals, medications
- [ ] PostgreSQL database + REST/GraphQL API
- [ ] HIPAA-compliant data storage

### Phase 3: Enhanced Tracking
- [ ] Period/cycle tracking with predictions
- [ ] Medication and supplement logging
- [ ] Sleep quality tracking integration
- [ ] Wearable device sync (Apple Health, Fitbit, Oura)
- [ ] Trigger identification (food, stress, weather correlations)
- [ ] Exportable PDF reports for doctor visits

### Phase 4: Healthcare Integration
- [ ] Real provider network integration (Zocdoc, Healthgrades APIs)
- [ ] Telehealth video visits (Twilio/Daily.co)
- [ ] Secure messaging with providers
- [ ] EHR integration for symptom data sharing
- [ ] Insurance verification
- [ ] Prescription management

### Phase 5: Community & AI
- [ ] Anonymous community forums and support groups
- [ ] AI-powered symptom insights and pattern detection
- [ ] Personalized content recommendations
- [ ] Chatbot for common menopause questions
- [ ] Multilingual support (Spanish, French, Mandarin)

### Phase 6: Advanced Health
- [ ] Lab result tracking (hormone panels, bone density, lipids)
- [ ] Treatment plan builder with provider collaboration
- [ ] HRT dosage tracking and reminders
- [ ] Preventive screening reminders (mammogram, colonoscopy, DEXA)
- [ ] Partner/family education resources

---

## Monetization Strategy

| Model | Description |
|-------|-------------|
| **Freemium** | Core tracking and education free; premium features ($9.99/mo) |
| **Premium** | Advanced analytics, PDF reports, priority provider matching |
| **B2B** | Employer wellness programs, health system partnerships |
| **Provider SaaS** | Dashboard for clinicians to view patient symptom data ($49/mo) |

---

## Compliance & Safety

- **HIPAA compliance** required before handling real health data
- **FDA guidance** — App positioned as wellness/education tool, not a medical device
- **Medical disclaimers** on all health content and assessments
- **Crisis resources** prominently displayed for mental health support
- **Data privacy** — GDPR/CCPA compliant; user data ownership and deletion rights
- **Content review** — All articles reviewed by board-certified physicians

---

## Success Metrics

| Metric | Target (Year 1) |
|--------|-----------------|
| Monthly Active Users | 50,000 |
| Symptom entries per user/month | 15+ |
| Health checks completed | 30% of users |
| Provider appointments booked | 5% of users |
| User retention (30-day) | 40% |
| App Store rating | 4.5+ stars |
| NPS score | 50+ |

---

## Competitive Landscape

| App | Strengths | LunaWell Differentiator |
|-----|-----------|------------------------|
| **Balance** | Hormone tracking, community | Deeper provider integration |
| **Caria** | AI coaching, symptom tracking | Evidence-based content library |
| **MenoLabs** | Supplement focus | Comprehensive health check + specialist network |
| **Flo** | Period tracking, large user base | Menopause-specific focus and expertise |

---

## Design Principles

1. **Warm & supportive** — Calming color palette, empathetic language, no medical jargon
2. **Evidence-based** — All content sourced from clinical guidelines (NAMS, ACOG, BMJ)
3. **Privacy-first** — Sensitive health data treated with utmost care
4. **Accessible** — WCAG 2.1 AA compliance, readable fonts, screen reader support
5. **Actionable** — Every insight leads to a clear next step (track, learn, or connect)

---

## Getting Started (Development)

```bash
cd menopause-app
npm install
npm run dev
```

See [menopause-app/README.md](menopause-app/README.md) for full development documentation.
