# Диагностика

[К началу](../README.md) · [English](#english)

## Перед изменениями

Сохраните копию конфигурации в закрытом каталоге root. Архив содержит пароли. Команда не включает Docker-том с метриками, образ и сам менеджер.

```bash
sudo bash -c 'umask 077; tar -C /opt -czf "/root/mieru-$(date +%Y%m%d-%H%M%S).tar.gz" mieru'
```

Перенесите архив в защищённое хранилище. Для восстановления понадобится совместимая установка. Не распаковывайте старый архив поверх работающего сервера. Автоматического импорта архива нет.

## Статус долго не возвращается

Откройте вторую SSH-сессию и выполните команды по очереди.

```bash
sudo docker ps -a --filter name=^/mita$
```

```bash
sudo docker logs --tail 40 mita
```

```bash
sudo timeout 10 docker exec mita mita status
```

```bash
echo $?
```

```bash
sudo docker port mita
```

| Симптом | Что проверить |
|---|---|
| Код 124 | Проверка не завершилась за 10 секунд. Проверьте логи и состояние Docker |
| RUNNING, но клиент не подключается | Сравните адрес из `sudo mieru ip` и порт из `docker port` с профилем клиента. Проверьте правила хостера |
| В логе нет metrics.pb при первом запуске | Если затем появился RUNNING, отсутствие прежней статистики само по себе запуску не помешало |
| Нет доступа к /opt/mieru | Используйте `sudo mieru`. Права каталога менять не нужно |
| Скрипт не узнаёт установку | Сверьте имя контейнера, владельца каталога, список файлов и том. Не удаляйте данные ради обхода проверки |
| Ошибка сборки или GitHub API | Проверьте DNS, свободное место через `df -h /opt` и доступ к [релизам](https://github.com/enfein/mieru/releases) |

После сбоя переключения проверьте оставшиеся контейнеры и резервные каталоги до повторного запуска.

```bash
sudo docker ps -a --filter name=mita
```

```bash
sudo find /opt -maxdepth 1 -name '.mieru-old-*' -print
```

Если обнаружили старый контейнер или каталог, сохраните его до проверки новой установки. Не запускайте reset для диагностики.

## English

[Back to the English guide](../README.en.md)

Before upgrades, use the backup command at the top of this page. The archive contains passwords and excludes the metrics volume, image and manager. Keep a protected copy off the server. There is no automated archive restore. Avoid overwriting a live installation.

Run the diagnostic commands above from another SSH session. Exit code 124 means the status check timed out. RUNNING confirms local RPC status. Check the advertised address, published TCP port, DNS and provider firewall separately. Missing historical metrics on first startup are expected if the server then reaches RUNNING.

After an interrupted upgrade, check the last two commands for old containers and backup directories. Preserve those until recovery is complete. Never use reset as a troubleshooting shortcut. Remove credentials, hostnames and IPs from reports.
