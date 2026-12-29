# Сборка TulevaFPS

GitHub Actions workflow добавлен в `.github/workflows/build.yml`.

**Важно:** текущая версия — ранний прототип. Workflow попробует экспортировать Windows и Android, но успешная сборка ещё не подтверждена. Если Godot обнаружит ошибки проекта или не настроенный Android SDK/export preset, job завершится ошибкой; смотри вкладку Actions.

После успешного запуска архив сборок будет доступен в Actions → TulevaFPS builds → Artifacts. Это пока не релиз игры.
