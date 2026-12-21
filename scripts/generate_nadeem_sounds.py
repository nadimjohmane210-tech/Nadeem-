import math
import os
import struct
import wave

OUT_DIR = "assets/sounds"
SAMPLE_RATE = 44100


def write_tone(filename: str, notes: list[tuple[float, float, float]]) -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, filename)
    frames = bytearray()

    for freq, duration, volume in notes:
        total = int(SAMPLE_RATE * duration)
        for i in range(total):
            t = i / SAMPLE_RATE
            fade = min(1.0, i / 1200.0, (total - i) / 2400.0)
            sample = volume * fade * math.sin(2 * math.pi * freq * t)
            frames += struct.pack("<h", int(max(-1.0, min(1.0, sample)) * 32767))

    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(frames)


if __name__ == "__main__":
    write_tone("nadeem_notify.wav", [(523.25, 0.14, 0.25), (659.25, 0.22, 0.22)])
    write_tone("nadeem_message.wav", [(587.33, 0.10, 0.20), (783.99, 0.18, 0.18)])
    write_tone(
        "nadeem_call.wav",
        [
            (440.0, 0.45, 0.20),
            (0.0, 0.15, 0.0),
            (554.37, 0.45, 0.20),
            (0.0, 0.40, 0.0),
        ],
    )
    print("Generated NADEEM WAV sounds in", OUT_DIR)
