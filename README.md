# Список справ — базовий State Management у Flutter

**Практична робота 6.1.** State Management · «Програмування для мобільних платформ»
**Варіант 2:** Список справ
**Виконав:** Бойко Вадим, група АЛК-43

Todo-застосунок: додавання справи з назвою й необов'язковим описом, позначення «виконано»,
видалення свайпом з «Скасувати», фільтр «Усі / Активні / Виконані», екран редагування,
лічильник «виконано N з M» в AppBar. Сторонніх пакетів стану немає — лише Flutter SDK.

## Запуск

```bash
flutter pub get
flutter run -d chrome      # ціль — web: Android SDK на навчальному ноутбуці не встановлено
flutter test               # 10 тестів: модель, сховище, віджети, перевірка перебудов
flutter analyze            # No issues found!
```

Два етапи позначено тегами:

```bash
git checkout stage-1-lifting     # стан піднято в HomePage (setState + колбеки)
git checkout stage-2-inherited   # ChangeNotifier + InheritedNotifier
git checkout main
```

## Структура `lib/`

```
lib/
├── main.dart                   TodoApp: створює TodoStore, dispose(), TodoScope над MaterialApp
├── models/
│   ├── todo.dart               Todo — незмінний клас, const-конструктор, copyWith, ==
│   └── todo_filter.dart        enum TodoFilter: Усі / Активні / Виконані
├── state/
│   ├── todo_store.dart         TodoStore extends ChangeNotifier: add, toggle, update, remove, restore
│   └── todo_scope.dart         TodoScope extends InheritedNotifier: of(context) і read(context)
├── screens/
│   ├── todo_list_screen.dart   головний екран, фільтр у setState
│   └── edit_todo_screen.dart   редагування, контролери звільняються в dispose()
└── widgets/
    ├── new_todo_form.dart      поле нової справи + опис, помилка порожньої назви
    ├── filter_bar.dart         SegmentedButton фільтра
    ├── todo_list_view.dart     ListView.builder, підписаний на сховище
    ├── todo_tile.dart          Dismissible + Checkbox + ListTile
    └── done_counter.dart       «виконано N з M»
```

## Таблиця стану

| Дані | Де живуть (етап 2) | Тип стану | Чому саме там |
|---|---|---|---|
| Перелік справ | `TodoStore` (ChangeNotifier) у `TodoScope` | стан застосунку | потрібен списку, лічильнику в AppBar, формі додавання й екрану редагування — тобто кільком екранам |
| Лічильник «виконано N з M» | обчислюється в `TodoStore` (`doneCount`, `total`) | похідний | не зберігається окремо, щоб не розійтися з переліком |
| Обраний фільтр | `_TodoListScreenState._filter` (setState) | ефемерний | потрібен лише цьому екрану; після перезапуску скидається — це нормально |
| Текст нової справи, опис, помилка, «показати опис» | `_NewTodoFormState` (контролери + setState) | ефемерний | живе, поки користувач друкує; іншим віджетам не потрібен |
| Поля редагування, перемикач «Виконано» | `_EditTodoScreenState` | ефемерний | чернетка змін; у сховище потрапляє лише після «Зберегти» |
| Справа, щойно видалена свайпом | замикання `SnackBarAction` (справа + позиція) | тимчасовий | потрібен лише для «Скасувати» → `restore(todo, index)` |

На **етапі 1** перелік справ жив у `_HomePageState` (спільний предок) і передавався вниз
конструктором `TodoListScreen(todos: …)`, а зміни — вгору колбеками `onAdd`, `onToggle`,
`onUpdate`, `onRemove`, `onRestore`. Екран редагування отримував `onSave` через `Navigator.push`.
На **етапі 2** ці параметри прибрано: `DoneCounter` і `TodoListView` викликають `TodoScope.of(context)`
(з підпискою), а `NewTodoForm` та `EditTodoScreen` — `TodoScope.read(context)` (без підписки, лише
щоб викликати метод).

## Журнал перебудов

У ключових віджетах стоїть `debugPrint('build: <Віджет>')`. Сценарій `tool/scenario.js` виконує дії
в реальному браузері й збирає консоль. Повні журнали: `docs/rebuilds_stage1.log`, `docs/rebuilds_stage2.log`.

**Дія: позначити одну справу «виконано».**

| Етап 1 (setState у HomePage) | Етап 2 (InheritedNotifier) |
|---|---|
| `build: HomePage` | — |
| `build: TodoListScreen` | — |
| `build: NewTodoForm` | — |
| `build: FilterBar` | — |
| `build: TodoTile #3`, `#2`, `#1` | `build: TodoListView` |
| `build: DoneCounter` | `build: TodoTile #3`, `#2`, `#1` |
| | `build: DoneCounter` |

Висновок: на етапі 2 **поле нової справи не перебудовується** при позначенні справи
(вимога варіанта), так само `TodoListScreen` і `FilterBar`. Перебудовуються лише ті, хто
підписаний через `of(context)`: список і лічильник. Це ж перевіряє тест
`позначення справи не перебудовує форму нової справи` у `test/store_test.dart`.

**Дія: перемкнути фільтр «Активні»** — на обох етапах перебудовуються `TodoListScreen`, `FilterBar`
і список: фільтр — ефемерний стан цього екрана. Сховище при цьому не змінюється, `DoneCounter`
на етапі 2 не перебудовується.

**Дія: введення тексту в поле нової справи** — у журналі порожньо: текст живе в
`TextEditingController`, перебудова не потрібна.

## Скриншоти (етап 2)

| | |
|---|---|
| ![Порожній список](docs/s2_01_empty.png) | ![Помилка порожньої назви](docs/s2_02_validation.png) |
| Порожній список | Порожня назва — помилка |
| ![Список](docs/s2_03_list.png) | ![Фільтр Активні](docs/s2_04_filter_active.png) |
| Три справи, одна виконана, лічильник 1 з 3 | Фільтр «Активні» |
| ![Скасувати](docs/s2_05_undo_snackbar.png) | ![Редагування](docs/s2_06_edit.png) |
| Видалення свайпом, SnackBar «Скасувати» | Екран редагування |
| ![Після редагування](docs/s2_07_after_edit.png) | |
| Зміна одразу видна в списку | |

Скриншоти етапу 1 — `docs/s1_*.png` (вигляд той самий, відрізняється лише журнал перебудов).

## Тести

`test/widget_test.dart` — модель (`copyWith`, фільтри) і сценарії на екрані: помилка порожньої назви,
лічильник, фільтр, свайп + «Скасувати», редагування.
`test/store_test.dart` — методи `TodoStore` і кількість сповіщень, перевірка точкових перебудов.

## Труднощі

- Екран редагування — окремий маршрут `Navigator`, тож `TodoScope` поставлено **над** `MaterialApp`:
  інакше маршрут не бачив би сховища.
- Тест перебудов підміняє `debugPrint`; Flutter вимагає повернути його до кінця тіла тесту
  (`addTearDown` запізно — падає перевірка «foundation debug variable was changed»), тому `try/finally`.
- Щоб форма не перебудовувалася, вона не повинна підписуватися на сховище: для колбеків
  використано `read()` (`getInheritedWidgetOfExactType`), а не `of()`.
- «Скасувати» має повернути справу на те саме місце: `remove()` повертає індекс, `restore()` вставляє за ним.
- Ціль — Flutter web: Android SDK і Visual Studio C++ на ноутбуці не встановлені,
  тому `flutter create --platforms web`.
