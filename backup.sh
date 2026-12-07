
if [ "$#" -ne 2 ]; then
    echo "Использование: $0 <каталог> <IP/маска>"
    echo "Пример: $0 /home/student/docs 192.168.1.0/24"
    exit 1
fi

BACKUP_DIR="$1"
NETWORK="$2"

if [[ "$BACKUP_DIR" != /* ]]; then
    echo "Ошибка: каталог должен быть задан абсолютным путём"
    exit 1
fi

if [ ! -d "$BACKUP_DIR" ]; then
    echo "Ошибка: $BACKUP_DIR не существует или не является каталогом"
    exit 1
fi

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
CALC_BIN="$SCRIPT_DIR/network_calc"

if [ ! -x "$CALC_BIN" ]; then
    echo "Ошибка: не найден исполняемый файл $CALC_BIN"
    exit 1
fi

FTP_USER="ftpbackup"
FTP_PASS="backup123"

DIR_NAME=$(basename "$BACKUP_DIR")
ARCHIVE_NAME="${DIR_NAME}_$(date +%Y%m%d_%H%M%S).tar.gz"
ARCHIVE_PATH="/tmp/$ARCHIVE_NAME"

tar -czf "$ARCHIVE_PATH" \
    --exclude='./backup_cron.log' \
    --exclude='./backup_systemd.log' \
    --exclude='./backup.sh' \
    --exclude='./network_calc' \
    --exclude='./network_calc.c' \
    -C "$BACKUP_DIR" .

if [ $? -ne 0 ]; then
    echo "Ошибка создания архива"
    exit 1
fi
echo "Архив создан: $ARCHIVE_PATH"

IP_LIST=$("$CALC_BIN" "$NETWORK")

if [ -z "$IP_LIST" ]; then
    echo "Ошибка: не удалось получить список IP-адресов"
    rm -f "$ARCHIVE_PATH"
    exit 1
fi

FTP_FOUND=0
for IP in $IP_LIST; do
    echo "Проверка FTP на $IP"
    
    if (echo > /dev/tcp/"$IP"/21) 2>/dev/null; then
        echo "Найден FTP-сервер на $IP, отправляем архив"
        curl -T "$ARCHIVE_PATH" "ftp://$FTP_USER:$FTP_PASS@$IP/uploads/$ARCHIVE_NAME" --connect-timeout 5 --max-time 30
        
        if [ $? -eq 0 ]; then
            echo "Архив успешно отправлен на $IP"
            FTP_FOUND=1
            break
        else
            echo "Не удалось отправить на $IP, ищем следующий"
        fi
    fi
done

rm -f "$ARCHIVE_PATH"

if [ "$FTP_FOUND" -eq 0 ]; then
    echo "Ошибка: не найден доступный FTP-сервер"
    exit 1
fi

echo "Резервное копирование успешно завершено"
exit 0
