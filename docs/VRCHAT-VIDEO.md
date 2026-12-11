# VRChat Video

Use this OBS profile to send a player window and its audio to a compatible VRChat world through TopazChat.

## Import on Windows

1. Install [OBS Studio](https://obsproject.com/download). Set up [Hi-Fi Cable](VRCHAT-RADIO.md#install-hi-fi-cable) with both endpoints at 48 kHz stereo. Keep your Windows defaults and VRChat audio on their usual devices.
2. Finish any active OBS output, close OBS, and back up `%APPDATA%\obs-studio` privately.
3. Open PowerShell in the extracted repository and run `.\scripts\Install-ObsProfiles.ps1 -Setup Video`. This imports the profile and collection and selects the local Hi-Fi recording endpoint.
4. Open OBS and select **VRChat Video** from both the **Profile** and **Scene Collection** menus.
5. Open **Settings → Stream**. Use **Custom** with server `rtmp://topaz.chat/live`. Enter your TopazChat key locally. To use the same player URL as **VRChat Radio**, enter that profile's key and run only one stream at a time. [TopazChat documentation](https://github.com/TopazChat/TopazChat)

For manual import, use **Profile → Import** with the [VRChat Video profile folder](../profiles/VRChat%20Video/) and **Scene Collection → Import** with [VRChat Video.json](../scenes/VRChat%20Video.json). If the profile picker cannot import the folder, close OBS and copy it under `%APPDATA%\obs-studio\basic\profiles`. In the **Video** scene, open **Hi-Fi Cable → Properties** and select **Hi-Fi Cable Output (VB-Audio Hi-Fi Cable)**. Leave audio monitoring at **Monitor Off**. Then complete steps 4 and 5. [OBS profiles](https://obsproject.com/kb/profiles) · [OBS scene collections](https://obsproject.com/kb/scene-collections)

## Go live

1. Open the video in a player or browser. Under **Windows Settings → System → Sound → Volume mixer**, set only that app's output to **Hi-Fi Cable Input (VB-Audio Hi-Fi Cable)**. Pause any other app sending to that cable.
2. In the **Video** scene, open **Window Capture → Properties** and choose the player window. Confirm the picture and the **Hi-Fi Cable** meter. The window fills the canvas with a centered crop as needed. Cursor and window audio capture are off.
3. Click **Start Streaming**. In VRChat, open a compatible AVPro or TopazChat player in **Stream** mode and load `rtspt://topaz.chat/live/YOUR_KEY`. Use **Resync** for local playback or **Global Sync** to sync the instance.
4. When finished, click **Stop Streaming** and return the source app's Windows output to **Default** if you want to hear it directly again.

## Settings and verification

| Setting | Value |
| --- | --- |
| Canvas and output | 1280 × 720 at 30 fps, Lanczos if scaling applies |
| Encoder | NVIDIA NVENC H.264, High profile, P5, High Quality, full-resolution multipass |
| Rate control | CBR target 1,400 kbps, dynamic bitrate enabled |
| Keyframes and B-frames | Keyframes every second, 2 B-frames |
| Quality controls | Adaptive Quantization on, Look-ahead off |
| Audio | Track 1 AAC stereo at 48 kHz and 192 kbps, Hi-Fi Cable only |
| Network | Network optimizations and auto reconnect on, TCP pacing off |

The 1,400 kbps target leaves more upload headroom than 2,000 kbps. The saved settings sent a motion clip for 9 minutes 38 seconds with zero OBS network drops and zero reconnects in the original test. OBS counted one rendering miss and one encoding skip. Video and stereo audio were received from TopazChat.

If playback stalls, check **View → Stats** in OBS. **Dropped Frames (Network)** measures trouble sending the stream. Rendering and encoding have separate counters. To check the TopazChat feed independently of the VRChat player, open `rtsp://topaz.chat/live/YOUR_KEY` in VLC with RTSP over TCP or use FFprobe with `-rtsp_transport tcp`. If the audio meter is silent, check the playback app's output and the recording endpoint selection first. [OBS connection troubleshooting](https://obsproject.com/kb/stream-connection-troubleshooting/)
