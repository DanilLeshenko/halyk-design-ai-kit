# AI-набор дизайнера Halyk

> **Как поставить:** скопируйте этот файл целиком в **Claude Code** (приложение Claude → вкладка Code) или в **Codex** и отправьте. Агент всё сделает сам и позовёт вас, только если нужно войти в аккаунт или нажать кнопку.
>
> **Как обновить:** напишите агенту «обнови набор Halyk».

---

## Задача для агента

Установи набор на этот Mac. Общайся с человеком по-русски, коротко.

**Правила**
- Не используй `sudo`, не вводи пароли и токены. Где нужен вход или пароль — дай человеку точную команду или путь и подожди.
- Что уже стоит — не переустанавливай.
- Если шаг упал — покажи ошибку и предложи исправление. Ничего не ставь вместо него.
- В конце — таблица: что было, что поставил, что человеку сделать руками.

Сначала проверь, что есть:
```bash
which brew node git claude codex
```
Дальше делай шаги для того агента, в котором ты работаешь: **Claude** или **Codex**.

### 1. База

Если нет Homebrew — попроси человека выполнить в Терминале (нужен пароль):
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```
Затем:
```bash
brew install node git
```

### 2. Ponytail — обязательно

Сокращает ответы и лишнюю работу агента, экономит токены и лимиты.

Claude:
```bash
claude plugin marketplace add DietrichGebert/ponytail
claude plugin install ponytail@ponytail
```
Codex:
```bash
codex plugin marketplace add DietrichGebert/ponytail
codex plugin add ponytail@ponytail
```
В Codex попроси человека: запустить `codex`, открыть `/hooks`, разрешить два хука ponytail. Если человек работает в приложении Codex — перезапустить его.

Строка расхода внизу Codex (вместо панели ponytail, которая есть только в Claude): добавь в `~/.codex/config.toml` в раздел `[tui]` (нет раздела — создай; `status_line` уже есть — не трогай, спроси человека):
```toml
status_line = ["model-with-reasoning", "context-usage", "used-tokens", "five-hour-limit", "weekly-limit"]
```
Запусти `codex` и проверь, что строка видна. Если нет — попроси человека набрать `/statusline` и выбрать те же пункты: модель, контекст, токены, лимит на 5 часов, лимит на неделю.

### 3. Скиллы Halyk

```bash
git clone <АДРЕС_РЕПОЗИТОРИЯ> ~/halyk-design-ai-kit
bash ~/halyk-design-ai-kit/update.sh
```
Если `git clone` просит логин — попроси человека войти в аккаунт, где лежит репозиторий, и повтори.
Скрипт кладёт скиллы в `~/.claude/skills` (Claude) и `~/.agents/skills` (Codex). Если в новом треде Codex их не видит — скопируй те же папки в `~/.codex/skills`.

**Обновление** (когда человек просит «обнови набор»): `bash ~/halyk-design-ai-kit/update.sh`.

### 4. Figma и рабочие сервисы

Claude:
```bash
claude plugin install figma@claude-plugins-official
claude plugin marketplace add anthropics/knowledge-work-plugins
claude plugin install design@knowledge-work-plugins
```
Остальное человек подключает сам: **claude.ai → Settings → Connectors** → Figma, Atlassian (Jira и Confluence), Notion.

Codex:
```bash
codex mcp add figma --url https://mcp.figma.com/mcp
codex mcp add atlassian --url https://mcp.atlassian.com/v1/mcp
codex mcp add notion --url https://mcp.notion.com/mcp
```
Потом человек входит в каждый: `codex mcp login figma` (и так же `atlassian`, `notion`). Если адрес сервиса не отвечает — найди актуальный в документации этого сервиса.

### 5. Конец

Скажи человеку:
- Всё заработает в **новой** сессии. Приложение Claude или Codex закрыть полностью (Cmd+Q) и открыть заново.
- Дай ему таблицу из раздела «Что в наборе» ниже.

---

## Ponytail

Режим «ленивого опытного коллеги»: агент делает ровно то, что нужно, без лишнего, и отвечает коротко. Меньше текста и лишних шагов — меньше тратится токенов и лимита подписки.

| Команда | Что делает |
|---|---|
| `/ponytail lite` | мягко: делает как просили, более простой вариант только предлагает |
| `/ponytail full` | по умолчанию |
| `/ponytail ultra` | ещё и спорит с лишним в самой задаче |
| `/ponytail off` или «stop ponytail» | выключить |
| `/ponytail-help` | подсказка по командам |

В Claude команды пишутся с приставкой: `/ponytail:ponytail lite`, `/ponytail:ponytail-help`. В Claude над полем ввода есть панель: уровень, цена задачи и время, кнопки «Ревью», «Аудит», «Доска» (все задачи и траты за месяц). В Codex вместо неё строка внизу: сколько токенов ушло на задачу и сколько осталось лимита на 5 часов и на неделю.

## Что в наборе

| Скилл | Когда срабатывает | Пример просьбы |
|---|---|---|
| `bulaq-components` | работа с библиотеками Bulaq Components и Bulaq Core | «Собери этот экран на компонентах Bulaq», «Сверь макет с ДС» |
| `bulaq-icons` | новая иконка или перерисовка в стиле Core | «Нарисуй иконку „кошелёк“ для Bulaq» |
| `figma-dev-handoff` | подготовка макетов к разработке | «Подготовь секцию к передаче в разработку» |
| `html-prototype` | прототип флоу по макетам и видео для презентации | «Собери прототип этого флоу по секции в Figma» |
| `ux-heuristics-audit` | аудит юзабилити | «Проверь этот экран по эвристикам» |
| `design-hypotheses` | гипотезы и эксперименты | «Сформулируй гипотезы для этого решения» |
| `product-discovery` | разбор проблемы до решения | «Разбери задачу: проблема, JTBD, варианты» |

Скиллы срабатывают сами по смыслу просьбы. Ссылку на фрейм Figma можно вставлять прямо в чат.
