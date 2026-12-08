# administration_лаб1

## Описание

Shell-скрипт для автоматического резервного копирования указанного каталога с отправкой архива на первый доступный FTP-сервер в заданной подсети.

## Установка и запуск

### 1. Установка необходимых пакетов

```bash
sudo apt update
sudo apt install gcc curl tar cron proftpd -y
```

### 2. Компиляция программы для расчёта сети

```bash
gcc network_calc.c -o network_calc
chmod +x network_calc
```

Проверка работы:
```bash
./network_calc 192.168.1.0/29
```

Ожидаемый вывод:
```
192.168.1.1
192.168.1.2
192.168.1.3
192.168.1.4
192.168.1.5
192.168.1.6
```

### 3. Подготовка скрипта

```bash
chmod +x backup.sh
```

### 4. Настройка FTP-сервера

```bash
sudo useradd -m -s /bin/bash ftpbackup
echo "ftpbackup:backup123" | sudo chpasswd
sudo mkdir -p /home/ftpbackup/uploads
sudo chown ftpbackup:ftpbackup /home/ftpbackup/uploads
sudo service proftpd start
```

### 5. Запуск скрипта

```bash
./backup.sh /home/student 127.0.0.0/30
```

### 6. Проверка результата

```bash
ls -l /home/ftpbackup/uploads/
```

Вы должны увидеть архив вида `student_20261207_172141.tar.gz`.

### Через crontab

```bash
crontab -e
```

```
0 3 * * * /home/student/backup.sh /home/student 127.0.0.0/30 >> /home/student/backup_cron.log 2>&1
```

Проверка:
```bash
crontab -l
```

### Через systemd

```bash
sudo cp configs/backup-lab.service /etc/systemd/system/
```

```bash
sudo systemctl daemon-reload
```

```bash
sudo systemctl start backup-lab.service
```

```bash
sudo systemctl status backup-lab.service
sudo journalctl -u backup-lab.service --no-pager -n 15
```

## Примеры работы

### Запуск скрипта

### Запуск через systemd
