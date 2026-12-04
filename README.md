# Task Manager CI/CD — вариант 11

Учебное REST-приложение на Java 21 и Spring Boot для управления задачами. Данные хранятся в памяти. В проект включены исходники из `all_code Java.docx.pdf`, восстановленные с учётом переносов строк, и отдельная конфигурация сборки Maven.

| Часть | Индивидуальное задание | Файлы |
|---|---|---|
| 1. Jenkins | Уведомить о результате сборки в учебном канале Discord | `Jenkinsfile` |
| 2. GitHub Actions | Собрать Docker-образ, запустить контейнер и проверить готовность приложения | `.github/workflows/ci.yml`, `Dockerfile`, `scripts/check-readiness.sh` |

## 1. Локальная сборка (Windows, PowerShell)

Установи JDK 21, Maven и Git. Распакуй ZIP. В Проводнике открой папку, где лежит `pom.xml`, и запусти в ней PowerShell.

```powershell
java -version
mvn -version
git --version
mvn -B -ntp clean verify
```

Команда Maven компилирует код, запускает модульные и интеграционные тесты и сохраняет результаты:

- `target/surefire-reports/` — модульные тесты.
- `target/failsafe-reports/` — интеграционные тесты.
- `target/site/jacoco/index.html` — покрытие тестами.
- `target/task-manager-cicd-1.0.0.jar` — приложение.

Можно запустить JAR в одном PowerShell:

```powershell
java -jar .\target\task-manager-cicd-1.0.0.jar --server.port=18080
```

В другом окне:

```powershell
curl.exe -i http://127.0.0.1:18080/api/tasks
```

Ожидается `HTTP 200` и JSON. На свежем экземпляре ответ `[]` корректен. Останови приложение через Ctrl+C.

## 2. Свой репозиторий GitHub

На GitHub создай пустой репозиторий `task-manager-cicd-lab`. Выбери Private, если нужен закрытый репозиторий. При создании оставь README, лицензию и .gitignore выключенными — эти настройки не нужны для импорта существующей папки.

В PowerShell, открытом рядом с `pom.xml`:

```powershell
git init -b main
git add .
git status --short
git commit -m "Add Task Manager CI lab variant 11"
git remote add origin https://github.com/ТВОЙ_ЛОГИН/task-manager-cicd-lab.git
git push -u origin main
```

Замени `ТВОЙ_ЛОГИН` своим логином. Если Git ещё не знает имя и почту, задай их через `git config user.name "Твоё имя"` и `git config user.email "Твоя почта"`, затем повтори commit и push. В GitHub должны появиться `pom.xml`, `Jenkinsfile`, `Dockerfile`, `src/` и `.github/workflows/ci.yml`.

## 3. Jenkins — базовый запуск и Discord

1. Используй Jenkins преподавателя или запусти локальный Jenkins LTS. На локальном стенде контроллер можно запустить командой `java -jar jenkins.war --httpListenAddress=127.0.0.1 --httpPort=8888`.
2. Нужен подключённый Windows-агент с меткой `windows-java21-agent`. Для своего стенда открой **Manage Jenkins → Nodes → New Node**, создай **Permanent Agent**, укажи метку и рабочую папку, выбери подключение агента к контроллеру и выполни команду со страницы узла. Если агент подключается через WebSocket, в команде будет `-webSocket`. Проверь доступность Java, Maven и Git под учётной записью, от которой работает агент.
3. Проверь плагины **Pipeline**, **Git**, **JUnit**, **Timestamper** и **Credentials Binding**.
4. Создай задание **Pipeline**. В Definition выбери **Pipeline script from SCM → Git**. Укажи HTTPS-адрес своего репозитория, ветку `*/main` и Script Path `Jenkinsfile`. Для приватного репозитория выбери учётные данные Jenkins типа **Username with password**, где пароль — токен GitHub с правом чтения репозитория.
5. Нажми **Build Now**. Если Jenkins покажет **Build with Parameters**, оставь `NOTIFY_DISCORD` выключенным. Проверь этапы, тесты, JaCoCo и JAR в артефактах.
6. В настройках своего Discord-сервера создай webhook для учебного текстового канала. Скопируй URL.
7. В Jenkins добавь учётные данные типа **Secret text**. В поле Secret вставь URL, в ID укажи `discord-ci-webhook`. URL хранится только в Jenkins.
8. Снова запусти **Build with Parameters**, включи `NOTIFY_DISCORD`. В **Console Output** ожидается `Discord notification sent: SUCCESS`, в канале — уведомление с номером сборки и тем же статусом.
9. Для отрицательного сценария временно добавь `org.junit.jupiter.api.Assertions.fail("Controlled failure for Jenkins lab");` в конец одного метода `@Test` в `TaskServiceTest.java`. Отправь изменение и запусти Jenkins с включённым уведомлением. Сохрани тестовый отчёт и сообщение `FAILURE`. Удали добавленную строку, закоммить и отправь исправление. Повтори успешный запуск.

## 4. GitHub Actions — Docker readiness check

1. После push открой **Actions → Task Manager CI**. На обычном push запускается сборка на Windows.
2. Нажми **Run workflow**, выбери ветку `main`, включи **Run Docker smoke test** и запусти. Если кнопки нет, проверь, что `.github/workflows/ci.yml` уже есть в основной ветке репозитория.
3. Job **Build and test on Windows** проверит проект и загрузит отчёты и JAR. Job **Docker readiness check** на Linux скачает проверенный JAR, соберёт образ и запустит контейнер. В шаге **Check application readiness** ожидается `GET http://127.0.0.1:18080/api/tasks returned HTTP 200`.
4. Скачай `test-reports-windows` и `task-manager-jar` из **Artifacts**.
5. Для отрицательного сценария создай ветку `feature/docker-negative-test` и замени в её `ci.yml` путь `/api/tasks` на `/api/not-found-for-lab` в шаге **Check application readiness**. Сделай commit и push ветки. Запусти её вручную с включённым Docker. Ожидается `HTTP 404` и красный Docker Job. Для повторной успешной проверки запусти Workflow из `main`.

## 5. Что снять для отчёта

- Терминал с итогом Maven и числом выполненных тестов.
- Jenkins со списком этапов, результатами тестов и артефактами.
- Сообщения Discord о `SUCCESS` и `FAILURE` с номерами запусков.
- GitHub Actions со списком двух Job, артефактами и ответом `HTTP 200`.
- Ошибку Docker Job с `HTTP 404` из учебной ветки и результат повторного успешного запуска.
