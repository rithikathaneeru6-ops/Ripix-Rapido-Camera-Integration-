# Ripix: Rapido Camera Integration

Peer-to-peer campus photography marketplace module focused on **low-latency photo scheduling and camera resource management**.

> **Status:** Design / planning stage. This repository currently holds the project specification; implementation code has not been added yet.

## Summary

Ripix connects students who want affordable photos with talented student photographers on the same campus. This module, "Rapido Camera", covers quick on-the-spot mini-shoots: finding an available photographer, booking a slot, and managing shared camera resources.

## Key Features (planned)

- **P2P matching:** pair clients with available photographers by location and time.
- **Rapido Camera workflow:** quick-scheduling flow for on-the-spot mini-photoshoots with instant previews.
- **Campus safety model:** verified student-to-student interactions only.

## Tech Stack (planned)

| Layer | Choice |
|---|---|
| Frontend | React + Vite |
| Backend | Node.js (booking state and matching) |
| Analytics | Python (user-interest and project metrics analysis) |

## Architecture Notes

```
Client (React/Vite)  -->  Booking & Matching API (Node.js)  -->  Data store
                                      |
                                      +--> Analytics scripts (Python)
```

The data store is not yet chosen. The design priority is low-latency matching and immediate scheduling.

## Setup & Run

Not applicable yet: no runnable code is committed. Commands will be added here once the frontend and backend are in place:

```bash
# frontend (planned)
# npm install && npm run dev

# backend (planned)
# npm install && npm start
```

## Screenshots

_Placeholder: add screenshots to `docs/screenshots/` and link them here._

## Live Demo

_Placeholder: add URL once deployed (e.g., Vercel/Netlify)._

## Motivation

Professional photography is expensive for students. Ripix lets student creators build portfolios while giving peers affordable visual content.
