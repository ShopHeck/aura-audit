# App Store Review Notes Draft

Aura Audit is an entertainment app that generates fictional, humorous vibe reports from user-submitted selfies.

It does not evaluate attractiveness, identity, protected traits, health, psychology, intelligence, or real-world character. Users are instructed to upload only themselves or images they have permission to use.

The app has no public feed, public voting, leaderboard, or hot-or-not ranking. Selfies are sent through the Aura Audit backend only to generate the requested result. Raw image bytes are not written to the app database or included on the share card.

Aura Journey saves generated reading text, palette colors, timestamps, and side-quest completion in app-private storage on the device. It never journals the selfie. Users can permanently clear this local history from Settings.

The current build does not display advertising and does not offer in-app purchases. Future monetization work remains gated behind separate implementation and App Store configuration.

If the live audit service is unavailable, the app uses a safe local fallback so the core review path remains usable.
