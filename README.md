# Droplet

**Building better hydration habits, one drop at a time.**

Droplet is a Flutter app I built to make drinking enough water feel simple, visual, and actually fun to keep up with. Most hydration apps feel like a boring calculator or an annoying alarm clock, so I wanted to build something I’d genuinely enjoy opening every day—pairing a clean navy-and-cyan UI with an animated water tank, smart reminders, and lightweight gamification.

## Why I Built It
We all know we should drink more water, but when work or studies get busy, it’s the first thing we forget. And even when you download a tracker, logging plain numbers gets repetitive fast. Droplet is my take on fixing that: quick logging, clear visual feedback, and small rewards that keep you coming back.

## What’s Inside
- **Live Hydration Dashboard:** See how close you are to your daily goal at a glance with an animated water tank that fills up as you log drinks.
- **Quick & Custom Logging:** Tap predefined cup sizes, add your own custom cups, set a default size, and browse your drink history whenever you want.
- **Smart Reminders & Quiet Hours:** Gentle nudges to drink water throughout the day, with Quiet Hours so you aren’t getting pinged while sleeping or trying to focus.
- **Stats & History:** A simple look back at your past intake so you can actually spot your daily habits and stay consistent.
- **Gamification & Rewards:**
  - **XP & Levels:** Hitting your daily goal earns 25 XP, and every 100 XP levels you up (calculated straight from your hydration history).
  - **Streaks:** Keep your streak alive with milestones at 3, 7, 14, and 30 days.
  - **Achievements:** Unlock badges like *First Drop*, *3-Day Flow*, *Week of Wins*, and *Hydration Hero*.
  - **Celebrations:** Reward pop-ups and confetti animations when you hit a milestone.
- **Local Persistence:** Everything—logs, goals, and preferences—stays saved locally on your device.

## Tech Stack & Layout
Built with **Flutter** and **Dart** in VS Code, using Git for version control.

```text
lib/
├── models/     # Hydration data, reminder schedules, and reward logic
├── screens/    # Dashboard, stats, settings, onboarding, cup sizes & reminders
├── services/   # Local storage and notification handling
├── theme/      # Centralized navy-and-cyan theme
└── widgets/    # Reusable cards, water tank animation, gamification & reward UI