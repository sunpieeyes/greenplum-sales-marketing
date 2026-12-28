# Аналитическое хранилище в Greenplum

Итоговый проект модуля «Основы MPP: СУБД Greenplum».

## Структура проекта

- `create_database.sql` — создание базы данных и схем.
- `create_stg.sql` — создание таблиц STG.
- `load_stg.sql` — генерация исходных данных.
- `create_dds.sql` — создание таблиц DDS.
- `load_dds.sql` — загрузка данных в DDS.
- `create_cdm.sql` — создание аналитической витрины.
- `load_cdm.sql` — заполнение витрины.
- `business_reports.sql` — бизнес-отчёты.
- `optimization.sql` — сбор статистики и анализ планов запросов.
- `checks.sql` — контрольные проверки.
- `report.md` — отчёт по выполненной работе.
- `optimization_result.txt` — результаты анализа планов.
- `reproduction_result.txt` — результаты повторного запуска.

## Запуск проекта с чистого состояния

Запустить Greenplum в Docker:

```powershell
docker run --name greenplum-container -p 5432:5432 -d andruche/greenplum:7
```

После инициализации кластера перейти в папку проекта и скопировать SQL-файлы в контейнер:

```powershell
Get-ChildItem *.sql | ForEach-Object { docker cp $_.FullName "greenplum-container:/tmp/$($_.Name)" }
```

Создать базу данных и схемы:

```powershell
docker exec --user gpadmin greenplum-container bash -c "source /usr/local/gpdb/greenplum_path.sh && psql -v ON_ERROR_STOP=1 -d postgres -f /tmp/create_database.sql"
```

Выполнить остальные скрипты:

```powershell
docker exec --user gpadmin greenplum-container bash -c "source /usr/local/gpdb/greenplum_path.sh && psql -v ON_ERROR_STOP=1 -d sales_marketing -f /tmp/create_stg.sql -f /tmp/load_stg.sql -f /tmp/create_dds.sql -f /tmp/load_dds.sql -f /tmp/create_cdm.sql -f /tmp/load_cdm.sql -f /tmp/optimization.sql -f /tmp/business_reports.sql -f /tmp/checks.sql"
```

## Результат

Реализовано хранилище STG → DDS → CDM для анализа
продаж и маркетинговых кампаний.

Проверена корректность расчётов, распределение данных,
партиционирование и воспроизводимость проекта.