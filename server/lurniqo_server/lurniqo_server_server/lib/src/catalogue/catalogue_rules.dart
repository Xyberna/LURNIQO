import '../generated/protocol.dart';

/// Lifecycle values for a catalogue item.
///
/// Authoring and review transitions are enforced in [CatalogueService]; this
/// class is the single source of truth for the stored strings.
abstract final class CatalogueStatus {
  static const draft = 'draft';
  static const submitted = 'submitted';
  static const changesRequested = 'changes_requested';
  static const rejected = 'rejected';
  static const published = 'published';
  static const unpublished = 'unpublished';

  static const all = <String>[
    draft,
    submitted,
    changesRequested,
    rejected,
    published,
    unpublished,
  ];

  /// Statuses in which the owner may edit content.
  static const ownerEditable = <String>{
    draft,
    changesRequested,
    rejected,
  };

  static bool isOwnerEditable(String status) => ownerEditable.contains(status);
}

/// Versioned catalogue taxonomy and authoring validation.
///
/// The values live in source so a client cannot invent a board, class level or
/// resource type by writing an unknown string to the database. Normalised
/// taxonomy tables can be introduced later without changing these public
/// identifiers.
abstract final class CatalogueRules {
  static const boards = <String>['CBSE', 'ICSE', 'ISC'];

  static const qualifications = <String>[
    'primary',
    'middle',
    'secondary',
    'senior_secondary',
  ];

  static const classLevels = <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

  static const streams = <String>['Science', 'Commerce', 'Humanities'];

  static const subjects = <String>[
    'Mathematics',
    'Science',
    'Physics',
    'Chemistry',
    'Biology',
    'English',
    'Hindi',
    'Sanskrit',
    'Social Science',
    'History',
    'Geography',
    'Civics',
    'Economics',
    'Accountancy',
    'Business Studies',
    'Computer Science',
    'Political Science',
    'Sociology',
    'Psychology',
    'Environmental Studies',
  ];

  static const resourceTypes = <String>[
    'notes',
    'revision_notes',
    'summaries',
    'formula_sheets',
    'mind_maps',
    'practice_questions',
    'solved_questions',
    'question_banks',
    'previous_year_papers',
    'mock_tests',
    'answer_keys',
    'solutions',
    'flashcards',
    'guides',
    'collections',
  ];

  static const languages = <String>[
    'English',
    'Hindi',
    'Assamese',
    'Bengali',
    'Gujarati',
    'Kannada',
    'Malayalam',
    'Marathi',
    'Odia',
    'Punjabi',
    'Tamil',
    'Telugu',
    'Urdu',
  ];

  static const sortOptions = <String>[
    'recent',
    'title',
    'price_asc',
    'price_desc',
  ];

  static const defaultSort = 'recent';
  static const defaultLimit = 20;
  static const maxLimit = 50;
  static const supportedCurrency = 'INR';
  static const maxPricePaise = 100000000;

  static const _classLevelByQualification = <String, (int, int)>{
    'primary': (1, 5),
    'middle': (6, 8),
    'secondary': (9, 10),
    'senior_secondary': (11, 12),
  };

  /// Board and class-level compatibility. ICSE and ISC are distinct boards and
  /// are deliberately not interchangeable.
  static const _classLevelByBoard = <String, (int, int)>{
    'CBSE': (1, 12),
    'ICSE': (9, 10),
    'ISC': (11, 12),
  };

  static final _academicYearPattern = RegExp(r'^\d{4}(-\d{2})?$');

  static CatalogueTaxonomy taxonomy() {
    return CatalogueTaxonomy(
      boards: boards,
      qualifications: qualifications,
      classLevels: classLevels,
      streams: streams,
      subjects: subjects,
      resourceTypes: resourceTypes,
      languages: languages,
      statuses: CatalogueStatus.all,
      sortOptions: sortOptions,
    );
  }

  /// Validates and normalises untrusted client input.
  ///
  /// Throws a [CatalogueException] with a stable code and field name on the
  /// first invalid value. Ownership, status and version are never read from
  /// the input.
  static CatalogueItemInput normalize(CatalogueItemInput input) {
    final title = _requiredText(input.title, 'title', 3, 160);
    final summary = _requiredText(input.summary, 'summary', 10, 600);
    final description = _requiredText(
      input.description,
      'description',
      20,
      20000,
    );
    final board = _choice(input.board, boards, 'board');
    final qualification = _choice(
      input.qualification,
      qualifications,
      'qualification',
    );
    final classLevel = _classLevel(input.classLevel);
    final stream = _optionalText(input.stream, 'stream', 60);
    final subject = _choice(input.subject, subjects, 'subject');
    final academicYear = _optionalText(input.academicYear, 'academicYear', 20);
    final syllabusVersion = _optionalText(
      input.syllabusVersion,
      'syllabusVersion',
      80,
    );
    final chapter = _optionalText(input.chapter, 'chapter', 200);
    final topic = _optionalText(input.topic, 'topic', 200);
    final resourceType = _choice(
      input.resourceType,
      resourceTypes,
      'resourceType',
    );
    final language = _choice(input.language, languages, 'language');
    final currency = _currency(input.currency);

    _validateBoardAndClass(board, classLevel);
    _validateQualification(qualification, classLevel);
    _validateStream(stream, classLevel);

    if (academicYear != null && !_academicYearPattern.hasMatch(academicYear)) {
      _fail(
        'catalogue.invalid_field',
        'Use an academic year such as 2025-26.',
        'academicYear',
      );
    }

    if (input.pricePaise < 0 || input.pricePaise > maxPricePaise) {
      _fail(
        'catalogue.invalid_field',
        'The price must be between 0 and ₹10,00,000.',
        'pricePaise',
      );
    }

    return CatalogueItemInput(
      title: title,
      summary: summary,
      description: description,
      board: board,
      qualification: qualification,
      classLevel: classLevel,
      stream: stream,
      subject: subject,
      academicYear: academicYear,
      syllabusVersion: syllabusVersion,
      chapter: chapter,
      topic: topic,
      resourceType: resourceType,
      language: language,
      pricePaise: input.pricePaise,
      currency: currency,
    );
  }

