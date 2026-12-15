# RealTube

**An Android TV YouTube client that keeps AI-generated videos off your screen.**

RealTube is an unofficial fork of [SmartTube](https://github.com/yuliskov/SmartTube) by yuliskov.
It is not made, endorsed or supported by the SmartTube developer — please don't report RealTube issues to SmartTube.

## What it adds

Settings → General → **Hide content**:

| Setting | What it does |
|---|---|
| Hide AI-generated content (keywords) | Hides videos whose title, description or channel name marks them as AI-made ("AI generated", "made with Sora/Veo", "#aiart", …) |
| Hide channels on community AI lists | Downloads public lists of AI channels (refreshed every 12 hours) and hides those channels everywhere |
| Check YouTube's AI label when a video plays | If YouTube labels the video "Altered or synthetic content", or its channel is on a list, the channel is blocked and the video skipped |
| Unmark all channels you marked as AI | Clears your own marks (appears once you've marked a channel) |

In any video's menu:
- **Mark channel as AI (hide everywhere)** / **Unmark channel as AI**
- **Report channel to community AI list (QR code)**

Also: separate app ID (`org.realtube.tv`) so it installs next to SmartTube, crash reporting and analytics turned off, in-app updates from this repository, and settings can be restored from SmartTube backups.

## Blocking AI is an ongoing effort — help us
New AI channels appear every day, and no filter can catch them all on its own. RealTube's lists are kept up to date by its users and reviewers, so if you see something that looks AI-generated, please send it in:

- **In the app:** open the video's menu and choose **Report channel to community AI list**. To hide it on your own device right away, also choose **Mark channel as AI**.
- **On GitHub:** open an issue with the **Report AI channel or video** form in [youtube-ai-channel-list](https://github.com/mytmoto/youtube-ai-channel-list/issues/new/choose). You can submit a channel, or just a single video you think is AI.

Every report is reviewed by a person before anything is added. Channels that mainly publish AI-generated content are added to the list, and every RealTube user picks up the change automatically within 12 hours. If a channel was added by mistake, report that the same way and it will be reviewed again.

## Limits
- No filter catches every AI video; YouTube doesn't mark them in video lists. Name matching against community lists can hide a few real channels with generic names (turn that switch off if so).
- Tested mainly on Nvidia Shield.

## Install
Pick the APK for your device from [`download/`](download) (checksums in [SHA256SUMS.txt](download/SHA256SUMS.txt)):
- **[RealTube_32.97.1_arm64-v8a.apk](download/RealTube_32.97.1_arm64-v8a.apk)**: Nvidia Shield and most newer devices
- **[RealTube_32.97.1_armeabi-v7a.apk](download/RealTube_32.97.1_armeabi-v7a.apk)**: older or budget TV boxes and sticks, Fire TV, Chromecast with Google TV. If you're unsure, this one runs almost everywhere.

Install it with a file manager (allow "Unknown sources" for it) or from a PC: `adb install -r <file>.apk`.

**Updates:** RealTube checks for new versions itself (Settings → About → Check for updates) and offers to install them. Your settings are kept.

## Privacy
RealTube has no analytics, no tracking and no crash reporting. Besides YouTube itself (as in SmartTube), it only connects to:
- **raw.githubusercontent.com** – to download the community AI channel lists (at most every 12 hours) and to check for RealTube updates
- **www.youtube.com** – to read a video's public page for YouTube's AI label, when "Check YouTube's AI label" is on
- **api.qrserver.com** – to draw the QR code when you report a channel; only the public channel and video links are sent

Your "Mark channel as AI" choices stay on your device.

## Build it yourself
RealTube is SmartTube 32.97 plus the changes in [`patches/`](patches). To rebuild from the official SmartTube APK, see [`build.sh`](build.sh) (needs Java, [apktool](https://github.com/iBotPeaches/Apktool) and [uber-apk-signer](https://github.com/patrickfav/uber-apk-signer)).
Signing keys are never stored in this repository.

## Credits
- [SmartTube](https://github.com/yuliskov/SmartTube) by yuliskov (MIT) — the whole app this is built on.
- Community AI channel lists: [AiSList](https://github.com/Override92/AiSList) (CC BY-NC 4.0), [DeSlop](https://github.com/NikoboiNFTB/DeSlop) (GPL-3.0), and [youtube-ai-channel-list](https://github.com/mytmoto/youtube-ai-channel-list) (CC0).

## License
MIT — see [LICENSE](LICENSE).
