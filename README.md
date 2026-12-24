# Coding Lab iOS

Нативный SwiftUI-клиент для учебных заданий Python Generation.

## Что работает в первой итерации

- 7 задач `Module_2.1`;
- редактор Python-кода;
- кнопка запуска;
- Mac Python runner;
- отдельный результат каждой проверки;
- PASS/FAIL и traceback.

## Запуск runner на Mac

```bash
cd Runner
python3 runner_server.py --host 0.0.0.0 --port 8765
```

На iPhone открой Settings внутри приложения и укажи IP Mac, например:

```text
http://192.168.0.105:8765
```

Для симулятора iPhone можно использовать `http://127.0.0.1:8765`.

## Сборка

Открыть `CodingLab.xcodeproj` на Mac в Xcode, выбрать Team для подписи и нажать Run.

В текущей версии Python выполняется на Mac-runner. Следующей итерацией можно встроить CPython в приложение и убрать зависимость от Mac.
