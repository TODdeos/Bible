import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/bible_books.dart';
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
  bool get _isTyping {
    final primary = FocusManager.instance.primaryFocus;
    if (primary?.context == null) return false;
    final ctx = primary!.context!;
    return ctx.widget is EditableText ||
        ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  void _toggleSearch() {
    final open = !ref.read(searchPanelProvider);
    ref.read(searchPanelProvider.notifier).state = open;
    if (open) {
      ref.read(bookmarksPanelProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSidebarOpen = ref.watch(sidebarProvider);
    final isSearchOpen = ref.watch(searchPanelProvider);
    final isBookmarksOpen = ref.watch(bookmarksPanelProvider);
    final readingState = ref.watch(readingStateProvider);
    final notifier = ref.read(readingStateProvider.notifier);
    final currentBook = ref.watch(currentBookProvider).valueOrNull;
    final maxChapter = currentBook?.chaptersCount ?? 1;
    final bookIdx = BibleBooks.indexOfBook(readingState.currentBookId);
    final canNavigateNext = readingState.currentChapter < maxChapter ||
        (bookIdx >= 0 && bookIdx < BibleBooks.allBooks.length - 1);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyG, control: true): () {
          showGoToDialog(context, ref);
        },
        const SingleActivator(LogicalKeyboardKey.keyG, meta: true): () {
          showGoToDialog(context, ref);
        },
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): _toggleSearch,
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): _toggleSearch,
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
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Row(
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
    );
  }
}
