# Sound Lab

Upload a song, voice note or video and remix its sound: change speed and pitch (deep ↔ helium), remove vocals for an instrumental, and add reverb, echo, 8D, robot voice, distortion, lo-fi, EQ, trimming and fades. Save the result as an MP3, or save a video with the new sound.

The app is a single web page in `www/index.html`. [Capacitor](https://capacitorjs.com) wraps it as a native iOS app in `ios/`.

## Getting the IPA

Every push to `main` runs the **Build iOS app (IPA)** workflow on GitHub's `xcode-27` Mac runner (Xcode 27, iOS 27 SDK). It:

1. builds an unsigned `SoundLab.ipa`
2. attaches it to the workflow run as an artifact
3. publishes it on the **latest** release, so you can download it straight from the Releases page on your phone

You can also start it by hand: **Actions → Build iOS app (IPA) → Run workflow**.

The IPA is unsigned, because signing needs an Apple account. To install it, use a sideloading tool such as AltStore, SideStore or Sideloadly. The tool signs the app with your own Apple ID.

## iOS notes

- Audio plays even when the silent switch is on, and keeps playing in the background.
- iPhone `.mov` videos are converted to audio natively (AVFoundation) when WebKit can't decode them directly.
- Saving opens the iOS share sheet ("Save to Files", Photos, AirDrop and other apps).
- Video export records an MP4 (H.264/AAC) in real time.
- Vocal removal needs a stereo file. It cancels whatever is panned to the centre, which is usually the singer.

## Working on it

Requires Node 24 or newer.

```bash
npm ci
npm run sync          # copies www/ into the iOS project
npx cap open ios      # on a Mac, opens it in Xcode
```
