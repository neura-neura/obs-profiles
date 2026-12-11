# Instructions for an AI assistant

Restore the setup the user requested. Read [the README](README.md) and its matching guide first.

## Prepare the machine

- Inventory OBS, plug-ins, existing profiles and scene collections. If OBS is streaming or recording, let that session finish before restarting or switching it.
- Back up %APPDATA%\obs-studio privately with OBS closed. Do not publish the backup. It may contain account tokens, browser data and keys.
- Use official vendor downloads and verify signatures and release hashes. Keep normal Windows security enforcement. Let the user handle platform prompts, administrator consent, authentication and any necessary restart.
- When installing Hi-Fi Cable, snapshot the default Windows playback and recording endpoints for Console, Multimedia and Communications. Restore any changes and compare all six afterward. Preserve VB-CABLE and Virtual Audio Cable. Leave ASIO Bridge stopped.
- Use the installer with Twitch, Radio, Video or All. It refuses namespace collisions. Keep TopazChat keys and Twitch credentials local.

## Verify Twitch

1. Select **Twitch - Starlink** in both menus. Check the 720p30 NVENC H.264 output, 3,000 kbps target, 160 kbps audio and dynamic bitrate.
2. Confirm Spout2 loads and receives a VRChat sender. Verify the VRChat audio meter. Keep Desktop Audio muted and preserve the saved Mic/Aux mute unless the user asks to change it.
3. After the user links Twitch, run a bandwidth test in OBS and review Twitch Inspector and OBS Stats. Stop the test and disable test mode afterward. Test mode must be verified before starting any non-public test.
4. If requested, verify Twitch VOD storage and publication defaults in the Creator Dashboard.

## Verify VRChat Radio

1. Verify the two Hi-Fi endpoints are stereo at 48 kHz and bind the recording endpoint in OBS. Leave monitoring off. Game, mic and desktop audio must stay out of the radio.
2. Verify H.264 at 1,000 kbps, track 1 AAC at 320 kbps stereo and the custom TopazChat server.
3. Route only a test tone or source app to Hi-Fi Cable Input. Check the OBS meter and receive the signal via RTSP/TCP. Confirm playback in a compatible VRChat world when available. Let the user operate the world UI if they are playing.
4. Stop the test stream. Check the Desktop shortcut opens the two apps and copies the player URL. It does not start a broadcast or change app audio routing.
5. Report which checks passed and which require another PC, a player or account sign-in.

## Verify VRChat Video

1. Select **VRChat Video** in both OBS menus. Check 720p30 NVENC H.264, 1,400 kbps target with dynamic bitrate, and 192 kbps stereo AAC at 48 kHz.
2. Bind the local Hi-Fi recording endpoint, confirm **Monitor Off**, and choose the source window. Verify that Desktop Audio and Mic/Aux are disabled and that window capture audio is off.
3. Use a synthetic motion clip and a test tone unless the user has specified test content. Use the radio's TopazChat key locally if the user wants the same URL. Make sure the radio is idle before starting a video test.
4. Check OBS **View → Stats** for network, rendering and encoder counters, then receive audio and video through RTSP over TCP. Stop the test and report its duration, dropped frames and reconnects. Follow [the video guide](docs/VRCHAT-VIDEO.md).

For a public update, inspect the staged files and history for credentials, device IDs, window titles and private paths. Keep service keys blank in Git.
