# CineList audit and release notes

## What changed

All 17 screen files now declare just their route widget and, where needed, the corresponding state. Layout composition, navigation and screen lifecycle remain there. Feature widgets, dialogs, sheets, feed models and statistics calculations have separate files. The screen structure test checks for extra widget declarations and widget-returning helpers.

| Area | Result | Remaining considerations |
| --- | --- | --- |
| Accessibility and feedback | Mobile text scaling follows system preferences. The review composer fits narrow widths, wraps labels, names rating buttons and preserves drafts after failed watchlist writes. Stream errors have retry actions on moderation, poll and reply screens. | Larger text can still affect screens outside the tested flows. A public post can fail after a private save. The two writes are independent. |
| Reviews | Edits update rating, comment and spoiler status only. Moderation reports must reference the actual review. Untrusted verification and reply totals are ignored. | Reply labels request counts for mounted cards and refresh after local changes. The reply sheet uses a live stream. Remote changes to counts may require reopening the feed. Monitor aggregation read volume. |
| Community | Rules limit reactions and challenge joins to the caller. Existing reputation stays visible. New reputation changes and notification creation are paused. Old notification reads, mark-as-read and owner deletion remain permitted. | Review cooldowns, daily caps and attribution beyond the authenticated UID still need trusted server enforcement. Public profile names and avatars are user-supplied. |
| Account privacy | Chat history is keyed by UID. Guest chats stay in memory. Switching accounts cancels pending streams. | Unattributed old chat data is left unread. Local Hive storage is not encrypted by this change. Public profile documents include following lists for the public follower UI. Keep private preferences in owner-only storage. |
| Media identity | TMDB movie and TV IDs are separate in the watchlist, review editor, feed, collection links and published snapshots. Published lists compare contents before syncing. | Existing records with no trustworthy type retain the historical movie interpretation. Previously overwritten data cannot be reconstructed from an ID. |

## Data compatibility and rollout

- Movie document IDs stay numeric. TV documents use `tv_<id>`. Review IDs append `_<uid>`. Collection references use positive movie IDs and negative TV IDs. Remote TMDB requests always use positive IDs and a separate type.
- After the updated rules are live, the new client can transactionally move an owner's explicitly typed legacy TV watchlist item and associated collection references on a server-backed read. Existing destinations are never overwritten. Conflicting pairs need manual reconciliation. Back up affected data and test on staging before rollout. No production migration was executed during development.
- Firestore rules cannot redact individual fields on reads. Audit legacy public documents for unexpected fields before rollout. The new field restrictions apply to writes. Existing public profiles, reviews, comments, reactions, polls and curated lists remain publicly readable.
- Test rules and clients together in staging, including old client behavior. Coordinate the rules release with a client update. Old versions attempting reputation, counter or notification writes may receive permission errors. Monitor permission denials, failed review saves, migration conflicts and document reads. Avoid rolling back to permissive rules.
- Bloc versions resolve to `bloc 9.2.2`, `flutter_bloc 9.1.2` and `bloc_test 10.0.1` under Dart 3.13.7. The newer patches shown in the IDE require Dart 3.14 or later.

## Verification

- Static analysis and 88 Flutter tests passed. The review layout was exercised at 320, 360, 390, 768, 1024 and 1440 logical pixels with 140% text, long titles and keyboard insets.
- Six Firestore Emulator scenarios passed against an isolated demo project. They cover ownership, reactions, replies, staff moderation, reports, reputation, notifications, privacy, suspensions and media keys.
- Linux Device Preview exercised the welcome page, splash animation and personal and community review forms offline. The gallery uses sample data and skips Firebase. It does not test real authentication, remote provider calls, production rules, physical devices or release builds.
- The highest remaining release risk is bundled provider credentials. See the [server migration plan](credential-protection.md).
