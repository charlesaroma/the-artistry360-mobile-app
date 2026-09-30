# 06 — Account (agreed 30 Sep 2026)

**Built 30 Sep 2026** (step 7). **Rule:** the Account tab is the one place for **account settings** (kept on the server, the same on web and app) and **app settings** (kept on this phone). Everything happens **inside the app**. There are no links to the website. Built in step 7, with payments in the step after 5 (`01-app-plan.md`, section 2).

## Header

The member's initials, name, email or phone, and a plan badge ("Premium · renews 23 Oct").

## Sections

| # | Section | What's in it |
|---|---|---|
| 1 | **Membership and payments** | Current plan: status, price, renewal or end date, and where it was bought (App Store, Google Play, website). **See plans:** choose, upgrade or downgrade (plans and prices from the Studio). **Cancel:** see below. **Resume** a cancelled plan before it ends. **Films you've bought:** pay-per-view, with rental expiry if films are rented. **Payment history** with receipts. **Restore purchases** (Apple requires it). |
| 2 | **Profile and sign-in** | Name. **Email:** password, then a 6-digit code to the new address; the old address is told. **Phone:** add or change, confirmed by code. **Password:** change it (other devices are signed out), or set one if you joined with Google, Apple or phone. **Connected sign-ins:** Google and Apple, connect or disconnect; you can never remove your last way in. |
| 3 | **Devices** | Phones and browsers signed in, with the last active time; sign out one, or everywhere. |
| 4 | **Playback** (this phone) | Auto next, auto skip intro, subtitles on, data saver, **stream on Wi-Fi only**, **subtitle size** (small, medium, large). |
| 5 | **Notifications** | Push toggles: new releases, reminders (live classes, SRS E-04), account and billing (can't be turned off). Follows the phone's permission; asks for it the first time one is turned on. |
| 6 | **Viewing activity** | Watched titles and your ratings; remove one or clear all. |
| 7 | **Privacy and data** | **Delete account** (App Store rule 5.1.1(v)): type DELETE to confirm. With an App Store or Google Play subscription, first tell the member to cancel it there, or the store keeps charging (Apple requires the warning). |
| 8 | **Help** | FAQ in the app; contact support (WhatsApp, email); report a problem (sends the app version and device). |
| 9 | **Legal** | Terms, Privacy, Refunds, Community guidelines, Copyright, Cookies & Ads, **shown in the app** from the same text as the website (`GET content/legal/:doc`; bundled copy as the fallback). |
| 10 | **About** | App version, open-source licences. |
| 11 | **Sign out** | |

**Cancelling a subscription:**
- **Bought in the app:** only Apple or Google can cancel it (their rules). The button opens the store's own manage-subscription screen from inside the app: StoreKit's sheet on iOS, and the Play subscriptions screen on Android. These are the stores' screens, not our website.
- **Bought on the website:** we control that billing, so it cancels in the app (`POST payments/subscription/cancel`), with confirmation and the end date.

**Not in the app:** voting and the academy. They stay on theartistry360.com and aren't mentioned in the app (the SRS's E-06 link-outs are dropped).

## Security

- **Re-check before sensitive changes.** Email, password, phone, connected sign-ins, delete account and sign out everywhere ask for the password, or a code for accounts without one. The server enforces this; the app only asks.
- **Rate limits** on every code and verify endpoint.
- **An email to the member after every security change,** with "wasn't you? contact support".
- **Codes and tokens are never logged or kept in the app** beyond the request.

## API to add (website repo `docs/17-api-server.md`)

| What | Endpoint |
|---|---|
| Change email | `POST auth/me/email` → code to the new address; `POST auth/me/email/verify` |
| Change phone | `POST auth/me/phone` → SMS code; `POST auth/me/phone/verify` |
| Connected sign-ins | `GET auth/me/providers`, `POST auth/me/providers/google|apple`, `DELETE auth/me/providers/:provider` |
| Devices | `GET auth/sessions`, `DELETE auth/sessions/:id`, `POST auth/sessions/revoke-all` |
| Payments | `GET payments/history`, `POST payments/subscription/cancel`, `POST payments/subscription/resume` (website billing only) |
| Delete account | `POST auth/me/delete` `{ password?, confirm: "DELETE" }` |
| Report a problem | `POST support/reports` `{ message, diagnostics }` |
| Notifications | `GET/PUT me/notification-preferences`, `POST me/devices` (push token) |
| Legal and help | `GET content/legal/:doc`, `GET content/faq` |
