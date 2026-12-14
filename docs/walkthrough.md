# Test the CineList refactor

[What changed](changes.md) · [All changed files](changed-files.md) · [18 screenshots](screenshots.md)

Open [CineList on localhost](http://localhost:8765/) on the computer running Flutter. The guest tour takes about five minutes. It does not require credentials or writes to an account.

If the server has stopped, run this from the project root with the existing Flutter environment configured.

```bash
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8765
```

## Guest tour

| Step | Action | What to check |
| --- | --- | --- |
| 1 | Wait for the splash animation, then select **Sign In**. | The welcome screen has a guest option. Sign-in opens with empty fields. [Startup screenshots](screenshots.md#startup-and-sign-in) |
| 2 | Open **Forgot Password?**, then choose **Cancel**. | The dialog closes without sending a reset email. Select **Continue as Guest**. |
| 3 | In **Discover**, select **Anime** and alternate between **All**, **Series** and **Movies**. | Results update with the filter. Look for TV badges on series. [Discover screenshots](screenshots.md#discover-and-filters) |
| 4 | Select **Sort** to open **Filter by Genre**. | Check the last row of options. In this run, the bottom navigation bar covered part of the sheet. Dismiss it by tapping the backdrop. |
| 5 | Open a series, go back, then open a film. | Compare season and episode information with the film runtime. [Details screenshots](screenshots.md#movie-and-tv-details) |
| 6 | Switch between **Watchlist**, **AI** and **Feed**. | Guests see sign-in prompts for personal lists and follows. The AI tab shows mood choices, prompts and the input bar. [Personal tabs](screenshots.md#personal-tabs) |
| 7 | Open **Community**, then **Polls**. | In this session the request failed. **Try Again** retried the request but did not restore data. [Observed error](screenshots.md#community-and-failed-requests) |
| 8 | Turn off **Device preview** in the upper-right corner. | Compare the wide Discover sidebar, details page and chat column with the phone screens. [Desktop screenshots](screenshots.md#desktop-layouts) |

## Additional checks with test accounts

Run these against a staging project. The rules in this workspace have only been tested locally. Posting a review makes it public on the configured project.

- **Draft recovery.** Open the rating form from a saved title. Enter a rating and note. A failed watchlist write should leave the text available and prevent the public post. The [widget test](../test/refactor_test.dart) simulates this failure without touching Firestore.
- **Review edits.** Edit an existing review that has replies and likes. Confirm its original author, creation time, reactions and comments remain. Open the reply sheet to see live replies.
- **Account isolation.** Start a chat on account A, sign out and enter account B. Check that no previous messages or late replies appear. Repeat with a guest chat. See [chat tests](../test/ai_chat_cubit_test.dart).
- **Community controls.** Check that previous notifications can be read and reputation stays unchanged. New notifications and score updates are paused. Only use the moderation panel with a designated staff account.

For an offline view of the review composer, use the [Linux Device Preview gallery](../tool/linux_preview.dart). It uses sample data and skips Firebase. Its screens are separate from the web captures.

## Repeat the automated checks

Run from the repository root. The emulator suite uses the demo project and requires the Firebase CLI, Java 21 and Node.js.

```bash
dart analyze
flutter test --no-pub
npm ci --prefix test/firestore
firebase emulators:exec --project demo-cinelist --only firestore 'npm --prefix test/firestore test'
```

See the [release audit](refactor-audit.md) for data compatibility and [credential migration plan](credential-protection.md) for the remaining API key risk.
