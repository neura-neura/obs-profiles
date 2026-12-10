# Twitch and Starlink

The saved canvas is 1920 × 1080. The output is 1280 × 720 at 30 fps with bicubic scaling and SDR Rec. 709. NVENC H.264 uses CBR at 3,000 kbps, 2-second keyframes, P5, High Quality, two-pass quarter resolution, High profile, two B-frames, adaptive quantization on and look-ahead off. Track 1 is AAC stereo at 48 kHz and 160 kbps. The separate Twitch VOD audio track is disabled.

Dynamic bitrate, Windows network optimizations, TCP pacing and automatic reconnect are enabled. The reconnect starts at 2 seconds. The server is Auto. Enhanced Broadcasting and artificial stream delay are disabled.

The original Ethernet test measured 9.3–24.0 Mbps upload across eight runs. OBS reduced the video bitrate to 1,800 kbps at its lowest point during a 13½-minute private Twitch test, with no logged reconnect or network frame drop. Retest on the destination connection before raising the target. [Twitch encoding guide](https://help.twitch.tv/s/article/broadcasting-guidelines?language=en_US) · [OBS connection troubleshooting](https://obsproject.com/kb/stream-connection-troubleshooting/)

## First use

1. Select **Twitch - Starlink** in both OBS menus. In **Settings → Stream**, select **Connect Account** and sign in to Twitch.
2. In VRChat, open the camera, switch to **Stream** mode and enable **Spout Stream**. Confirm that the image appears in the OBS preview. If necessary, select the active sender in the Spout2 source, commonly VRCSender1. [VRChat stream camera documentation](https://docs.vrchat.com/docs/vrchat-202433)
3. Check the **VRChat** meter. Keep **Desktop Audio** muted so desktop sounds and music are excluded. Add **Application Audio Capture** for any extra app you want. Unmute **Mic/Aux** only when you want that input on Twitch. [OBS application audio capture](https://obsproject.com/kb/application-audio-capture-guide/)
4. Enable **Bandwidth Test Mode** in **Settings → Stream**. Run a 10–15 minute test, then review **View → Stats** in OBS and the bitrate in Twitch Inspector. Stop the test and turn off test mode before a public broadcast. [Twitch Inspector](https://inspector.twitch.tv/)
5. If you want saved VODs, in **Creator Dashboard → Settings → Stream → VOD Settings** enable **Store past broadcasts** before going live. Disable **Always Publish VODs** to review recordings in **Content → Video Producer** before publishing. Retention depends on your account tier. [Twitch VOD documentation](https://help.twitch.tv/s/article/video-on-demand)

If the preview is black, check that the Spout2 plug-in loaded and VRChat is sending. If audio is doubled, check for a second source capturing VRChat. If NVENC is missing, choose a supported H.264 encoder and test the resulting output.
