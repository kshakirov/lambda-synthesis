# Лямбда-Синтез / Lambda Synthesis

Исследовательский проект о том, как превратить сырое дерево программы в
типизированное представление и затем исполнять его. Основная реализация и
эксперименты сейчас ведутся на Lean 4. Refal — отдельная лаборатория
переписывания, пока не подключённая к Lean.

- [Lean 4](src/lean4/README.md) — Lake-пакет и команды запуска.
- [Refal](experiments/refal/) — самостоятельные этюды `assign.ref` и `skipWs.ref`.
- [Архитектура и эксперимент с элаборатором](doc/architecture_overview.md).
- [Инженерные решения](doc/adr/README.md) и [план документации](doc/documentation-plan.md).
- [История проекта](history/README.md) — исходники, документация и манифест эпохи Idris 2.
- [GitHub Wiki](https://github.com/kshakirov/lambda-synthesis/wiki) и
  [Issues](https://github.com/kshakirov/lambda-synthesis/issues) — источники для
  [локальных снимков](context/README.md).

```sh
cd src/lean4
lake build
lake test
lake env lean Tests/IronTree.lean
```

`lake test` запускает общий тестовый вход, а последняя команда — отдельный
эксперимент с типизированным деревом. Сквозного компилятора пока нет.
