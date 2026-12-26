# Jellyfin: server, Live TV and clients

Settings that currently apply to Jellyfin on NixOS-Server1, and the client settings that make 4K HDR with lossless audio play without transcoding.

## Server (NixOS)

`nixosModules/server/entertainment/jellyfin.nix`:

| Setting | Value |
|---|---|
| Hardware acceleration | Intel QSV on `/dev/dri/renderD129` (Arc), decoding of H.264, HEVC (8/10/12 bit), AV1, VP8/9, VC-1, MPEG-2; encoding HEVC and AV1 |
| Tone mapping | on (HDR to SDR only when a client needs SDR) |
| Transcoding | preset auto, 4 threads, no throttling, segments deleted afterwards |
| Data | `/pool01/applications/jellyfin`, logs in its `log/` folder (not in the journal) |
| Reverse proxy | nginx, no buffering, timeouts 3600 s, uploads up to 256 GB |
| Memory | `MemoryMax = 32G` for Jellyfin and its ffmpeg processes. Without it the guide refresh grew to 105 GB and pushed Server1 into swap (08.12.2026). Cached file pages of the films are reclaimed and do not hit the limit. |

`encoding.xml` is written only once (`forceEncodingConfig = false`, [`workarounds.md`](workarounds.md)): QSV is checked in the dashboard under Playback > Transcoding.

Server1 reaches the internet only through Mullvad (killswitch). Metadata and Live TV streams therefore come from the Mullvad exit, see Live TV.

## Live TV (German public broadcasters)

Dashboard > Live TV:

| Where | Value |
|---|---|
| Tuner devices > + > M3U Tuner | `https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_germany.m3u8` (free channels only: Das Erste, ZDF, 3sat, arte, ARD alpha, KiKA, ONE, phoenix, ZDFinfo, ZDFneo, tagesschau24, the regional channels, Welt, DELUXE MUSIC) |
| TV guide data > + > XMLTV | `https://epgshare01.online/epgshare01/epg_ripper_DE1.xml.gz` (about four days ahead, rebuilt daily) |
| Live TV settings > Days of guide data | 1, set before adding the XMLTV source. Jellyfin parses the XMLTV file again for every channel and day; with 7 days the refresh needed tens of GB, with 1 day it takes seconds and stays below 1 GB (24.12.2026). |
| TV guide data > Map channels | Channels whose IDs differ (playlist `DasErste.de`, guide `Das.Erste.de`) are mapped by hand; the guide has one entry per regional broadcaster (`NDR.de`, `BR.de`, …). |

