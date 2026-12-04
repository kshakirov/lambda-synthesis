# Lean 4

Новая реализация Lambda Synthesis на Lean 4.

Это самостоятельный Lake-пакет без зависимости от Idris и без внешних
Lean-библиотек. `LambdaSynthesis.lean` — вход в библиотеку, `Main.lean` —
точка запуска, `Tests.lean` — отдельная точка запуска тестов.

## Сборка и запуск

Из корня репозитория:

```sh
cd src/lean4
lake build                 # собрать Lean-проект
lake exe lambda_synthesis  # запустить Main.lean
lake test                  # запустить общий тестовый вход Tests.lean
```

## Как запустить ParserTests отдельно

Из `src/lean4`:

```sh
lake exe lambda_synthesis_parser_tests
```

Lake сам собирает импорты, в том числе `Parser.Lexer`, и вызывает `main`
из `Tests/ParserTests.lean`. Общая команда `lake test` этот файл пока не
запускает.
