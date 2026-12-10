# VRChat Radio

## Install Hi-Fi Cable

Download **Hi-Fi Cable & ASIO Bridge** from [VB-Audio's cable page](https://vb-audio.com/Cable/). The radio uses the Hi-Fi driver. Leave existing VB-CABLE and Virtual Audio Cable installations alone. ASIO Bridge and Voicemeeter are unnecessary.

Before installation, record the default playback and recording devices, including the separate communications defaults. Run the verified official installer as administrator. Restart if Windows or the installer asks. If Windows rejects the driver or reports a compatibility error, stop and report the error with security settings intact.

The installer and extracted x64 driver from the source setup passed signature checks. These hashes identify the exact package tested. If you obtain a different build, validate that build and its driver catalog independently.

| File | SHA-256 |
| --- | --- |
| HiFiCableAsioBridgeSetup_v1007.zip | 3ECF204BFD8579D36BB918F9856EB1EADDD49C75146F5E8A8F59DCB8375AE89A |
| HiFiCableAsioBridgeSetup.exe | 8AD78652B0AC89CC34CE5CEE05F66C9CA8A751FEB4ED06AF34532C996B4DBADD |
| vbaudio_hfvaio64_win7.sys | 31BA9981BC1A2E437208359145C02E84887DAD024D24505A0E5E5002E7D7AEA0 |
| vbaudio_hfvaio64_win7.cat | E5A5D56AE4F57A13EB99CC8B567E792DA80E21697F0E7FEF82F22AE113307423 |

Use Get-AuthenticodeSignature on the installer and the SYS and CAT when you have the extracted driver files. The Windows SDK can also verify that the SYS and INF belong to the signed catalog.

~~~powershell
signtool verify /kp /c vbaudio_hfvaio64_win7.cat vbaudio_hfvaio64_win7.sys
signtool verify /pa /c vbaudio_hfvaio64_win7.cat VBhfvaio64_win7.inf
~~~

Open **Windows Settings → System → Sound → More sound settings**. On each endpoint open **Properties → Advanced** and select **2 channels, 24-bit, 48,000 Hz**.

- **Playback:** Hi-Fi Cable Input (VB-Audio Hi-Fi Cable)
- **Recording:** Hi-Fi Cable Output (VB-Audio Hi-Fi Cable)

Restore all original Windows defaults if any changed. Leave **Listen to this device** off on the recording endpoint and keep ASIO Bridge closed. If Windows uses localized or renamed endpoints, identify them by driver and direction, then bind the recording endpoint in OBS manually.

## Use the radio

1. Run the restore script from the README. The **VRChat Radio** profile and collection contain the **Radio** scene, the **RADIO** card and one audio source. **Hi-Fi Cable** uses the recording endpoint on track 1 with **Monitor Off**. Desktop Audio and Mic/Aux are disabled. The Glitchr source captures video only.
2. The custom OBS server is **rtmp://topaz.chat/live**. The restored output is 1280 × 720 at 30 fps, NVENC H.264 CBR at 1,000 kbps with High Quality and 2-second keyframes, and AAC stereo at 48 kHz and 320 kbps. Dynamic bitrate and TCP pacing are off. [TopazChat documentation](https://github.com/TopazChat/TopazChat)
3. Open **Desktop → VRChat Radio → Open VRChat Radio**. This opens Spotify and OBS and copies your player URL. If OBS already has the other profile open, select **VRChat Radio** in both OBS menus while idle. The shortcut never starts a stream.
4. In **Spotify → Settings → Output → Device**, choose **Hi-Fi Cable Input (VB-Audio Hi-Fi Cable)** with exclusive mode off. For another app, choose it under **Windows Settings → System → Sound → Volume mixer**. Keep VRChat's own playback and mic on their normal devices.
5. Play music, check the OBS cable meter and click **Start Streaming**. In VRChat, paste **rtspt://topaz.chat/live/YOUR_KEY** into an AVPro or TopazChat player that accepts stream URLs. If using USharpVideo, select **Stream** first. Use local **Resync** to retry, or **Global Sync** when you intend to update the whole instance.
6. Click **Stop Streaming** when done. To listen directly again, return Spotify to your usual device and clear its Windows per-app override if you set one.

## Verify and troubleshoot

Play a short identifiable sound through the Hi-Fi playback endpoint and confirm OBS receives it. Pause the source while VRChat plays sound. The radio meter should fall silent. Check the game and mic are absent from the radio mixer.

With OBS broadcasting to TopazChat, FFprobe can receive the same mount over RTSP/TCP. Substitute your key locally and keep command output containing it private.

~~~powershell
ffprobe -v error -rtsp_transport tcp -timeout 10000000 -show_streams "rtsp://topaz.chat/live/YOUR_KEY"
~~~

Check for H.264 and 48 kHz stereo AAC. In the world, wait for **RADIO** and adjust the world's player volume to confirm you are hearing the player. Stop the test afterward. The original setup was verified by recovering two distinct tones from TopazChat and by playing Spotify in a VRChat world.

If the world player shows **Video error, retrying**, verify OBS is already sending and reload in **Stream** mode. If the cable meter is silent, check both endpoints' sample rates and the app's output device. If FFprobe works but the world player fails, check whether that world supports AVPro stream URLs.
