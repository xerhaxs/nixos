# Microphone: Rode Procaster on a Behringer UMC22

The EasyEffects preset `microphone` (`homeModules/applications/media/easyeffects-microphone.json`) is tuned for this chain. Only NixOS-Desktop enables EasyEffects; its source `Easy Effects Source` is the default microphone there (set once with `pactl set-default-source easyeffects_source`, WirePlumber keeps it in the persisted `~/.local/state/wireplumber`).

## Hardware

- Connect the Procaster with XLR to input 1 of the UMC22 and leave 48V off, a dynamic microphone does not need it.
- The Procaster has a low output (-56 dB re 1 V/Pa), so the preamp runs high: set the gain knob so that normal speech peaks around -12 to -6 dBFS and never lights the clip LED.
- Speak from the top (end-address), 3 to 5 cm away. From the side or further away the proximity effect is missing: little low end, the range around 1 kHz stands out and the voice sounds nasal.
- No extra foam cover: the internal pop filter is enough, a cover only adds distance (measured: 3 to 5 dB more at 0.8 to 1.6 kHz with it).

## Chain

| Step | Setting | Why |
|---|---|---|
| Stereo Tools | LR > LL | Mono from input 1. On input 2 use `LR > RR`. |
| Gate | threshold -52 dB, reduction -15 dB, release 180 ms | Soft, lowers the room and the preamp hiss between sentences without cutting word ends. |
| Equalizer | high-pass 85 Hz, -3 dB at 1 kHz (Q 1), +1.5 dB at 3 kHz, +1 dB shelf at 10 kHz | Measured with the real microphone: the voice has 2 to 4 dB too much around 1 kHz compared to the average speech spectrum. The 200 Hz band stays at 0 dB, cutting there makes it nasal. |
| Compressor | 3:1, threshold -20 dB, attack 10 ms, release 120 ms, makeup 6 dB | Evens out the level, makeup compensates the low output. |
| De-esser | 5 and 8 kHz, ratio 4 | Sibilants. |
| Limiter | -1 dB | Protects against clipping. |

DeepFilterNet (AI noise suppression) is not part of the chain: it ran slower than real time (underruns in the log), the gate handles the hiss of the preamp.

## Fine tuning

- Room or preamp noise audible in pauses: raise the gate threshold in steps of 2 dB.
- Word ends cut off: lower the threshold or raise the release.
- Voice too thin: a low shelf at 150 Hz, +2 dB.
- Sharp sibilants: lower the de-esser threshold.

Try values live in EasyEffects, then copy them into the JSON. A measurement: record the raw input (`pw-record --target alsa_input.usb-Burr-Brown_from_TI_USB_Audio_CODEC-00.analog-stereo-input raw.wav`) while speaking and compare third-octave levels (`sox raw.wav -n remix 1 sinc <low>-<high> stats`).
