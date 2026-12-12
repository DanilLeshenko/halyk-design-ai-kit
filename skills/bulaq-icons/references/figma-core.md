# Figma: подготовка иконки и хранение в Bulaq Core

## Где что лежит сейчас (на 04.12.2026)
- Библиотека **💧 Bulaq Core**. Иконки тапбара: компоненты `Default/<Раздел>` и `Active/<Раздел>` (пример ключа: Default/Главная `e921ac4c411edc152af5f9026f53ba41545a4a5a`). Общие иконки: около 20 `ic_*` (ic_info, ic_search, ic_close, ic_chevronLeft/Right, ic_plus, ic_check, ic_more, ic_sort, ic_map, ic_profile, ic_star, ic_calendar_outline, ic_faq, ic_placeholder…), часть как набор с вариантом `Size=24px`.
- Токены цвета (Bulaq Core → Colors): `Icon/Primary`, `Icon/Secondary`, `Icon/Tertiary`, `Icon/Accent`, `Icon/Inverse`, `Icon/Disabled`.
- Чего нет в Core, бывает в прод-библиотеке приложения (например «01 - Icons_OB-X»). Ищи `search_design_system` по всем библиотекам, но тянуть в Core только перерисованное по style.md.
- Черновые иконки Ресторанов (03.12.2026) лежат в файле 🧱 Bulaq Components, страница «↳ ✅ TabBar», секция «Иконки» (`icon/m/receipt`, `heart`, `chat-sparkle`, `halyk` и их `-filled`). Их SVG — в `../icons/drawn/`.

## Целевая структура хранения в Core (предложено 04.12.2026, страница создаётся после «го» владельца DS)
Страница **`Icons`** в Bulaq Core:
1. Секция `Правила`: сетка 24 с зонами 3…21 и 2…22, толщина 1.8, пары Outline/Filled, токены, «можно / нельзя», ссылка на этот скилл.
2. Секции по смыслу (внутри сетка компонентов, по алфавиту): `Навигация и тапбар`, `Деньги и платежи`, `Документы`, `Общение`, `Профиль и безопасность`, `Действия и статусы`, `Сервисы` (рестораны, авто, тревел…).
3. Секция `Бренд`: знаки Halyk и партнёров. Не иконки, правила рисования к ним не применяются, только официальные векторы.
4. Секция `На ревью`: новые иконки до утверждения, с подписью автор/дата. После «ок» переносятся в свою секцию и публикуются.
5. Фрейм `Changelog`: дата, что добавлено/заменено, кто.

Страница **`Icons · исходники`**: те же иконки со штрихами (редактируемые), имя с суффиксом `_src`. Не публикуются.

## Нейминг (утверждено 04.12.2026)
- Иконка = набор компонентов `ic_<объект>` (как уже принято в Core), варианты `Size=24px` и `Style=Outline | Filled`. Объект по-английски, camelCase, по предмету, а не по функции: `ic_receipt`, `ic_heart`, `ic_chatSparkle`, `ic_homeForkKnife`.
- Бренд: `logo_halyk` с вариантами `Style=Library | Tabbar`.
- В описании компонента: русское и английское название, синонимы для поиска, где используется. Пример: «Чек, история заказов, receipt, order history. Тапбар Ресторанов».
- Старые `Default/*` и `Active/*` не удалять: на них стоят инстансы. Пометить в описании «Устарело → ic_…» и заменить в барах, когда новый набор утвердят.

## Структура одного компонента (по докладу «Пуленепробиваемые иконки», DS Ozon)
```
ic_receipt (Size=24px, Style=Outline)   COMPONENT 24×24, без заливки
└─ Union                                 BOOLEAN_OPERATION, заливка #000 (НЕ привязана к токену)
   └─ Vector                             один векторный слой, заливки нет
```
- Чёрный непривязанный цвет в мастере специально: в макете сразу видно, где иконку забыли покрасить токеном.
- Штрихов нет: всё переведено в заливку (Outline stroke → Union → Flatten), лишние точки убраны.
- Constraints у Union: Center/Center (или Scale), чтобы иконка не ломалась при ресайзе.
- Проверка: в кнопке или табе покрась инстанс токеном, смени иконку через Instance swap — цвет должен остаться.

## Код Plugin API (use_figma): SVG со штрихами → готовый компонент
```js
// svg — строка SVG 24×24 со штрихами; name — например 'Size=24px, Style=Outline'
const tmp = figma.createNodeFromSvg(svg);
const parts = [];
for (const n of tmp.findAll(n => n.type === 'VECTOR')) {
  const hasStroke = n.strokes.length > 0 && n.strokeWeight > 0;
  const hasFill = n.fills.length > 0;
  if (hasStroke) { const o = n.outlineStroke(); if (o) parts.push(o); }
  if (hasFill) parts.push(n); else if (hasStroke) n.remove();
}
const merged = figma.union(parts, tmp);
const vec = figma.flatten([merged], tmp);
const comp = figma.createComponent();
comp.resize(24, 24); comp.fills = []; comp.name = name;
comp.x = tmp.x; comp.y = tmp.y;           // потом перенеси в нужную секцию
comp.appendChild(vec);                    // x/y внутри сохраняются
const u = figma.union([vec], comp);
u.name = 'Union'; u.fills = [{ type: 'SOLID', color: { r: 0, g: 0, b: 0 } }];
u.constraints = { horizontal: 'CENTER', vertical: 'CENTER' };
vec.name = 'Vector'; vec.fills = [];
tmp.remove();
return { id: comp.id, w: comp.width, h: comp.height };
```
После — `get_screenshot` компонента и сравнение с эталоном. Если Union показывает «дыры» не там, где надо, проверь направление контуров (evenodd) в исходном SVG.

Filled удобнее собирать прямо в SVG (силуэт + 0.9, прорези 1.5) и прогонять через тот же код. Вариант в Figma: тело с обводкой 1.8 → Outline stroke → Union с заливкой тела (получится контур +0.9); детали с обводкой 1.5 → Outline stroke → Subtract из силуэта.

## Порядок выкладки
1. Нарисовал и проверил на листе (SKILL.md, шаги 3–4).
2. Создал компоненты в секции `На ревью` (или в своём черновом файле / ветке Core).
3. Показал владельцу DS лист «было / стало / эталон».
4. После «ок»: перенос в секцию, исходник в `Icons · исходники`, запись в `Changelog`, публикация библиотеки с описанием изменений.
5. Замена инстансов в макетах: Instance swap, цвет токеном.
