# Security

Run the manager only on a host you administer. Read the script before running it as root. The build downloads the latest upstream release by tag and uses its Dockerfile. It does not independently verify upstream signatures. The local checksum covers the manager script only.

Treat every connection URI, QR image and generated client profile as a password. Server credentials are stored in plaintext under `/opt/mieru`. Keep backups encrypted and outside the project. If a link leaks, create a replacement login, move devices to it and delete the exposed login. Removing a post alone does not revoke access.

For sensitive reports use **Security → Report a vulnerability** if the repository has private reporting enabled. Otherwise ask for a private channel in a public issue without posting details. Report upstream issues to [Mieru](https://github.com/enfein/mieru/security).

## Безопасность

Скрипт работает от root и собирает образ по Dockerfile из актуального тега Mieru. Подпись тега отдельно не проверяется. Контрольная сумма в проекте относится только к скрипту.

Ссылки, QR-коды и конфиги содержат пароли. Храните резервные копии в зашифрованном виде отдельно от репозитория. При утечке создайте новый логин, переведите на него устройства и удалите старый логин.

Для сообщения об уязвимости используйте приватную форму в разделе Security, если она доступна. Иначе запросите закрытый канал связи через issue без публикации технических подробностей.
