# Product

<!-- impeccable:product-schema 1 -->

## Platform

ios

<!-- Inferred, not confirmed: the app is Flutter with its own design system, shipped today as a home-screen web app on iPhone (the :8446 preview) and also built for Android and Linux. iOS is the device the owner holds, so HIG structure rules apply; the platform is recorded as ios until the owner says otherwise. -->

## Users

Staff of a tattoo and piercing studio (owner, artists, front desk), right to left, Hebrew. They use it on a phone, one-handed, between clients, often with a hand in a glove or a customer waiting. Jobs: answer customers on WhatsApp, see and move appointments, follow a project from first enquiry to paid, collect what is owed, and know what changed since they last looked. (Inferred from the repository and mock data; confirm.)

## Product Purpose

Inkmind Companion is the staff side of the Inkmind server: customers talk to a WhatsApp bot, the bot opens projects and appointments, and the companion is where staff take over, decide and get paid. Success is a staff member who can clear what needs them in a minute and put the phone away.

## Positioning

A studio tool, not a CRM: every list answers "what needs me now" before "what exists".

## Operating Context

Short glances, several times a day, on a phone at the counter or in a pocket between sessions. Notifications are the entry point (new customer message, appointment booked or cancelled, bot needs setup). Lists are long and repeat the same shape, so scanning speed matters more than decoration.

## Capabilities and Constraints

Hebrew only, right to left. Light and dark themes. Design system tokens and components live in `lib/theme` and `lib/ui` (Penpot library, Widgetbook); screens use those, never raw values. Typefaces: Secular One for headings, amounts and labels (weight 600 and up), Heebo for body text (both OFL, in `assets/fonts`). No server push yet. The preview is served from `companion/build/web_mock` by `companion-wt/build_preview.sh`.

## Brand Commitments

Ink Mind Tattoo brand: navy primary, the brain-and-face line logo, Secular One + Heebo.

## Evidence on Hand

Mock data in `assets/mock/` (customers, projects, notifications, chats). No usage data or real customer quotes.

## Product Principles

1. A list row is a decision, not a record: the one thing that needs attention is the loudest thing on it.
2. Say a count once. A number that appears in the header, the tab and the row is noise.
3. Chrome that stays on screen must earn its height; filters and prompts scroll away with the content.
4. Quiet by default, colour only where it means something (unread, owed, danger).

## Accessibility & Inclusion

Touch targets of at least 44 pt, text contrast of 4.5:1, Dynamic Type friendly layouts, right-to-left correct in every row. (Platform standard, not a stated owner requirement.)
