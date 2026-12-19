#!/bin/bash

# Кольори
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Початкові значення
CONFIG_FILE="/etc/count-files.conf"

TARGET_DIR="."
EXTENSION=""
RECURSIVE=false
COUNT_ONLY=false

# Завантаження конфігурації
if [[ -f "$CONFIG_FILE" ]]; then
    # shellcheck disable=SC1090
	source "$CONFIG_FILE"
fi

# Функція виведення довідки
show_help() {
    echo "Використання: $0 [параметри]"
    echo ""
    echo "Параметри:"
    echo "  -d        Шлях до директорії"
    echo "  -e        Розширення файлів"
    echo "  -r        Рекурсивний пошук"
    echo "  -c        Вивести тільки кількість файлів"
    echo "  -h        Виведення довідки"
}

# Обробка параметрів командного рядка
while getopts ":d:e:rhc" opt; do
    case "$opt" in
        d)
            TARGET_DIR="$OPTARG"
            ;;
        e)
            EXTENSION="${OPTARG#.}"
            ;;
        r)
            RECURSIVE=true
            ;;
        c)
            COUNT_ONLY=true
            ;;
        h)
            show_help
            exit 0
            ;;
        :)
            echo -e "${RED}Помилка: параметр -$OPTARG потребує значення${NC}"
            exit 1
            ;;
        \?)
            echo -e "${RED}Невідомий параметр: -$OPTARG${NC}"
            show_help
            exit 1
            ;;
    esac
done

# Перевірка існування директорії
if [[ ! -d "$TARGET_DIR" ]]; then
    echo -e "${RED}Помилка: директорія '$TARGET_DIR' не існує!${NC}"
    exit 1
fi

# Визначення режиму пошуку
if [[ "$RECURSIVE" == true ]]; then
    DEPTH=()
else
    DEPTH=(-maxdepth 1)
fi

# Підготовка умов пошуку
FIND_ARGS=("$TARGET_DIR" "${DEPTH[@]}" -type f)

# Додавання фільтра за розширенням
if [[ -n "$EXTENSION" ]]; then
    FIND_ARGS+=(-iname "*.$EXTENSION")
fi

# Підрахунок файлів та їхнього розміру
file_count=0
total_size=0

while IFS= read -r -d '' file; do
    size=$(stat -c '%s' -- "$file" 2>/dev/null) || continue
    ((file_count++))
    ((total_size += size))
done < <(find "${FIND_ARGS[@]}" -print0 2>/dev/null)

# Виведення тільки кількості файлів
if [[ "$COUNT_ONLY" == true ]]; then
    echo "$file_count"
    exit 0
fi

# Переведення байтів у зручний формат
human_size=$(numfmt --to=iec-i --suffix=B "$total_size")

# Виведення результатів
echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}       АНАЛІЗ ФАЙЛОВОЇ СИСТЕМИ${NC}"
echo -e "${BLUE}========================================${NC}"

echo -e "Директорія: ${YELLOW}$TARGET_DIR${NC}"

if [[ -n "$EXTENSION" ]]; then
    echo -e "Розширення: ${YELLOW}.$EXTENSION${NC}"
else
    echo "Розширення: усі"
fi

if [[ "$RECURSIVE" == true ]]; then
    echo "Режим: рекурсивний"
else
    echo "Режим: тільки поточна директорія"
fi

echo "----------------------------------------"
echo -e "${GREEN}РЕЗУЛЬТАТИ:${NC}"
echo "Кількість файлів: $file_count"
echo "Загальний розмір: $human_size"
echo "Розмір у байтах: $total_size"
echo "----------------------------------------"

if [[ "$file_count" -eq 0 ]]; then
    echo -e "${YELLOW}Файлів не знайдено.${NC}"
else
    echo -e "${GREEN}Аналіз успішно завершено!${NC}"
fi

exit 0

