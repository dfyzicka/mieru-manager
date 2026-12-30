# Contributing / Участие в проекте

Run from the repository root on Linux without sudo. The tests use temporary files, generated credentials, a simulated Docker engine and offline release data.

Из корня проекта в Linux без sudo запустите проверки. В тестах используются временные каталоги и имитация Docker и GitHub.

Regenerate only after an intentional change to the manager.

```bash
sha256sum mieru.sh > SHA256SUMS
```

```bash
bash tests/check.sh
```

Include the reason for the change, tested OS, reproduction steps and a regression test. Keep both guides and built-in help in sync. Use only example domains and documentation IP ranges. Never upload runtime files or an actual QR code.

Опишите причину изменения, ОС и шаги проверки. Добавьте тест, обновите обе инструкции и справку. Используйте вымышленные адреса. Перед отправкой проверьте `git diff --cached`.

For deployment changes, test on a disposable VM with a local Docker Engine. Check install, a real client connection, restart, user changes, address changes, upgrade and removal. Verify unrelated containers remain untouched. State clearly which checks were simulated.
