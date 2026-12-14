# CineList in the running web app

[Walkthrough](walkthrough.md) · [Changes](changes.md) · [File inventory](changed-files.md)

These 18 screenshots came from the [local Flutter web session](http://localhost:8765/) on 14 December 2026. I used a separate guest session in Chromium. The phone captures show Device Preview’s iPhone 13 preset. The desktop captures show the same app with the simulated device turned off. Select a screenshot to open the original PNG.

## Startup and sign-in

The splash capture shows the animated loader during startup. The ring and shimmer now live in separate files. The preview controls on the right belong to the debug environment.

[![Splash animation loading in Device Preview](screenshots/splash.png)](screenshots/splash.png)

| Welcome | Sign in | Reset password |
| --- | --- | --- |
| [![Welcome page and guest link](screenshots/welcome.png)](screenshots/welcome.png) | [![Empty sign-in form](screenshots/auth.png)](screenshots/auth.png) | [![Reset password dialog](screenshots/forgot.png)](screenshots/forgot.png) |
| The top bar, introduction and showcase are separate widgets. | The sign-in form stays on its route. | The reset form has its own dialog. No email was sent. |

## Discover and filters

| Trending | Anime series | Genre selector |
| --- | --- | --- |
| [![Trending titles and search](screenshots/trending.png)](screenshots/trending.png) | [![Series filter selected under Anime](screenshots/anime-series.png)](screenshots/anime-series.png) | [![Genre sheet opened from Sort](screenshots/genre-sheet.png)](screenshots/genre-sheet.png) |
| The featured carousel and poster grid use extracted components. | The blue TV labels distinguish series from films. | **Sort** opens **Filter by Genre**. The floating navigation bar overlaps the sheet’s lower area in this capture. |

## Movie and TV details

| Movie | TV series |
| --- | --- |
| [![Spirited Away with release year and runtime](screenshots/details.png)](screenshots/details.png) | [![Chibi Maruko-chan with season and episode counts](screenshots/tv.png)](screenshots/tv.png) |
| The film shows a runtime and streaming options. | The series shows seasons and episodes. |

Both use the same details route. The [identity regression test](../test/refactor_test.dart) checks the separate storage keys for a movie and a TV series with the same numeric ID.

## Personal tabs

| Watchlist | CineList AI | Following feed |
| --- | --- | --- |
| [![Watchlist guest prompt](screenshots/watchlist.png)](screenshots/watchlist.png) | [![AI moods, suggested prompts and message input](screenshots/ai.png)](screenshots/ai.png) | [![Following feed guest prompt](screenshots/feed.png)](screenshots/feed.png) |
| A guest can sign in, create an account or go to Discover. | The prompt list, mood picker and input bar are separate widgets. | The guest prompt offers a path to Community. |

## Community and failed requests

| Community | Polls after retry |
| --- | --- |
| [![Community guest view with Reviews, Lists and Ranks](screenshots/community.png)](screenshots/community.png) | [![Polls error with Try Again button](screenshots/polls-retry.png)](screenshots/polls-retry.png) |

The guest session showed a sign-in prompt. Opening **Polls** produced an error, and selecting **Try Again** returned to the same error. The UI now distinguishes a failed fetch from an empty poll list. The cause of the failure is unconfirmed.

## Desktop layouts

The welcome page places its introduction and feature list side by side.

[![Desktop welcome page](screenshots/desktop-welcome.png)](screenshots/desktop-welcome.png)

Discover uses a sidebar and a wider carousel. Compare it with the bottom navigation in the phone view.

[![Desktop Discover with sidebar and featured title](screenshots/desktop-discover.png)](screenshots/desktop-discover.png)

The movie details page keeps the watchlist actions at the bottom and groups providers by availability.

[![Desktop movie details and streaming options](screenshots/movie-wide.png)](screenshots/movie-wide.png)

The AI composer remains at the bottom of a centered chat column.

[![Desktop AI with five mood choices](screenshots/ai-wide.png)](screenshots/ai-wide.png)

## Coverage limits

The captures show the current UI only. No historical screenshots were available for comparison. The session did not access a private watchlist, review editor, notifications, profiles, cinema statistics, verification flow or staff panel. The [walkthrough](walkthrough.md) explains how to check additional flows with the appropriate access.
