# RealTube

**An Android TV YouTube client that keeps AI-generated videos off your screen.**

RealTube is an unofficial fork of [SmartTube](https://github.com/yuliskov/SmartTube) by yuliskov.
It is not made, endorsed or supported by the SmartTube developer — please don't report RealTube issues to SmartTube.

## What it adds

Settings → General → **Hide content**. The first time you open RealTube, a welcome screen lets you pick the main options. Settings marked ✔ are on by default.

| Setting | What it does |
|---|---|
| ✔ Hide AI-generated content (keywords) | Hides videos whose title, description or channel name marks them as AI-made ("AI generated", "made with Sora/Veo", "#aiart", …) |
| ✔ Hide channels on community AI lists | Downloads public lists of confirmed AI channels (about 93,000 channels, matched by channel ID, refreshed every 12 hours) and hides those channels everywhere |
| ✔ Also catch channels that are probably AI | Adds the AiSList warn list and channels that several RealTube users reported |
| ✔ Check YouTube's AI label and the description when a video plays | If YouTube labels the video "Altered or synthetic content", or the description says it was made with AI, the channel is hidden and the video skipped |
| ✔ Check viewer comments when a video plays | Flags the channel if many top comments say the video is AI |
| ✔ Flag new or mass-uploading channels | Reads the channel's small RSS feed (creation date and last 15 uploads) and tags channels that post 6+ videos a day, or are under a year old and post 3+ a day; verified channels are skipped |
| Check home feed videos in the background | Checks feed videos for YouTube's AI label before you play them (at most 20 an hour; off by default because slower devices may stutter) |
| Hide "probably AI" videos instead of tagging them | Off by default: probable AI gets an **AI?** tag in its title instead of disappearing |
| Hide Shorts from channels you don't follow | Optional |
| Help find new AI channels | Off by default. Sends the IDs of channels that are on no list to RealTube's AI checker (no account or viewing data, at most 150 a day). The checker reads the channel's public feed and asks an AI model whether it looks like an AI content farm; channels it flags are tagged for every RealTube user |
| ✔ Tell YouTube "Don't recommend channel" for channels RealTube hides | Sends YouTube's own feedback (once per channel, at most 30 an hour, only when signed in) so your recommendations get cleaner over time. You can clear it in YouTube's history settings. |
| ✔ Never filter channels I subscribe to | RealTube learns your subscriptions from the Subscriptions feed |
| Recently hidden by RealTube | Shows what was hidden and why; pick a channel to bring it back |
| Filter status | Shows whether the AI lists loaded, how many videos were checked and hidden, recent events, and a button to reload the lists |

In any video's menu:
- **Report channel as AI** – one click: hides the channel and sends it to the community list for review (no account needed)
- **Mark channel as AI** / **Mark only this video as AI**
- **Not AI – always show this channel** – fixes a wrong hide on your device and tells the reviewers
- **Why is this tagged "AI?"** – on tagged videos

Also: separate app ID (`org.realtube.tv`) so it installs next to SmartTube, crash reporting and analytics turned off, in-app updates from this repository, and settings can be restored from SmartTube backups.

## Blocking AI is an ongoing effort — help us
New AI channels appear every day, and no filter can catch them all on its own. RealTube's lists are kept up to date by its users and reviewers, so if you see something that looks AI-generated, please send it in:

- **In the app:** open the video's menu and choose **Report channel as AI**. That's it — the channel disappears for you right away and goes to a reviewer.
- **On GitHub:** open an issue with the **Report AI channel or video** form in [youtube-ai-channel-list](https://github.com/mytmoto/youtube-ai-channel-list/issues/new/choose). You can submit a channel, or just a single video you think is AI.

Every report is reviewed by a person before anything is added. Channels that mainly publish AI-generated content are added to the list, and every RealTube user picks up the change automatically within 12 hours. If a channel was hidden by mistake, press **Not AI** in its menu: it shows again for you right away, and once a reviewer agrees it shows for everyone.

## Limits
- No filter catches every AI video; YouTube doesn't mark them in video lists. Name matching against community lists can hide a few real channels with generic names; use **Not AI** to bring them back.
- The comment and upload checks are new; they only tag videos unless you choose to hide "probably AI" content.
- Tested mainly on Nvidia Shield.

## Install
Pick the APK for your device from [`download/`](download) (checksums in [SHA256SUMS.txt](download/SHA256SUMS.txt)):
- **[RealTube_32.99.7_arm64-v8a.apk](download/RealTube_32.99.7_arm64-v8a.apk)**: Nvidia Shield and most newer devices
- **[RealTube_32.99.7_armeabi-v7a.apk](download/RealTube_32.99.7_armeabi-v7a.apk)**: older or budget TV boxes and sticks, Fire TV, Chromecast with Google TV, and phones (many phones only accept this one). If you're unsure, this one runs almost everywhere.

Install it with a file manager (allow "Unknown sources" for it) or from a PC: `adb install -r <file>.apk`.

**Updates:** RealTube checks for new versions itself (Settings → About → Check for updates) and offers to install them. Your settings are kept.

## Privacy
RealTube has no analytics, no tracking and no crash reporting. Besides YouTube itself (as in SmartTube), it only connects to:
- **raw.githubusercontent.com** – to download the community AI channel lists (at most every 12 hours) and to check for RealTube updates
- **www.youtube.com** – to read public pages when the matching checks are on: a channel's RSS feed (age and upload rate), a video's page (AI label, description, top comments), a channel's Videos tab (upload pattern), and feed videos in the background
- **ai-channel-list-relay.mytguy.workers.dev** – only when you press *Report channel as AI* or *Not AI*, or (if you turned on *Help find new AI channels*) to ask the AI checker about a channel ID. Reports send the channel ID, channel name, the video ID and a random install ID (used only to stop spam; it isn't linked to you or your Google account). The relay files the report as a public GitHub issue for review.

Your marks, "Not AI" choices and learned subscriptions stay on your device.

## Build it yourself
RealTube is SmartTube 32.99 plus small hooks in [`patches/`](patches) and the filter in [`src/java`](src/java). To rebuild from an official SmartTube APK, see [`build.sh`](build.sh) (needs a JDK, [apktool](https://github.com/iBotPeaches/Apktool), [uber-apk-signer](https://github.com/patrickfav/uber-apk-signer) and `dx.jar` from the [dex2jar](https://github.com/pxb1988/dex2jar/releases) release's `lib/` folder). The version is SmartTube's plus [`patches/BUILD`](patches/BUILD), e.g. 32.99.2.
Signing keys are never stored in this repository.

## Credits
- [SmartTube](https://github.com/yuliskov/SmartTube) by yuliskov (MIT) — the whole app this is built on.
- Community AI channel lists: [AiSList](https://github.com/Override92/AiSList) (CC BY-NC 4.0), [DeSlop](https://github.com/NikoboiNFTB/DeSlop) (GPL-3.0), and [youtube-ai-channel-list](https://github.com/mytmoto/youtube-ai-channel-list) (CC0).

## License
MIT — see [LICENSE](LICENSE).
