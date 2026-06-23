"""
generate_sample_data.py
========================
Генерирует расширенный синтетический набор складских транзакций
(имитация выгрузки из таблицы Transactions + справочника Items),
чтобы было на чём показать визуализацию и анализ тренда
на защите без необходимости вручную вбивать сотни строк в БД.

Результат: transactions_sample.csv
Поля: transaction_id, item_id, item_name, category, operation_type,
      quantity, transaction_date
"""
import os
import csv
import random
from datetime import datetime, timedelta

random.seed(7)

CATEGORIES = {
    "Электроника": ["Бейсіз тінтуір", "USB-кабель", "Құлаққап", "Веб-камера"],
    "Канцелярия": ["A4 қағазы", "Шарикті қалам", "Дәптер", "Сте́плер"],
    "Құрылыс материалдары": ["Цемент", "Бояу", "Шегелер", "Кірпіш"],
    "Тағам өнімдері": ["Күріш", "Қант", "Май", "Ұн"],
}

# Сформируем 16 товаров с базовым уровнем расхода (разный для категорий)
items = []
item_id = 1
for category, names in CATEGORIES.items():
    for name in names:
        base_daily_outflow = {
            "Электроника": 4,
            "Канцелярия": 12,
            "Құрылыс материалдары": 6,
            "Тағам өнімдері": 25,
        }[category]
        items.append({
            "item_id": item_id,
            "item_name": name,
            "category": category,
            "base_outflow": base_daily_outflow,
        })
        item_id += 1

start_date = datetime(2025, 10, 1)
n_days = 180  # ~6 месяцев истории

rows = []
trans_id = 1
for day_offset in range(n_days):
    current_date = start_date + timedelta(days=day_offset)

    for item in items:
        # Приход — нерегулярный, примерно раз в 5-9 дней крупной партией
        if random.random() < 0.15:
            qty_in = max(10, int(random.gauss(item["base_outflow"] * 12, item["base_outflow"] * 3)))
            rows.append({
                "transaction_id": trans_id,
                "item_id": item["item_id"],
                "item_name": item["item_name"],
                "category": item["category"],
                "operation_type": "Кіріс",
                "quantity": qty_in,
                "transaction_date": current_date.strftime("%Y-%m-%d"),
            })
            trans_id += 1

        # Расход — почти каждый день, по нормальному распределению вокруг базового уровня
        qty_out = max(0, int(random.gauss(item["base_outflow"], item["base_outflow"] * 0.4)))
        if qty_out > 0:
            rows.append({
                "transaction_id": trans_id,
                "item_id": item["item_id"],
                "item_name": item["item_name"],
                "category": item["category"],
                "operation_type": "Шығыс",
                "quantity": qty_out,
                "transaction_date": current_date.strftime("%Y-%m-%d"),
            })
            trans_id += 1

        # Редкие списания (порча/брак)
        if random.random() < 0.01:
            qty_write_off = max(1, int(random.gauss(item["base_outflow"] * 0.5, 2)))
            rows.append({
                "transaction_id": trans_id,
                "item_id": item["item_id"],
                "item_name": item["item_name"],
                "category": item["category"],
                "operation_type": "Есептен шығару",
                "quantity": qty_write_off,
                "transaction_date": current_date.strftime("%Y-%m-%d"),
            })
            trans_id += 1

current_dir = os.path.dirname(os.path.abspath(__file__))
csv_path = os.path.join(current_dir, "transactions_sample.csv")


print(f"Сгенерировано {len(rows)} строк транзакций по {len(items)} товарам -> transactions_sample.csv")
