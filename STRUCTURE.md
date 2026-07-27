# Structure — Bibble Desktop Application

## Information Architecture

### Primary user flows:
1. **Reading flow:** Открытие приложения → выбор книги → выбор главы → чтение стихов → навигация вперед/назад
2. **Comparison flow:** Чтение → открытие панели переводов → выбор дополнительных переводов → параллельное отображение
3. **Study flow:** Чтение → поиск по тексту → переход к результату → сохранение в закладки → добавление заметки
4. **Settings flow:** Доступ к настройкам → изменение шрифта/темы/перевода → возврат к чтению

### Navigation hierarchy:
```
Main App
├── Sidebar (collapsible)
│   ├── Books List (By Testament → By Category → Books)
│   ├── Chapters Grid (for selected book)
│   └── Quick Access (Recent, Bookmarks)
├── Main Content Area
│   ├── Header Bar
│   │   ├── Current Location (Book Chapter:Verse)
│   │   ├── Translation Selector
│   │   └── Action Buttons (Search, Parallel, Settings)
│   ├── Reading View
│   │   ├── Single Column (default)
│   │   └── Parallel Columns (2-3 translations)
│   └── Footer (optional, page navigation)
├── Search Panel (slide-in from right)
├── Bookmarks Panel (slide-in from right)
└── Settings Modal
```

## Layout Description

### Desktop Layout (1200px+ width):
```
┌─────────────────────────────────────────────────────────┐
│ [☰] Бытие 1:1-31        [🔍] [≡] [⚙️] │
├────────┬────────────────────────────────────────────────┤
│        │                                                │
│ БЫТИЕ  │  1 В начале сотворил Бог небо и землю.        │
│        │  2 Земля же была безвидна и пуста, и тьма     │
│ Исход  │  была над бездною, и Дух Божий носился над    │
│        │  водою.                                        │
│ Левит  │                                                │
│        │  3 И сказал Бог: да будет свет. И стал свет.  │
│ Числа  │                                                │
│        │                                                │
│ Второз │                                                │
│        │                                                │
├────────┴────────────────────────────────────────────────┤
│ < Назад │ Страница 1 из 50 │ Вперед >                  │
└─────────────────────────────────────────────────────────┘
```

### Parallel View Layout:
```
┌─────────────────────────────────────────────────────────┐
│ [☰] Бытие 1:1-31        [🔍] [≡] [⚙️] │
├────────┬──────────────────┬─────────────────────────────┤
│        │ Синодальный      │ Перевод Епифановича         │
│ БЫТИЕ  │                  │                             │
│        │ 1 В начале       │ 1 В начале сотворил Бог     │
│ Исход  │ сотворил Бог     │ небо и землю.               │
│        │ небо и землю.    │                             │
│ Левит  │                  │ 2 Земля же была безвидна    │
│        │ 2 Земля же была  │ и пуста, и тьма была над    │
│ Числа  │ безвидна и пуста │ бездною, и Дух Божий        │
│        │ и тьма была над  │ носился над водою.          │
│ Второз │ бездною, и Дух   │                             │
│        │ Божий носился    │ 3 И сказал Бог: да будет    │
│        │ над водою.       │ свет. И стал свет.          │
├────────┴──────────────────┴─────────────────────────────┤
│ < Назад │ Страница 1 из 50 │ Вперед >                  │
└─────────────────────────────────────────────────────────┘
```

### Mobile Layout (小于 768px):
```
┌─────────────────────────────────┐
│ [☰] Бытие 1:1     [🔍] [⚙️] │
├─────────────────────────────────┤
│                                 │
│  1 В начале сотворил Бог       │
│  небо и землю.                 │
│                                 │
│  2 Земля же была безвидна     │
│  и пуста, и тьма была над     │
│  бездною, и Дух Божий         │
│  носился над водою.           │
│                                 │
│  3 И сказал Бог: да будет    │
│  свет. И стал свет.           │
│                                 │
├─────────────────────────────────┤
│ < Назад │ 1/50 │ Вперед >     │
└─────────────────────────────────┘
```

## Component List

### Core Components:
1. **Sidebar** — collapsible navigation panel with books list
2. **BookList** — hierarchical list: Testament → Category → Book
3. **ChapterGrid** — grid of chapters for selected book
4. **ReadingView** — main text display area
5. **VerseNumber** — superscript verse numbers
6. **ParallelView** — side-by-side translation comparison
7. **TranslationSelector** — dropdown to choose translation(s)
8. **SearchPanel** — full-text search with results
9. **BookmarkPanel** — saved places with notes
10. **SettingsModal** — app preferences

### UI Components:
11. **TopBar** — navigation header with location and actions
12. **BottomBar** — page navigation controls
13. **Button** — Primary, Secondary, Ghost variants
14. **Dropdown** — for translation and book selection
15. **Modal** — for settings and confirmations
16. **Toast** — for notifications (bookmark saved, etc.)
17. **TextField** — for search input and notes
18. **Icon** — Lucide icon set

## Key Interactions

1. **Book Selection:** Click book in sidebar → show chapters → click chapter → load text
2. **Verse Navigation:** Click verse number → highlight, show context menu (bookmark, note, copy)
3. **Parallel Mode:** Click parallel button → select translations → split view
4. **Search:** Ctrl+F or search icon → open panel → type query → show results with context
5. **Bookmark:** Click bookmark icon → save current location → add optional note
6. **Theme Toggle:** Settings → switch between light/dark/system theme
7. **Font Size:** Settings or Ctrl+scroll → adjust text size with live preview

## State Management

- **CurrentBook:** Book ID
- **CurrentChapter:** Chapter number
- **CurrentVerse:** Verse number (for highlighting)
- **SelectedTranslations:** List of translation IDs
- **Bookmarks:** List of {bookId, chapter, verse, note, timestamp}
- **SearchQuery:** Current search string
- **SearchResults:** List of matches
- **Theme:** light | dark | system
- **FontSize:** Number (14-24 range)
- **SidebarOpen:** Boolean