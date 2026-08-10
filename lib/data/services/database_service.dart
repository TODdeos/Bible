import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/bible_books.dart';
import '../../core/utils/reference_parser.dart';
import '../../core/utils/text_search.dart';
import '../models/book.dart';
import '../models/bookmark.dart';
import '../models/translation.dart';
import '../models/verse.dart';

class DatabaseService {
  static Database? _database;
  static bool _memoryReady = false;
  static const _dbName = 'bibble.db';
  static const _dbVersion = 8;
  static const _synodalAsset = 'assets/bible/synodal_rst.json';
  static const _rboAsset = 'assets/bible/rbo_modern.json';
  static const _kjvAsset = 'assets/bible/kjv.json';

  static final List<Map<String, dynamic>> _books = [];
  static final List<Map<String, dynamic>> _translations = [];
  static final List<Map<String, dynamic>> _verses = [];
  static final List<Map<String, dynamic>> _bookmarks = [];
  static final List<Map<String, dynamic>> _history = [];
  static int _bookmarkIdSeq = 1;
  static int _historyIdSeq = 1;

  /// Cached corpus for fuzzy / ranked search (web + desktop).
  static List<Map<String, dynamic>>? _searchCorpus;
  static VerseSearchIndex? _searchIndex;

  static Future<void> _ensureReady() async {
    if (kIsWeb) {
      if (!_memoryReady) {
        await _seedMemory();
        _memoryReady = true;
      }
      return;
    }
    await database;
  }

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final path = await getDatabasesPath();
    final dbPath = join(path, _dbName);
    return openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await _createSchema(db);
    await _insertSeedData(db);
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.update(
        'books',
        {'chapters_count': 150},
        where: 'id = ?',
        whereArgs: [19],
      );
      await db.execute(
          'CREATE UNIQUE INDEX IF NOT EXISTS idx_verses_unique ON verses (book_id, chapter, verse, translation_id)');
    }
    if (oldVersion < 4) {
      await _resetTranslationsAndVerses(db);
    }
    if (oldVersion < 5) {
      // Joel remapped to Synodal 3-chapter numbering; Daniel chapters_count → 14.
      await db.update(
        'books',
        {'chapters_count': 14},
        where: 'id = ?',
        whereArgs: [27],
      );
      await _resetTranslationsAndVerses(db);
    }
    if (oldVersion < 6) {
      // Numbers 12/13 and Joshua 5/6 remapped to Synodal verse numbering.
      await _resetTranslationsAndVerses(db);
    }
    if (oldVersion < 7) {
      // Psalms remapped to Synodal chapter/verse numbering; strip (N:M) prefixes.
      await _resetTranslationsAndVerses(db);
    }
    if (oldVersion < 8) {
      // Full Synodal chapter/verse remap across OT/NT boundary books.
      await _resetTranslationsAndVerses(db);
    }
  }

  static Future<void> _resetTranslationsAndVerses(Database db) async {
    await db.delete('verses');
    await db.delete('translations');
    for (final translation in _bundledTranslations()) {
      await db.insert('translations', translation);
    }
    await _insertBundledVerses(db);
    await db.delete(
      'reading_history',
      where: 'translation_id NOT IN (1, 2, 3)',
    );
  }

  static Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        abbreviate TEXT NOT NULL,
        chapters_count INTEGER NOT NULL,
        testament INTEGER NOT NULL,
        category INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE translations (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        abbreviate TEXT NOT NULL,
        language TEXT NOT NULL,
        description TEXT,
        is_default INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE verses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id INTEGER NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        text TEXT NOT NULL,
        translation_id INTEGER NOT NULL,
        FOREIGN KEY (book_id) REFERENCES books (id),
        FOREIGN KEY (translation_id) REFERENCES translations (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id INTEGER NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (book_id) REFERENCES books (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE reading_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id INTEGER NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        translation_id INTEGER NOT NULL,
        read_at TEXT NOT NULL,
        FOREIGN KEY (book_id) REFERENCES books (id),
        FOREIGN KEY (translation_id) REFERENCES translations (id)
      )
    ''');

    await db.execute(
        'CREATE INDEX idx_verses_book_chapter ON verses (book_id, chapter)');
    await db.execute(
        'CREATE INDEX idx_verses_translation ON verses (translation_id)');
    await db.execute(
        'CREATE UNIQUE INDEX idx_verses_unique ON verses (book_id, chapter, verse, translation_id)');
    await db.execute('CREATE INDEX idx_bookmarks_book ON bookmarks (book_id)');
    await db
        .execute('CREATE INDEX idx_history_read_at ON reading_history (read_at)');
  }

  static List<Map<String, dynamic>> _bundledTranslations() =>
      Translation.defaultTranslations.map((t) => t.toJson()).toList();

  static Future<List<Map<String, dynamic>>> _loadVerseAsset(String asset) async {
    final raw = await rootBundle.loadString(asset);
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList(growable: false);
  }

  static Future<void> _seedMemory() async {
    _translations
      ..clear()
      ..addAll(_bundledTranslations().map(Map<String, dynamic>.from));
    _books
      ..clear()
      ..addAll(BibleBooks.allBooks.map((e) => Map<String, dynamic>.from(e)));
    final synodal = await _loadVerseAsset(_synodalAsset);
    final rbo = await _loadVerseAsset(_rboAsset);
    final kjv = await _loadVerseAsset(_kjvAsset);
    _verses
      ..clear()
      ..addAll(synodal)
      ..addAll(rbo)
      ..addAll(kjv);
    _bookmarks.clear();
    _history.clear();
    _bookmarkIdSeq = 1;
    _historyIdSeq = 1;
    _searchCorpus = null;
    _searchIndex = null;
  }

  static Future<void> _insertSeedData(Database db) async {
    for (final translation in _bundledTranslations()) {
      await db.insert('translations', translation);
    }
    for (final bookData in BibleBooks.allBooks) {
      await db.insert('books', bookData);
    }
    await _insertBundledVerses(db);
  }

  static Future<void> _insertBundledVerses(Database db) async {
    await _insertVerseRows(db, await _loadVerseAsset(_synodalAsset));
    await _insertVerseRows(db, await _loadVerseAsset(_rboAsset));
    await _insertVerseRows(db, await _loadVerseAsset(_kjvAsset));
  }

  static Future<void> _insertVerseRows(
    Database db,
    List<Map<String, dynamic>> verses,
  ) async {
    const chunkSize = 500;
    for (var i = 0; i < verses.length; i += chunkSize) {
      final end =
          (i + chunkSize < verses.length) ? i + chunkSize : verses.length;
      final batch = db.batch();
      for (final verse in verses.sublist(i, end)) {
        batch.insert('verses', {
          'book_id': verse['book_id'],
          'chapter': verse['chapter'],
          'verse': verse['verse'],
          'text': verse['text'],
          'translation_id': verse['translation_id'],
        });
      }
      await batch.commit(noResult: true);
    }
  }

  Future<List<Book>> getBooks() async {
    await _ensureReady();
    if (kIsWeb) {
      return _books.map(Book.fromJson).toList();
    }
    final db = await database;
    final maps = await db.query('books');
    return maps.map(Book.fromJson).toList();
  }

  Future<Book?> getBookById(int id) async {
    await _ensureReady();
    if (kIsWeb) {
      final maps = _books.where((b) => b['id'] == id);
      if (maps.isEmpty) return null;
      return Book.fromJson(maps.first);
    }
    final db = await database;
    final maps = await db.query('books', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Book.fromJson(maps.first);
  }

  /// Actual chapter count for a book in a given translation (handles Joel/Daniel
  /// numbering differences between Synodal and Protestant texts).
  Future<int> getChaptersCount({
    required int bookId,
    required int translationId,
  }) async {
    await _ensureReady();
    if (kIsWeb) {
      var maxChapter = 0;
      for (final verse in _verses) {
        if (verse['book_id'] == bookId &&
            verse['translation_id'] == translationId) {
          final chapter = verse['chapter'] as int;
          if (chapter > maxChapter) maxChapter = chapter;
        }
      }
      return maxChapter > 0 ? maxChapter : BibleBooks.chaptersCount(bookId);
    }
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT MAX(chapter) AS max_chapter FROM verses '
      'WHERE book_id = ? AND translation_id = ?',
      [bookId, translationId],
    );
    final maxChapter = rows.first['max_chapter'] as int?;
    return maxChapter ?? BibleBooks.chaptersCount(bookId);
  }

  Future<List<Map<String, dynamic>>> getTranslations() async {
    await _ensureReady();
    if (kIsWeb) {
      return _translations.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    final db = await database;
    return db.query('translations');
  }

  Future<List<Verse>> getVerses({
    required int bookId,
    required int chapter,
    required int translationId,
  }) async {
    await _ensureReady();
    if (kIsWeb) {
      final maps = _verses
          .where((v) =>
              v['book_id'] == bookId &&
              v['chapter'] == chapter &&
              v['translation_id'] == translationId)
          .toList()
        ..sort((a, b) => (a['verse'] as int).compareTo(b['verse'] as int));
      return maps.map(Verse.fromJson).toList();
    }
    final db = await database;
    final maps = await db.query(
      'verses',
      where: 'book_id = ? AND chapter = ? AND translation_id = ?',
      whereArgs: [bookId, chapter, translationId],
      orderBy: 'verse ASC',
    );
    return maps.map(Verse.fromJson).toList();
  }

  Future<List<Verse>> getParallelVerses({
    required int bookId,
    required int chapter,
    required List<int> translationIds,
  }) async {
    await _ensureReady();
    if (kIsWeb) {
      final maps = _verses
          .where((v) =>
              v['book_id'] == bookId &&
              v['chapter'] == chapter &&
              translationIds.contains(v['translation_id']))
          .toList()
        ..sort((a, b) {
          final verseCmp = (a['verse'] as int).compareTo(b['verse'] as int);
          if (verseCmp != 0) return verseCmp;
          return (a['translation_id'] as int)
              .compareTo(b['translation_id'] as int);
        });
      return maps.map(Verse.fromJson).toList();
    }
    final db = await database;
    final placeholders = translationIds.map((_) => '?').join(',');
    final maps = await db.query(
      'verses',
      where:
          'book_id = ? AND chapter = ? AND translation_id IN ($placeholders)',
      whereArgs: [bookId, chapter, ...translationIds],
      orderBy: 'verse ASC, translation_id ASC',
    );
    return maps.map(Verse.fromJson).toList();
  }

  static Future<VerseSearchIndex> _ensureSearchIndex() async {
    if (_searchIndex != null) return _searchIndex!;
    final corpus = await _ensureSearchCorpus();
    // Build off the UI event turn so the first keystroke stays responsive.
    _searchIndex = await Future<VerseSearchIndex>(
      () => VerseSearchIndex.build(corpus),
    );
    return _searchIndex!;
  }

  static Future<List<Map<String, dynamic>>> _ensureSearchCorpus() async {
    if (_searchCorpus != null) return _searchCorpus!;
    if (kIsWeb) {
      _searchCorpus = List<Map<String, dynamic>>.unmodifiable(_verses);
      return _searchCorpus!;
    }
    final db = await database;
    final maps = await db.query('verses');
    _searchCorpus = List<Map<String, dynamic>>.unmodifiable(maps);
    return _searchCorpus!;
  }

  Future<List<Verse>> searchVerses({
    required String query,
    int? translationId,
    int limit = 50,
  }) async {
    await _ensureReady();
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final referenceHits = await _searchByReference(
      query: trimmed,
      translationId: translationId,
      limit: limit,
    );
    if (referenceHits != null) return referenceHits;

    final index = await _ensureSearchIndex();
    final hitIndices = TextSearch.search(
      index: index,
      query: trimmed,
      translationId: translationId,
      limit: limit,
    );

    return [
      for (final i in hitIndices) Verse.fromJson(index.docs[i].verse),
    ];
  }

  /// Returns verses for a scripture reference, or null if [query] is not one.
  Future<List<Verse>?> _searchByReference({
    required String query,
    int? translationId,
    int limit = 50,
  }) async {
    final parsed = ReferenceParser.parse(query);
    if (parsed == null) {
      // Clear “looks like ref but unknown book” → empty, not text search.
      if (ReferenceParser.looksLikeReference(query)) return const [];
      return null;
    }

    final tid = translationId ?? 1;
    final start = parsed.verse;
    final end = parsed.endVerse ?? parsed.verse;

    if (kIsWeb) {
      final matches = _verses.where((v) {
        return v['book_id'] == parsed.bookId &&
            v['chapter'] == parsed.chapter &&
            v['translation_id'] == tid &&
            (v['verse'] as int) >= start &&
            (v['verse'] as int) <= end;
      }).toList()
        ..sort((a, b) => (a['verse'] as int).compareTo(b['verse'] as int));
      return matches.take(limit).map(Verse.fromJson).toList(growable: false);
    }

    final db = await database;
    final maps = await db.query(
      'verses',
      where:
          'book_id = ? AND chapter = ? AND translation_id = ? AND verse >= ? AND verse <= ?',
      whereArgs: [parsed.bookId, parsed.chapter, tid, start, end],
      orderBy: 'verse ASC',
      limit: limit,
    );
    return maps.map(Verse.fromJson).toList(growable: false);
  }

  Future<int> insertBookmark(Bookmark bookmark) async {
    await _ensureReady();
    if (kIsWeb) {
      final id = _bookmarkIdSeq++;
      final row = {
        ...bookmark.toJson(),
        'id': id,
      };
      _bookmarks.add(row);
      return id;
    }
    final db = await database;
    return db.insert('bookmarks', bookmark.toJson());
  }

  Future<List<Bookmark>> getBookmarks() async {
    await _ensureReady();
    if (kIsWeb) {
      final maps = [..._bookmarks]
        ..sort((a, b) =>
            (b['created_at'] as String).compareTo(a['created_at'] as String));
      return maps.map(Bookmark.fromJson).toList();
    }
    final db = await database;
    final maps = await db.query('bookmarks', orderBy: 'created_at DESC');
    return maps.map(Bookmark.fromJson).toList();
  }

  Future<int> deleteBookmark(int id) async {
    await _ensureReady();
    if (kIsWeb) {
      final before = _bookmarks.length;
      _bookmarks.removeWhere((b) => b['id'] == id);
      return before - _bookmarks.length;
    }
    final db = await database;
    return db.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateBookmark(Bookmark bookmark) async {
    await _ensureReady();
    if (kIsWeb) {
      final index = _bookmarks.indexWhere((b) => b['id'] == bookmark.id);
      if (index < 0) return 0;
      _bookmarks[index] = bookmark.toJson();
      return 1;
    }
    final db = await database;
    return db.update(
      'bookmarks',
      bookmark.toJson(),
      where: 'id = ?',
      whereArgs: [bookmark.id],
    );
  }

  Future<void> addToHistory({
    required int bookId,
    required int chapter,
    required int verse,
    required int translationId,
  }) async {
    await _ensureReady();
    final row = {
      'book_id': bookId,
      'chapter': chapter,
      'verse': verse,
      'translation_id': translationId,
      'read_at': DateTime.now().toIso8601String(),
    };
    if (kIsWeb) {
      _history.insert(0, {'id': _historyIdSeq++, ...row});
      return;
    }
    final db = await database;
    await db.insert('reading_history', row);
  }

  Future<List<Map<String, dynamic>>> getReadingHistory(
      {int limit = 10}) async {
    await _ensureReady();
    if (kIsWeb) {
      return _history
          .take(limit)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    final db = await database;
    return db.query(
      'reading_history',
      orderBy: 'read_at DESC',
      limit: limit,
    );
  }
}
