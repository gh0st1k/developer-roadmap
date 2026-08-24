# StyleTTS2-Ukrainian через Docker (найкраща якість)

Репозиторій: https://github.com/ALERTua/styletts2-ukrainian-openai-tts-api
Модель: https://huggingface.co/patriotyk/styletts2_ukrainian_multispeaker_hifigan

## Запуск

```bash
git clone https://github.com/ALERTua/styletts2-ukrainian-openai-tts-api
cd styletts2-ukrainian-openai-tts-api
docker compose up -d
```

При першому старті контейнер сам стягне ваги моделі з Hugging Face
(patriotyk/styletts2_ukrainian_multispeaker_hifigan) — знадобиться звичайний
(не обмежений) доступ до huggingface.co.

## Генерація семпла (OpenAI-сумісний ендпоїнт)

```bash
curl -s http://localhost:8880/v1/audio/speech \
  -H "Content-Type: application/json" \
  -d '{
    "model": "styletts2",
    "input": "Привіт! Це тестовий запис українського синтезу мовлення.",
    "voice": "Марина Панас",
    "speed": 1.0
  }' -o styletts2_marina.mp3
```

Заміни `voice` на будь-якого з доступних дикторів (список — у README репозиторію
або на демо-сторінці HF Space).

## Важливо

- Без вербалайзера модель не читає цифри — заміняй їх словами
  (`num2words(число, lang='uk')`).
- Наголоси виправляються символом `` ` `` або `+` перед наголошеним складом,
  якщо автоматична розстановка помиляється.
- Потрібні GPU 6–8 ГБ VRAM для швидкого інференсу; на CPU працює, але повільно
  (секунди замість мілісекунд на речення).