- Almost all public channels are geoblocked to Germany. The Mullvad exit of Server1 must be in Germany: `ssh -t admin@NixOS-Server1 'sudo mullvad relay set location de'`. The relay is not set by NixOS, the choice survives deploys and reboots, but a manual change sticks as well (found on `country se` on 24.12.2026). Check with `ssh admin@NixOS-Server1 'mullvad relay get'`. tagesschau24, Welt and DELUXE MUSIC work from any country. The German exit reaches the full speed of the line with several connections (166 Mbit/s, 24.12.2026).
- Check a stream from the server: `ssh admin@NixOS-Server1 'curl -s -o /dev/null -w "%{http_code}\n" https://daserste-live.ard-mcdn.de/daserste/live/hls/de/master.m3u8'`. `200` works; `302` to the international version (`/int/`) or `403` means the exit is outside Germany. In the client this shows as "Playback failed due to a fatal player error".
- No sound on most channels (Jellyfin 12): the public broadcasters deliver the audio as a separate HLS playlist (`EXT-X-MEDIA TYPE=AUDIO`). Since 12.0 (jellyfin/jellyfin#17768) the server remuxes M3U channels instead of letting the client play them directly, and the remux drops that audio track: picture without sound, also in recordings. With sound: SR, tagesschau24, Welt. arte does not start at all: its master playlist lists every variant twice (backup host), the probe leaves the first audio stream with `channels=0` and the client never requests the stream (separate bug report, TODO 15.16). Without sound: Das Erste, ZDF, 3sat, Phoenix, KiKA, ONE, ARD alpha, ZDFinfo, ZDFneo, the regional channels and DELUXE MUSIC. Decision 24.12.2026: wait for a fix in Jellyfin (bug report in TODO 15.16), no own remuxer in front. Which channels carry the audio separately: their `master.m3u8` contains `TYPE=AUDIO`.
- Private channels (RTL, ProSieben, Sat.1) are not free to stream and are not in the playlist. Their apps (RTL+, Joyn) use DRM; a legal way into Jellyfin needs a broadcast tuner (cable or satellite, e.g. SAT>IP or HDHomeRun).
- Recordings land on `pool01`, mind the free space. Jellyfin only sees `video`, `music` and `photo` (sandbox, `serviceAccess`), the recording folder has to be below one of them (in use: `video/Fernsehen Downloads`).

## Clients

### NVIDIA Shield (living room, Denon AVR-X6500H, Sony VPL-VW270ES)

The Shield is connected to the Denon by HDMI, the Denon passes the picture on to TV and projector.

| Where | Setting |
|---|---|
| Shield: Settings > Device preferences > Display & sound > Advanced sound settings | Surround sound **Manual**, enable DTS-HD, DTS, Dolby TrueHD (and the Dolby formats). With "Automatic" the Shield reported too few formats, Jellyfin transcoded and playback froze after a minute or two. |
| Jellyfin app (0.20.1 or newer) > Settings > Playback > Audio | Audio output **Direct** (not downmix); bitstreaming for Dolby (AC3, EAC3, TrueHD) and DTS on. Version 0.19.9 could not bitstream TrueHD with Dolby Vision Profile 7. |
| Jellyfin app > Playback | Maximum streaming bitrate 200 Mbit/s (highest value); refresh rate switching off (on the Shield it can force PCM instead of bitstream). |

Result: 4K Dolby Vision Profile 7 remuxes (up to 64 Mbit/s average, 100+ peaks) play directly; the Shield drops the enhancement layer and outputs HDR10. The projector supports HDR10 and HLG only, no Dolby Vision. The Denon shows "DTS-HD MSTR" or "Dolby Atmos"; "Multi Ch In" means PCM, i.e. the Shield decoded the audio itself.

Denon sound modes: keep the normal mode ("Multi Ch In", "DTS-HD MSTR", "Dolby Atmos"). Direct and Pure Direct turn off Audyssey room correction and Dynamic EQ.

### NixOS-Desktop (Denon AVR-X1700H, 5.1)

- System audio: PipeWire, default output "Digital Surround 5.1 (HDMI 4)" (the Denon). Easy Effects processes only the microphone (`processAllOutputs=false`, set by `homeModules/applications/media/easyeffects.nix`), otherwise every app would be mixed down to stereo.
- mpv: 5.1 PCM by default, follows the selected output (stereo on the monitor speakers). `Ctrl+P` toggles passthrough (AC3, EAC3, DTS, DTS-HD, TrueHD) to the Denon; the system volume then has no effect, and the stream goes to the Denon even if another output is selected.
- Jellyfin in the browser: browsers cannot play DTS, TrueHD and often HEVC HDR, the server then transcodes (audio to AAC, HDR to SDR). No desktop client is installed on purpose.

## Troubleshooting

- Which method a client uses: Dashboard > Activity, or in the player the playback info ("Direct play" / "Transcoding" with the reason).
- Logs: the admin account cannot read them directly. Copy them to a readable folder: `ssh -t admin@NixOS-Server1 'sudo bash -c "d=/tmp/jellyfin-debug; mkdir -p \$d; find /pool01/applications/jellyfin/log -type f -newermt \"<YYYY-MM-DD HH:MM>\" -exec cp {} \$d/ \;; chown -R admin \$d"'`, afterwards `ssh admin@NixOS-Server1 rm -r /tmp/jellyfin-debug`. `FFmpeg.Transcode-*.log` shows the ffmpeg command (what is converted and why) and the speed.
- Network load on Server1 (Prometheus, port 9091 on localhost): `rate(node_network_transmit_bytes_total{device="eno1"}[1m])*8/1e6` in Mbit/s. A stream that starts and then stalls with the server idle points to the client, not to the server or the network.
