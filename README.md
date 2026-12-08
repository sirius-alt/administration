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

Вывод:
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

Вывод:
```
Архив создан: /tmp/student_20261208_152920.tar.gz
Проверка FTP на 127.0.0.1
Найден FTP-сервер на 127.0.0.1, отправляем архив
  % Total    % Received % Xferd  Average Speed  Time    Time    Time   Current
                                 Dload  Upload  Total   Spent   Left   Speed
100  91599   0      0 100  91599      0 952.6k                              0
Архив успешно отправлен на 127.0.0.1
Резервное копирование успешно завершено
```

### 6. Проверка результата

```bash
ls -l /home/ftpbackup/uploads/
```

Вы должны увидеть архив вида `student_20261207_172141.tar.gz`.

### Через crontab

```bash
crontab -e

SHELL=/bin/bash
* * * * * /home/student/backup.sh /home/student 127.0.0.0/30 >> /home/student/backup_cron.log 2>&1
```

```bash
crontab -l
```

Вывод:
```
SHELL=/bin/bash
* * * * * /home/student/backup.sh /home/student 127.0.0.0/30 >> /home/student/backup_cron.log 2>&1
```

### Через systemd

```bash
sudo cp configs/backup-lab.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl start backup-lab.service
sudo systemctl status backup-lab.service
sudo journalctl -u backup-lab.service --no-pager -n 15
```

## Примеры работы

### Запуск скрипта

```bash
./backup.sh /home/student 127.0.0.0/30
```

```
Архив создан: /tmp/student_20261208_153448.tar.gz
Проверка FTP на 127.0.0.1
Найден FTP-сервер на 127.0.0.1, отправляем архив
  % Total    % Received % Xferd  Average Speed  Time    Time    Time   Current
                                 Dload  Upload  Total   Spent   Left   Speed
100  91681   0      0 100  91681      0 744.5k                              0
Архив успешно отправлен на 127.0.0.1
Резервное копирование успешно завершено
```

### Запуск через systemd

```bash
sudo systemctl daemon-reload
sudo systemctl start backup-lab.service
sudo systemctl status backup-lab.service
```

```
Dec 08 15:37:53 DESKTOP-49916C7 bash[797]: Архив создан: /tmp/student_20261208_153753.tar.gz
Dec 08 15:37:53 DESKTOP-49916C7 bash[797]: Проверка FTP на 127.0.0.1
Dec 08 15:37:53 DESKTOP-49916C7 bash[797]: Найден FTP-сервер на 127.0.0.1, отправляем архив
Dec 08 15:37:53 DESKTOP-49916C7 bash[808]:   % Total    % Received % Xferd  Average Speed  Time    Time    Time   Curre>
Dec 08 15:37:53 DESKTOP-49916C7 bash[808]:                                  Dload  Upload  Total   Spent   Left   Speed
Dec 08 15:37:54 DESKTOP-49916C7 bash[808]: [390B blob data]
Dec 08 15:37:54 DESKTOP-49916C7 bash[797]: Архив успешно отправлен на 127.0.0.1
Dec 08 15:37:54 DESKTOP-49916C7 bash[797]: Резервное копирование успешно завершено
```

### Запуск через crontab

```bash
sudo service cron status
cat /home/student/backup_cron.log
```

```
Архив создан: /tmp/student_20261208_155301.tar.gz
Проверка FTP на 127.0.0.1
Найден FTP-сервер на 127.0.0.1, отправляем архив
  % Total    % Received % Xferd  Average Speed  Time    Time    Time   Current
                                 Dload  Upload  Total   Spent   Left   Speed
100  91680   0      0 100  91680      0  1.04M                              0
Архив успешно отправлен на 127.0.0.1
Резервное копирование успешно завершено
```
