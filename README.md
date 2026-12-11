# OBS profiles for Windows

This repository contains three Windows setups exported from OBS Studio 33.0.3. Each has an output profile and a scene collection.

| Setup | Video | Audio |
| --- | --- | --- |
| **Twitch - Starlink** | 720p30, NVENC H.264, CBR target 3,000 kbps, dynamic bitrate and auto reconnect | AAC stereo 48 kHz, 160 kbps. VRChat audio has its own fader. Desktop Audio and Mic/Aux are muted in the snapshot. |
| **VRChat Radio** | 720p30, NVENC H.264, CBR 1,000 kbps | AAC stereo 48 kHz, 320 kbps. Only Hi-Fi Cable supplies audio. |
| **VRChat Video** | 720p30, NVENC H.264, CBR target 1,400 kbps with dynamic bitrate | AAC stereo 48 kHz, 192 kbps. Only Hi-Fi Cable supplies audio. |

The Twitch collection was originally called **Untitled**. The exported copy uses **Twitch - Starlink** to avoid a collision with OBS's default collection. The radio includes the **RADIO** card and the Glitchr window capture from the current scene, with video-only capture.

## Restore

1. Install [OBS Studio](https://obsproject.com/download). For Twitch video from VRChat, also install a compatible [Spout2 plug-in](https://github.com/Off-World-Live/obs-spout2-plugin/releases). The original setup used OBS 33.0.3 and Spout2 1.15.0.
2. For either VRChat setup, follow [the Hi-Fi Cable setup](docs/VRCHAT-RADIO.md#install-hi-fi-cable) first.
3. Finish any active OBS output, close OBS, and make a private copy of `%APPDATA%\obs-studio`. Keep that backup off GitHub.
4. Clone the repository or download and extract its ZIP. Open PowerShell in the repository folder and run the appropriate command.

~~~powershell
.\scripts\Install-ObsProfiles.ps1 -Setup All
.\scripts\Install-ObsProfiles.ps1 -Setup Twitch
.\scripts\Install-ObsProfiles.ps1 -Setup Radio
.\scripts\Install-ObsProfiles.ps1 -Setup Video
~~~

The script refuses to overwrite an existing destination. For the radio it binds the local Hi-Fi recording endpoint, copies the card, generates a new key, and creates **Desktop → VRChat Radio → Open VRChat Radio**. Twitch authentication is completed separately in OBS. If the system has no NVENC, change to a supported H.264 encoder and reapply the listed bitrate and keyframe settings.

For **VRChat Video**, the script binds the local Hi-Fi recording endpoint. Choose your player window and enter your TopazChat key locally after importing. [VRChat Video guide](docs/VRCHAT-VIDEO.md)

### Manual import

Use **Profile → Import** for each folder under [profiles](profiles/) and **Scene Collection → Import** for its matching JSON under [scenes](scenes/). If the profile picker cannot import the folder, close OBS and place the profile folder under `%APPDATA%\obs-studio\basic\profiles`. For the radio, point the image source at [Radio.png](assets/Radio.png), select the actual Hi-Fi recording endpoint in the audio source and create a new local stream key in **Settings → Stream**. The script does those three steps for you. [OBS profiles](https://obsproject.com/kb/profiles) · [OBS scene collections](https://obsproject.com/kb/scene-collections)

## Guides

- [Twitch and Starlink](docs/TWITCH-STARLINK.md)
- [VRChat Radio, Hi-Fi Cable, Spotify and TopazChat](docs/VRCHAT-RADIO.md)
- [VRChat Video, window capture and TopazChat](docs/VRCHAT-VIDEO.md)
- [Instructions for an AI assistant](AGENTS.md)

## Export future changes

In OBS, use **Profile → Export** and **Scene Collection → Export**. Keep raw exports private. For a public update, copy the intended settings into the corresponding template. Keep the repository's blank-key service.json files. Remove Twitch, Auth and Panels sections, account identifiers, cookies, private paths, device IDs and any secrets embedded in scene sources. Review the staged files and history before pushing.

Keep private full backups if you want an exact same-PC recovery. This public copy contains neither the unused Untitled profile nor credentials, logs, recordings or vendor installers.
