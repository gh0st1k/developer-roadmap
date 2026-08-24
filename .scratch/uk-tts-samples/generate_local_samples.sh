#!/usr/bin/env bash
# Генерація реальних семплів українського TTS локально (потрібен звичайний
# інтернет без обмежень на huggingface.co / speech.platform.bing.com,
# яких немає в хмарному sandbox Claude Code).
#
# Запускай окремі секції за потреби — кожна незалежна.
set -e

TEXT="Привіт! Це тестовий запис українського синтезу мовлення. Ми порівнюємо кілька голосів, щоб обрати найбільш природний варіант для озвучення відео на каналі."
OUT="./uk-tts-samples"
mkdir -p "$OUT"

# ---------------------------------------------------------------------------
# 1) edge-tts — миттєво, безкоштовно, 2 голоси (Ostap, Polina)
# ---------------------------------------------------------------------------
edge_tts() {
  pip install --quiet edge-tts
  edge-tts --voice uk-UA-OstapNeural --text "$TEXT" --write-media "$OUT/edge_ostap.mp3"
  edge-tts --voice uk-UA-PolinaNeural --text "$TEXT" --write-media "$OUT/edge_polina.mp3"
  echo "edge-tts: готово -> $OUT/edge_ostap.mp3, $OUT/edge_polina.mp3"
}

# ---------------------------------------------------------------------------
# 2) robinhad/ukrainian-tts — 5 голосів (Tetiana, Mykyta, Lada, Dmytro, Oleksa)
#    Ваги моделі йдуть з GitHub Releases, але допоміжний stanza-пайплайн для
#    наголосів тягне модель з Hugging Face — тому потрібен звичайний доступ
#    до huggingface.co.
# ---------------------------------------------------------------------------
robinhad_tts() {
  python3 -m venv .venv-robinhad
  source .venv-robinhad/bin/activate
  pip install --quiet "ukrainian-tts @ git+https://github.com/robinhad/ukrainian-tts.git"
  python3 - <<PY
from ukrainian_tts.tts import TTS, Voices, Stress
import os
os.makedirs("$OUT", exist_ok=True)
tts = TTS(cache_folder="./uk-tts-model-cache", device="cpu")
text = """$TEXT"""
for voice in [Voices.Tetiana, Voices.Mykyta, Voices.Lada, Voices.Dmytro, Voices.Oleksa]:
    path = f"$OUT/robinhad_{voice.value}.wav"
    with open(path, "wb") as f:
        tts.tts(text, voice.value, Stress.Dictionary.value, f)
    print("saved", path)
PY
  deactivate
  echo "robinhad/ukrainian-tts: готово -> $OUT/robinhad_*.wav"
}

# ---------------------------------------------------------------------------
# 3) tts_uk (Yehor Smoliakov) — RAD-TTS++ + Vocos, 3 голоси (Tetiana, Lada, Mykyta)
#    Найкраща якість серед pip-встановлюваних. Ваги моделі — з Hugging Face.
# ---------------------------------------------------------------------------
tts_uk() {
  python3 -m venv .venv-tts-uk
  source .venv-tts-uk/bin/activate
  pip install --quiet tts-uk torchaudio
  python3 - <<PY
import torchaudio
from tts_uk.inference import synthesis
import os
os.makedirs("$OUT", exist_ok=True)
text = """$TEXT"""
for voice in ["tetiana", "lada", "mykyta"]:
    mels, wave, stats = synthesis(text=text, voice=voice, n_takes=1, use_latest_take=False,
                                   token_dur_scaling=1, f0_mean=0, f0_std=0, energy_mean=0,
                                   energy_std=0, sigma_decoder=0.8, sigma_token_duration=0.666,
                                   sigma_f0=1, sigma_energy=1)
    path = f"$OUT/ttsuk_{voice}.wav"
    torchaudio.save(path, wave.cpu(), 44100, encoding="PCM_S")
    print("saved", path)
PY
  deactivate
  echo "tts_uk: готово -> $OUT/ttsuk_*.wav"
}

# ---------------------------------------------------------------------------
# 4) StyleTTS2-Ukrainian (patriotyk) — найприродніший голос, через Docker.
#    Дивись README нижче.
# ---------------------------------------------------------------------------
echo "Для StyleTTS2 дивись styletts2-docker-readme.md поруч із цим скриптом."

case "$1" in
  edge) edge_tts ;;
  robinhad) robinhad_tts ;;
  ttsuk) tts_uk ;;
  all) edge_tts; robinhad_tts; tts_uk ;;
  *) echo "Використання: $0 {edge|robinhad|ttsuk|all}" ;;
esac
