# Лабораторная №1. Схема «снежинка»

[Задание](https://github.com/MAIStudents/BDSnowflake)

## Запуск

Выполнить из этой папки:

```bash
docker compose up -d --wait
docker compose exec postgres psql -U student -d pet_store
```

Подключение из DBeaver: PostgreSQL, `localhost:5433`, база `pet_store`, пользователь и пароль `student`.

При первом запуске PostgreSQL загружает десять CSV из `data` в `public.mock_data`. Файл `sql/01_ddl.sql` создаёт схему, а `sql/02_dml.sql` заполняет её. Повторный запуск DML полностью пересчитывает модель из `mock_data`.

## Модель

Одна запись `snowflake.fact_sales` соответствует одной строке исходных данных. Факт хранит дату, ссылки на покупателя, продавца, товар, магазин и поставщика, а также количество и сумму продажи. Цена за единицу и остаток взяты из полей товара. Выручка берётся из исходной суммы продажи.

Страны вынесены в справочник, общий для покупателей, продавцов, магазинов и поставщиков. Для товаров отдельно хранятся справочники категорий, брендов и категорий питомцев.

В каждом CSV поле `id` начинается с 1. В `mock_data` сохраняются номер файла и исходный `id`, а для связей используется уникальный `row_id`. Одинаковое название товара может встречаться у разных записей с разными категориями и брендами.

## Проверка

```sql
SELECT source_file, count(*) FROM mock_data
GROUP BY source_file ORDER BY source_file;

SELECT 'source' AS dataset, count(*) AS sales, sum(sale_total_price) AS revenue FROM mock_data
UNION ALL
SELECT 'fact', count(*), sum(total_price) FROM snowflake.fact_sales;

SELECT c.name AS category, sum(f.quantity) AS units_sold, sum(f.total_price) AS revenue
FROM snowflake.fact_sales f
JOIN snowflake.dim_product p USING (product_id)
JOIN snowflake.dim_product_category c USING (category_id)
GROUP BY c.name
ORDER BY revenue DESC;
```
