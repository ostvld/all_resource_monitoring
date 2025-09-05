#!/bin/bash

# Настройки по умолчанию
N=${1:-5}          # Количество процессов для отображения (по умолчанию 5)
INTERVAL=${2:-60}   # Интервал обновления в секундах (по умолчанию 60)
SORT_BY="memory"   # Сортировка по памяти (можно изменить на "cpu")

# Глобальная переменная для имени лог-файла
LOG_FILE=""

# Функция для создания имени лог-файла с датой и временем
function create_log_filename() {
    local timestamp=$(date +"%Y-%m-%d_%H-%M-%S")
    echo "top_monitor_${timestamp}.log"
}

# Функция для отображения заголовка
function show_header() {
    printf "%-10s %-8s %-8s %-8s %-15s %s\n" "PID" "USER" "MEM(%)" "RSS(MB)" "TIME" "COMMAND"
    echo "----------------------------------------------------------------------------"
}

# Функция для получения информации о процессах
function get_top_processes() {
    # Получаем процессы, сортируем по памяти, берем первые N+1 строк (первая - заголовок)
    ps aux --sort=-%mem | head -n $((N + 1)) | tail -n $N | while read line; do
        pid=$(echo $line | awk '{print $2}')
        user=$(echo $line | awk '{print $1}')
        mem=$(echo $line | awk '{print $4}')
        rss_kb=$(echo $line | awk '{print $6}')
        rss_mb=$(echo "scale=2; $rss_kb / 1024" | bc)
        time=$(echo $line | awk '{print $10}')
        cmd=$(echo $line | awk '{$1=$2=$3=$4=$5=$6=$7=$8=$9=$10=""; print $0}' | sed 's/^ *//')
        
        printf "%-10s %-8s %-8s %-8s %-15s %s\n" "$pid" "$user" "$mem%" "${rss_mb}MB" "$time" "$cmd"
    done
}

# Функция для отображения общей информации о памяти
function show_memory_info() {
    echo "=== ОБЩАЯ ИНФОРМАЦИЯ О ПАМЯТИ ==="
    free -h | head -2
    echo ""
}

# Функция для отображения информации о swap
function show_swap_info() {
    echo "=== ИНФОРМАЦИЯ О SWAP ==="
    free -h | tail -1
    echo ""
}

# Функция для отображения информации о запуске
function show_start_info() {
    echo "=== ЗАПУСК МОНИТОРА ПРОЦЕССОВ ==="
    echo "Время запуска: $(date)"
    echo "Количество отслеживаемых процессов: $N"
    echo "Интервал обновления: $INTERVAL сек."
    echo "Лог-файл: $LOG_FILE"
    echo "============================================================"
    echo ""
}

# Основной цикл
function start() {
    # Создаем имя лог-файла
    LOG_FILE=$(create_log_filename)
    
    # Записываем информацию о запуске
    show_start_info >> "$LOG_FILE"
    
    while true; do
        local current_time=$(date "+%Y-%m-%d %H:%M:%S")
        
        # Выводим на экран и в файл
        echo "Отслеживание топ-$N процессов по использованию памяти"
        echo "Время: $current_time | Интервал: $INTERVAL сек."
        echo "============================================================"
        echo ""
        
        show_memory_info
        show_swap_info
        
        echo "Топ-$N процессов по использованию памяти:"
        show_header
        get_top_processes
        
        echo ""
        echo "Для выхода нажмите Ctrl+C"
        echo ""
        
        # Ждем указанный интервал
        sleep $INTERVAL
        
    done | tee -a "$LOG_FILE"  # Добавляем вывод в лог-файл
}

# Обработка сигналов для красивого завершения
function cleanup() {
    echo ""
    echo "Мониторинг завершен. Лог сохранен в: $LOG_FILE"
    exit 0
}

# Устанавливаем обработчики сигналов
trap cleanup SIGINT SIGTERM

function main() {
    echo "Запуск монитора процессов..."
    sleep 2
    start
}

main