  /// Normalises an optional public filter value against the taxonomy.
  ///
  /// Returns `null` for `null` or blank input. Unknown values return an empty
  /// result later rather than being silently ignored, so a typo cannot widen a
  /// query unexpectedly.
  static String? normalizeFilter(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static String? canonicalFilter(String? value, List<String> allowed) {
    final normalized = normalizeFilter(value);
    if (normalized == null) return null;
    for (final candidate in allowed) {
      if (candidate.toLowerCase() == normalized.toLowerCase()) {
        return candidate;
      }
    }
    return normalized;
  }

  static int normalizeLimit(int? value) {
    if (value == null) return defaultLimit;
    if (value < 1) return 1;
    if (value > maxLimit) return maxLimit;
    return value;
  }

  static int normalizeOffset(int? value) {
    if (value == null || value < 0) return 0;
    return value;
  }

  static String normalizeSort(String? value) {
    final normalized = normalizeFilter(value);
    if (normalized == null) return defaultSort;
    for (final candidate in sortOptions) {
      if (candidate == normalized) return candidate;
    }
    return defaultSort;
  }

  static String _requiredText(
    String value,
    String field,
    int min,
    int max,
  ) {
    final trimmed = value.trim();
    if (trimmed.length < min) {
      _fail(
        'catalogue.invalid_field',
        'This field must be at least $min characters.',
        field,
      );
    }
    if (trimmed.length > max) {
      _fail(
        'catalogue.invalid_field',
        'This field must be at most $max characters.',
        field,
      );
    }
    return trimmed;
  }

  static String? _optionalText(String? value, String field, int max) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (trimmed.length > max) {
      _fail(
        'catalogue.invalid_field',
        'This field must be at most $max characters.',
        field,
      );
    }
    return trimmed;
  }

  static String _choice(String value, List<String> allowed, String field) {
    final trimmed = value.trim();
    for (final candidate in allowed) {
      if (candidate.toLowerCase() == trimmed.toLowerCase()) {
        return candidate;
      }
    }
    _fail(
      'catalogue.invalid_field',
      'Choose one of: ${allowed.join(', ')}.',
      field,
    );
  }

  static String _currency(String value) {
    final trimmed = value.trim().toUpperCase();
    if (trimmed.isEmpty) {
      _fail('catalogue.invalid_field', 'A currency is required.', 'currency');
    }
    if (trimmed != supportedCurrency) {
      _fail(
        'catalogue.unsupported_currency',
        'Only $supportedCurrency is supported for now.',
        'currency',
      );
    }
    return trimmed;
  }

  static int _classLevel(int value) {
    if (!classLevels.contains(value)) {
      _fail(
        'catalogue.invalid_field',
        'Class level must be between 1 and 12.',
        'classLevel',
      );
    }
    return value;
  }

  static void _validateBoardAndClass(String board, int classLevel) {
    final range = _classLevelByBoard[board]!;
    if (classLevel < range.$1 || classLevel > range.$2) {
      _fail(
        'catalogue.incompatible_taxonomy',
        '$board does not offer class $classLevel. '
            'Allowed classes: ${range.$1}-${range.$2}.',
        'classLevel',
      );
    }
  }

  static void _validateQualification(String qualification, int classLevel) {
    final range = _classLevelByQualification[qualification]!;
    if (classLevel < range.$1 || classLevel > range.$2) {
      _fail(
        'catalogue.incompatible_taxonomy',
        '$qualification covers classes ${range.$1}-${range.$2}.',
        'qualification',
      );
    }
  }

  static void _validateStream(String? stream, int classLevel) {
    if (classLevel >= 11) {
      if (stream == null) {
        _fail(
          'catalogue.invalid_field',
          'A stream is required for classes 11 and 12.',
          'stream',
        );
      }
      _choice(stream, streams, 'stream');
      return;
    }
    if (stream != null) {
      _fail(
        'catalogue.invalid_field',
        'A stream only applies to classes 11 and 12.',
        'stream',
      );
    }
  }

  static Never _fail(String code, String message, String? field) {
    throw CatalogueException(code: code, message: message, field: field);
  }
}
