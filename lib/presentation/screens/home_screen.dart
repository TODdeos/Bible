import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/bible_books.dart';
import '../../core/utils/verse_selection.dart';
import '../providers/settings_provider.dart';
import '../providers/reading_provider.dart';
import '../widgets/sidebar/sidebar.dart';
import '../widgets/navigation/top_bar.dart';
import '../widgets/navigation/bottom_bar.dart';
import '../widgets/navigation/go_to_dialog.dart';
import '../widgets/reading/reading_view.dart';
import '../widgets/reading/parallel_view.dart';
import '../widgets/search/search_panel.dart';
import '../widgets/bookmarks/bookmark_panel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final FocusNode _shellFocus = FocusNode(debugLabel: 'home-shell');

  @override
  void dispose() {
    _shellFocus.dispose();
    super.dispose();
  }

  bool get _isTyping {
    final primary = FocusManager.instance.primaryFocus;
    if (primary?.context == null) return false;
    final ctx = primary!.context!;
    return ctx.widget is EditableText ||
        ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  void _ensureShellFocus() {
    if (_isTyping) return;
    if (!_shellFocus.hasFocus) {
      _shellFocus.requestFocus();
    }
  }

  void _toggleSearch() {
    final open = !ref.read(searchPanelProvider);
    ref.read(searchPanelProvider.notifier).state = open;
    if (open) {
      ref.read(bookmarksPanelProvider.notifier).state = false;
    } else {
      // Return keyboard focus to the shell after closing search.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _shellFocus.requestFocus();
      });
    }
  }

  Future<void> _copySelection() async {
    final chapter = ref.read(currentChapterProvider).valueOrNull;
    if (chapter == null || chapter.verses.isEmpty) return;

    final state = ref.read(readingStateProvider);
    final book = ref.read(currentBookProvider).valueOrNull;
    final selected = state.selectedVerses;
    final verses = chapter.verses
        .where((v) => selected.contains(v.verse))
        .map((v) => (number: v.verse, text: v.text))
        .toList();
    if (verses.isEmpty) return;

    final text = VerseSelection.formatCopyText(
      bookName: book?.name,
      chapter: state.currentChapter,
      verses: verses,
    );

    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          verses.length > 1
              ? 'Скопировано стихов: ${verses.length}'
              : 'Текст скопирован',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _moveVerse(int delta, {bool extend = false}) {
    if (_isTyping) return;
    final chapter = ref.read(currentChapterProvider).valueOrNull;
    if (chapter == null || chapter.verses.isEmpty) return;
    final notifier = ref.read(readingStateProvider.notifier);
    final maxVerse = chapter.verses.length;
    if (extend) {
      notifier.extendAdjacentVerseSelection(
        delta: delta,
        maxVerse: maxVerse,
      );
    } else {
      notifier.navigateAdjacentVerse(
        delta: delta,
        maxVerse: maxVerse,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSidebarOpen = ref.watch(sidebarProvider);
    final isSearchOpen = ref.watch(searchPanelProvider);
    final isBookmarksOpen = ref.watch(bookmarksPanelProvider);
    final readingState = ref.watch(readingStateProvider);
    final notifier = ref.read(readingStateProvider.notifier);
    // Keep chapter in the dependency graph so verse nav always sees fresh data.
    ref.watch(currentChapterProvider);
    final currentBook = ref.watch(currentBookProvider).valueOrNull;
    final maxChapter = currentBook?.chaptersCount ?? 1;
    final bookIdx = BibleBooks.indexOfBook(readingState.currentBookId);
    final canNavigateNext = readingState.currentChapter < maxChapter ||
        (bookIdx >= 0 && bookIdx < BibleBooks.allBooks.length - 1);

    // After async chapter load / go-to, reclaim shell focus if nothing editable
    // is focused (fixes ↑↓ dead until search steals/returns focus).
    ref.listen(currentChapterProvider, (prev, next) {
      next.whenData((_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _ensureShellFocus();
        });
      });
    });

    ref.listen(searchPanelProvider, (prev, next) {
      if (prev == true && next == false) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _shellFocus.requestFocus();
        });
      }
    });

    ref.listen(bookmarksPanelProvider, (prev, next) {
      if (prev == true && next == false) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _shellFocus.requestFocus();
        });
      }
    });

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyG, control: true): () {
          showGoToDialog(context, ref);
        },
        const SingleActivator(LogicalKeyboardKey.keyG, meta: true): () {
          showGoToDialog(context, ref);
        },
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _toggleSearch,
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true):
            _toggleSearch,
        const SingleActivator(LogicalKeyboardKey.keyC, control: true): () {
          if (_isTyping) return;
          _copySelection();
        },
        const SingleActivator(LogicalKeyboardKey.keyC, meta: true): () {
          if (_isTyping) return;
          _copySelection();
        },
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
          if (_isTyping) return;
          if (notifier.canNavigatePreviousChapter) {
            notifier.navigatePreviousChapter();
          }
        },
        const SingleActivator(LogicalKeyboardKey.arrowRight): () {
          if (_isTyping) return;
          if (canNavigateNext) {
            notifier.navigateNextChapter();
          }
        },
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _moveVerse(-1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _moveVerse(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp, shift: true): () =>
            _moveVerse(-1, extend: true),
        const SingleActivator(LogicalKeyboardKey.arrowDown, shift: true): () =>
            _moveVerse(1, extend: true),
      },
      child: Focus(
        focusNode: _shellFocus,
        autofocus: true,
        child: Scaffold(
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _ensureShellFocus,
            child: Row(
              children: [
                if (isSidebarOpen) const Sidebar(),
                Expanded(
                  child: Column(
                    children: [
                      const TopBar(),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: readingState.isParallelMode
                                  ? const ParallelView()
                                  : const ReadingView(),
                            ),
                            if (isSearchOpen) const SearchPanel(),
                            if (isBookmarksOpen) const BookmarkPanel(),
                          ],
                        ),
                      ),
                      const BottomBar(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
