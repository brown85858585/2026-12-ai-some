# -*- coding: utf-8 -*-
"""Генератор плейсхолдер-аудио (WAV) для проекта.

Запуск:  python tools/generate_audio.py
Пишет файлы в assets/audio/:
  - music_placeholder.wav  — зацикленная ненавязчивая подложка
  - sfx_step_grass.wav     — мягкий шаг по траве
  - sfx_step_stone.wav     — короткий шаг по камню
  - sfx_berry.wav          — звук сбора ягоды
"""
import math
import os
import struct
import wave

SAMPLE_RATE = 22050
OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "audio")


def write_wav(path, samples):
    with wave.open(path, "w") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s))
            frames += struct.pack("<h", int(v * 32767))
        wav.writeframes(bytes(frames))


def make_music(duration=8.0):
    # Частоты кратны 1/duration -> бесшовный цикл.
    notes = [220.0, 262.0, 330.0]
    total = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(total):
        t = i / SAMPLE_RATE
        val = 0.0
        for n, f in enumerate(notes):
            val += math.sin(2.0 * math.pi * f * t) * (0.5 - 0.12 * n)
        val /= len(notes)
        # Медленное «дыхание» громкости (целое число циклов за длительность).
        lfo = 0.55 + 0.45 * math.sin(2.0 * math.pi * t / duration)
        samples.append(val * lfo * 0.22)
    return samples


def make_step_grass():
    duration = 0.12
    total = int(SAMPLE_RATE * duration)
    samples = []
    # Детерминированный «шум» на основе синусов разных частот — мягкий шорох.
    seed = 12345
    for i in range(total):
        t = i / SAMPLE_RATE
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        noise = (seed / 0x7FFFFFFF) * 2.0 - 1.0
        env = math.sin(math.pi * (i / total))  # плавная атака/затухание
        tone = math.sin(2.0 * math.pi * 180.0 * t)
        samples.append((noise * 0.35 + tone * 0.15) * env * 0.25)
    return samples


def make_step_stone():
    duration = 0.09
    total = int(SAMPLE_RATE * duration)
    samples = []
    seed = 999
    for i in range(total):
        t = i / SAMPLE_RATE
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        noise = (seed / 0x7FFFFFFF) * 2.0 - 1.0
        env = math.exp(-t * 55.0)
        click = math.sin(2.0 * math.pi * 900.0 * t)
        samples.append((click * 0.4 + noise * 0.25) * env * 0.3)
    return samples


def make_berry():
    duration = 0.16
    total = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(total):
        t = i / SAMPLE_RATE
        env = math.sin(math.pi * (i / total))
        f = 600.0 + 500.0 * (i / total)
        samples.append(math.sin(2.0 * math.pi * f * t) * env * 0.3)
    return samples


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    write_wav(os.path.join(OUT_DIR, "music_placeholder.wav"), make_music())
    write_wav(os.path.join(OUT_DIR, "sfx_step_grass.wav"), make_step_grass())
    write_wav(os.path.join(OUT_DIR, "sfx_step_stone.wav"), make_step_stone())
    write_wav(os.path.join(OUT_DIR, "sfx_berry.wav"), make_berry())
    print("Готово:", OUT_DIR)


if __name__ == "__main__":
    main()
