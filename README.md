# SAT Vocab — Learn by Listening (Work in Progress)

[![TestFlight](https://img.shields.io/badge/Try_on_TestFlight-007AFF?style=for-the-badge&logo=apple&logoColor=white)](https://testflight.apple.com/join/4CnVskKE)
![Beta Users](https://img.shields.io/badge/Beta_Users-80-2ea44f?style=for-the-badge)
![Platform](https://img.shields.io/badge/Platform-iOS-black?style=for-the-badge&logo=apple)
![Swift](https://img.shields.io/badge/Swift-F05138?style=for-the-badge&logo=swift&logoColor=white)
![Gemini](https://img.shields.io/badge/Google-Gemini-8E75B2?style=for-the-badge&logo=googlegemini&logoColor=white)

An **iOS app covering 1,000 SAT vocabulary words in 25 weeks** through AI-generated, podcast-style audio lessons, Gen Z–relatable topics, and interactive vocabulary exercises strategically scheduled for long-term memory retention.

Currently in beta with **80 users and 40 student testing sessions**, with ongoing development informed by user surveys and A/B testing.

### 📲 [Download the iOS Beta through TestFlight](https://testflight.apple.com/join/4CnVskKE)

## 📱 App Preview

| Home | Audio Lesson | Vocabulary Exercises | Achievements |
|:---:|:---:|:---:|:---:|
| <img src="./screenshots/IMG_0535.webp" width="220"> | <img src="./screenshots/IMG_0536.webp" width="220"> | <img src="./screenshots/IMG_0537.webp" width="220"> | <img src="./screenshots/IMG_0538.webp" width="220"> |

---

## The Problem

Learning hundreds of unfamiliar vocabulary words is one of the most repetitive aspects of SAT preparation. Traditional flashcards and vocabulary lists require sustained motivation, provide limited contextual exposure, and often encourage short-term memorization.

Students already balance school, extracurricular activities, sports and social commitments. Finding additional time for repetitive vocabulary drills makes consistent preparation difficult.

**What if students could learn SAT vocabulary through the same type of content they enjoy consuming in their free time?**

SAT Vocab brings vocabulary preparation into everyday routines, allowing students to learn while commuting, walking, exercising or relaxing.

---

## 🎧 Making Vocabulary Fun

Each lesson introduces **10 new SAT words** through a conversational, podcast-style episode built around a topic students can relate to.

Vocabulary is embedded into engaging narratives, contemporary references, humor and memorable examples, helping students associate unfamiliar words with meaningful situations.

The curriculum spans **20 distinct themes**, including:

| | |
|---|---|
| 🎬 Pop Culture | 🏀 Sports |
| 📱 Technology & Innovation | 🧠 Mental Health |
| 🚀 Space & Astronomy | 😴 Sleep |
| 💪 Fitness & Nutrition | 🌎 Climate & Sustainability |
| 💭 Philosophy & Ethics | 🔬 Women in STEM |

### Personalized Listening Experience

- **Interactive vocabulary tracking** — Follow each word as it is introduced during playback.
- **Word-level navigation** — Tap any vocabulary word to revisit its explanation.
- **Adjustable playback speed** — Learn at a comfortable pace.
- **Background playback** — Continue listening with the phone locked.

---

## 🧠 Designed for Long-Term Retention

The learning experience combines contextual exposure, active recall and spaced repetition to help students retain vocabulary beyond the initial lesson.

### 1. Listen

Encounter new vocabulary through themed audio lessons, contextual examples and conversational explanations.

### 2. Recall

Answer interactive vocabulary questions immediately after listening. Receive instant feedback and definitions, with incorrectly answered questions returning later in the session with shuffled answer choices.

### 3. Reinforce

Previously learned vocabulary resurfaces at scheduled intervals through daily exercises, weekend reviews and dedicated review weeks.

### 4. Stay Motivated

Build daily streaks, unlock lessons, earn rewards and share personalized achievement cards with friends and family.

---

## 📅 The 25-Week Learning Plan

| Curriculum | Structure |
|---|---:|
| Total vocabulary words | **1,000** |
| Audio lessons | 100 |
| Words per lesson | 10 |
| Unique weekly themes | 20 |
| New words per content week | 50 |
| Content weeks | 20 |
| Dedicated review weeks | 5 |
| Total duration | 175 days |

Each five-week cycle introduces 200 new words over four weeks, followed by a dedicated review week.

| Schedule | Learning activity |
|---|---|
| Monday–Friday | 10 new words per day + scheduled recall |
| Saturday | Selective review of previously learned words |
| Sunday | Cumulative weekly review |
| Every fifth week | Comprehensive review of the previous 200 words |

The question format and review cadence are designed to strengthen memory retrieval through repeated exposure at strategically spaced intervals.

---

## 🏆 Gamification & Engagement

Maintaining consistency over 25 weeks is just as important as introducing new vocabulary.

- 🔥 **Daily streaks** encourage consistent study habits.
- 🎁 **Prizes and coupons** provide additional learning incentives.
- 🏆 **Achievement tracking** recognizes individual milestones.
- 📤 **Shareable achievement cards** encourage social accountability.
- 📈 **Progress tracking** visualizes vocabulary coverage and curriculum completion.

---

## 🚧 Current Development & Roadmap

SAT Vocab is currently in active development and available for beta testing through [Apple TestFlight](https://testflight.apple.com/join/4CnVskKE).

Early user surveys and A/B testing indicate that engaging storytelling and relatable lesson topics improve student engagement.

Based on these findings, the next development priorities include:

- **Greater topic diversity** — Expand beyond the existing 20 themes to accommodate a wider range of student interests.
- **Story-driven vocabulary lessons** — Incorporate more humor, compelling narratives and contemporary cultural references.
- **Continued A/B testing** — Evaluate how different storytelling formats, lesson topics and question cadences influence engagement and vocabulary retention.

The long-term goal is to make vocabulary preparation both entertaining and educationally effective.
---
## ⚙️ Technical Overview

| Component | Technology |
|---|---|
| Native iOS application | Swift, SwiftUI |
| Audio playback | AVFoundation, MediaPlayer |
| AI-generated lesson scripts | Google Gemini |
| Neural speech synthesis | Google Cloud Text-to-Speech, Chirp 3 HD |
| Content generation pipeline | Python |
| Curriculum & review scheduling | JSON-based 175-day learning plan |
| Interactive audio navigation | Word-level section timestamps |
| Beta distribution | Apple TestFlight |

A custom Python pipeline generates themed lesson scripts, synthesizes audio using four neural voice profiles and produces vocabulary-section timestamps for interactive playback.

Lessons are generated in advance and packaged for local playback, eliminating the need for real-time generative AI inference during study sessions.

---

## 📲 Try the App

Interested in making SAT vocabulary preparation more enjoyable?

**[Join the iOS Beta on TestFlight →](https://testflight.apple.com/join/4CnVskKE)**

Feedback and suggestions are welcome!

---

## 👨‍💻 Developer

**Steven Cho**  
ETH Zürich · Electrical Engineering and Information Technology  
Harvard University · Electrical Engineering

[GitHub](https://github.com/stevencho24)
