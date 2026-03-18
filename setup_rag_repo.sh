#!/bin/bash

# 4. Инициализация Git-репозитория
git init

# Переименование стандартной ветки в main (по современным стандартам)
git branch -M main

# 5. Первый коммит (необходим для создания веток)
git add .
git commit -m "Initial commit: Создана базовая структура монорепозитория для RAG-системы"

echo "✅ Создана главная ветка: main"

# 6. Создание ветки интеграции (develop)
git checkout -b develop
echo "✅ Создана и активна ветка: develop"

# 7. Создание тестовой функциональной ветки от develop
git checkout -b feature/pdf-parser
echo "✅ Создана и активна функциональная ветка: feature/pdf-parser"

echo "🎉 Готово! Репозиторий успешно настроен."

