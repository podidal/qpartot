# Parrot Voice Trainer - Mobile Application Design

## 1. Overview

### 1.1 Application Purpose
A Flutter-based Android mobile application designed to teach parrots phrase pronunciation through audio playback with customizable intervals and repetition modes. The app provides an interactive learning environment with a virtual parrot character that guides users through the training process.

### 1.2 Target Audience
- Parrot owners who want to teach their pets words and phrases
- Bird enthusiasts interested in animal training
- Pet trainers looking for structured training tools

### 1.3 Platform Strategy
- **Primary**: Android (Google Play Store)
- **Future**: iOS expansion capability
- **Architecture**: Cross-platform Flutter framework

### 1.4 Core Value Proposition
Transform parrot training from random repetition to structured, gamified learning with progress tracking, personalized training sessions, and scientific training methodologies.

## 2. Technology Stack & Dependencies

### 2.1 Framework & Architecture
```
Framework: Flutter (Dart)
State Management: BLoC/Riverpod pattern
Navigation: GoRouter
UI Components: Material Design 3.0
```

### 2.2 Core Dependencies
```
Audio Processing:
├── flutter_sound: Audio recording/playback
├── just_audio: Background audio management
└── audio_waveforms: Sound visualization

Authentication & Storage:
├── firebase_auth: Google authentication
├── cloud_firestore: Cloud database
├── firebase_storage: Audio file storage
└── hive: Local offline storage

UI & Animation:
├── flutter_animate: Advanced animations
├── rive: Character animations (parrot)
└── lottie: Micro-interactions

Device Integration:
├── permission_handler: Microphone access
├── flutter_local_notifications: Training reminders
└── shared_preferences: User settings
```

### 2.3 Architecture Pattern
```
Presentation Layer (UI)
    ↓
Business Logic Layer (BLoC)
    ↓
Repository Layer (Data Access)
    ↓
Data Sources (Local/Remote)
```

## 3. Component Architecture

### 3.1 Component Hierarchy

```mermaid
graph TD
    A[App Root] --> B[Authentication Shell]
    A --> C[Main App Shell]
    
    B --> D[Login Screen]
    B --> E[Guest Mode Setup]
    
    C --> F[Home Dashboard]
    C --> G[Recording Module]
    C --> H[Phrase Library]
    C --> I[Training Session]
    C --> J[Statistics Dashboard]
    C --> K[Settings Panel]
    
    F --> L[Parrot Character Widget]
    F --> M[Progress Cards]
    F --> N[Action Buttons]
    
    G --> O[Audio Recorder]
    G --> P[Waveform Visualizer]
    G --> Q[Save Dialog]
    
    H --> R[Phrase Card List]
    H --> S[Audio Player Widget]
    H --> T[Progress Indicators]
    
    I --> U[Playlist Manager]
    I --> V[Training Controls]
    I --> W[Session Statistics]
```

### 3.2 Core Component Definitions

#### 3.2.1 Parrot Character Widget
```dart
class ParrotCharacterWidget extends StatefulWidget {
  final ParrotState currentState;
  final Function(ParrotInteraction) onInteraction;
  
  // States: idle, listening, speaking, celebrating, sleeping
  // Animations: breathing, blinking, head movements, reactions
}
```

**Props/State Management:**
- `currentState`: Enum defining parrot's emotional/functional state
- `animation`: Rive animation controller for character movements
- `speechBubble`: Dynamic text display for parrot communication
- `interactionCallbacks`: Response to user taps and app events

**Lifecycle/Hooks:**
- `initState()`: Initialize Rive animation controller
- `didUpdateWidget()`: React to state changes with appropriate animations
- `dispose()`: Clean up animation resources

#### 3.2.2 Audio Recording Component
```dart
class AudioRecordingWidget extends StatefulWidget {
  final Function(AudioFile) onRecordingComplete;
  final RecordingConfig config;
  
  // Features: Press-and-hold recording, waveform visualization, 
  //          quality validation, automatic file processing
}
```

**Props/State Management:**
- `isRecording`: Boolean state for recording status
- `audioLevel`: Real-time audio input level for visualization
- `recordingDuration`: Timer for current recording length
- `recordedFile`: Temporary audio file reference

**Usage Example:**
```dart
AudioRecordingWidget(
  config: RecordingConfig(
    maxDuration: Duration(seconds: 30),
    minDuration: Duration(seconds: 1),
    audioFormat: AudioFormat.aac,
  ),
  onRecordingComplete: (audioFile) {
    // Process and save the recorded phrase
  },
)
```

#### 3.2.3 Phrase Card Component
```dart
class PhraseCardWidget extends StatelessWidget {
  final Phrase phrase;
  final bool isActive;
  final Function(String) onToggleActive;
  final Function(String) onDelete;
}
```

**Props/State Management:**
- `phrase`: Data model containing name, file path, progress, metadata
- `isActive`: Whether phrase is included in training sessions
- `playbackState`: Current audio playback status (stopped/playing/paused)
- `progressPercentage`: Learning progress (0-100%)

## 4. Routing & Navigation

### 4.1 Navigation Structure
```mermaid
graph LR
    A["/"] --> B[Authentication Guard]
    B --> C["/home"]
    B --> D["/guest-setup"]
    
    C --> E["/record"]
    C --> F["/library"]
    C --> G["/training"]
    C --> H["/statistics"]
    C --> I["/settings"]
    
    E --> J["/record/save"]
    F --> K["/library/phrase/:id"]
    G --> L["/training/session"]
```

### 4.2 Route Configuration
```dart
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AuthenticationShell(child: child),
      routes: [
        GoRoute(path: '/login', builder: (context, state) => LoginScreen()),
        GoRoute(path: '/guest', builder: (context, state) => GuestSetupScreen()),
      ],
    ),
    ShellRoute(
      builder: (context, state, child) => MainAppShell(child: child),
      routes: [
        GoRoute(path: '/home', builder: (context, state) => HomeScreen()),
        GoRoute(path: '/record', builder: (context, state) => RecordingScreen()),
        GoRoute(path: '/library', builder: (context, state) => LibraryScreen()),
        GoRoute(path: '/training', builder: (context, state) => TrainingScreen()),
        GoRoute(path: '/statistics', builder: (context, state) => StatsScreen()),
        GoRoute(path: '/settings', builder: (context, state) => SettingsScreen()),
      ],
    ),
  ],
);
```

## 5. Styling Strategy

### 5.1 Design System
```dart
class AppTheme {
  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF4A90E2),      // Primary blue
    secondary: Color(0xFF7ED321),    // Success green  
    error: Color(0xFFFF6B6B),       // Danger red
    warning: Color(0xFFF5A623),     // Warning orange
    surface: Color(0xFFF8F9FA),     // Background
    onSurface: Color(0xFF2C3E50),   // Text color
  );
  
  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
    headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
  );
}
```

### 5.2 Component Styling
```dart
class AppStyles {
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 16.0;
  static const double borderRadiusLarge = 20.0;
  
  static const EdgeInsets paddingSmall = EdgeInsets.all(8.0);
  static const EdgeInsets paddingMedium = EdgeInsets.all(16.0);
  static const EdgeInsets paddingLarge = EdgeInsets.all(24.0);
  
  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(0.1),
    blurRadius: 12.0,
    offset: Offset(0, 4),
  );
}
```

## 6. State Management Architecture

### 6.1 BLoC Pattern Implementation
```dart
// Authentication BLoC
class AuthenticationBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  
  AuthenticationBloc(this._authRepository) : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<GuestModeRequested>(_onGuestModeRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }
}

// Training Session BLoC  
class TrainingSessionBloc extends Bloc<TrainingEvent, TrainingState> {
  final AudioRepository _audioRepository;
  final ProgressRepository _progressRepository;
  
  TrainingSessionBloc(this._audioRepository, this._progressRepository) 
    : super(TrainingInitial()) {
    on<StartTraining>(_onStartTraining);
    on<PauseTraining>(_onPauseTraining);
    on<NextPhrase>(_onNextPhrase);
    on<UpdateProgress>(_onUpdateProgress);
  }
}

// Phrase Library BLoC
class PhraseLibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  final PhraseRepository _phraseRepository;
  
  PhraseLibraryBloc(this._phraseRepository) : super(LibraryInitial()) {
    on<LoadPhrases>(_onLoadPhrases);
    on<AddPhrase>(_onAddPhrase);
    on<DeletePhrase>(_onDeletePhrase);
    on<TogglePhraseActive>(_onTogglePhraseActive);
  }
}
```

### 6.2 State Models
```dart
// Training Session State
abstract class TrainingState {}

class TrainingInitial extends TrainingState {}

class TrainingInProgress extends TrainingState {
  final List<Phrase> playlist;
  final Phrase currentPhrase;
  final TrainingMode mode;
  final Duration sessionTime;
  final int repetitionCount;
  final int currentPhraseIndex;
  
  TrainingInProgress({
    required this.playlist,
    required this.currentPhrase,
    required this.mode,
    required this.sessionTime,
    required this.repetitionCount,
    required this.currentPhraseIndex,
  });
}

class TrainingPaused extends TrainingState {
  final TrainingInProgress previousState;
  TrainingPaused(this.previousState);
}

class TrainingCompleted extends TrainingState {
  final Duration totalTime;
  final int totalRepetitions;
  final Map<String, int> phraseProgress;
  
  TrainingCompleted({
    required this.totalTime,
    required this.totalRepetitions,
    required this.phraseProgress,
  });
}
```

## 7. API Integration Layer

### 7.1 Repository Pattern
```dart
abstract class PhraseRepository {
  Future<List<Phrase>> getAllPhrases();
  Future<void> addPhrase(Phrase phrase);
  Future<void> deletePhrase(String phraseId);
  Future<void> updatePhraseProgress(String phraseId, int progress);
  Stream<List<Phrase>> watchActivePhrases();
}

class PhraseRepositoryImpl implements PhraseRepository {
  final LocalDataSource _localDataSource;
  final RemoteDataSource _remoteDataSource;
  final ConnectivityService _connectivity;
  
  @override
  Future<List<Phrase>> getAllPhrases() async {
    if (await _connectivity.isConnected()) {
      // Sync with remote and return merged results
      final remotePhrases = await _remoteDataSource.getPhrases();
      final localPhrases = await _localDataSource.getPhrases();
      return _mergePhrases(localPhrases, remotePhrases);
    } else {
      // Return local data only
      return await _localDataSource.getPhrases();
    }
  }
}
```

### 7.2 Data Models
```dart
class Phrase {
  final String id;
  final String name;
  final String audioFilePath;
  final Duration duration;
  final int progressPercentage;
  final bool isActive;
  final DateTime createdAt;
  final DateTime lastPlayedAt;
  final PhraseType type; // user_recorded, standard
  
  Phrase({
    required this.id,
    required this.name,
    required this.audioFilePath,
    required this.duration,
    this.progressPercentage = 0,
    this.isActive = false,
    required this.createdAt,
    required this.lastPlayedAt,
    required this.type,
  });
  
  factory Phrase.fromJson(Map<String, dynamic> json) => Phrase(
    id: json['id'],
    name: json['name'],
    audioFilePath: json['audioFilePath'],
    duration: Duration(milliseconds: json['duration']),
    progressPercentage: json['progressPercentage'] ?? 0,
    isActive: json['isActive'] ?? false,
    createdAt: DateTime.parse(json['createdAt']),
    lastPlayedAt: DateTime.parse(json['lastPlayedAt']),
    type: PhraseType.values.byName(json['type']),
  );
}

class TrainingSession {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration totalDuration;
  final int totalRepetitions;
  final List<String> phrasesUsed;
  final TrainingMode mode;
  final Map<String, SessionPhraseStats> phraseStats;
  
  TrainingSession({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.totalDuration,
    required this.totalRepetitions,
    required this.phrasesUsed,
    required this.mode,
    required this.phraseStats,
  });
}
```

## 8. Core Features Architecture

### 8.1 Audio Recording System
```mermaid
graph LR
    A[Press Record Button] --> B[Request Permissions]
    B --> C[Initialize Audio Engine]
    C --> D[Start Recording]
    D --> E[Real-time Visualization]
    E --> F[Release Button]
    F --> G[Process Audio File]
    G --> H[Validate Quality]
    H --> I[Save Dialog]
    I --> J[Store in Database]
```

**Implementation Details:**
- **Audio Format**: AAC for optimal quality/size ratio
- **Validation**: Minimum 1 second, maximum 30 seconds
- **Quality Check**: Volume level validation, noise filtering
- **Storage**: Local file system with cloud sync capability

### 8.2 Training Session Engine
```mermaid
graph LR
    A[Load Active Phrases] --> B[Apply Training Mode]
    B --> C[Start Session Timer]
    C --> D[Play Current Phrase]
    D --> E[Wait Interval]
    E --> F[Select Next Phrase]
    F --> G[Update Statistics]
    G --> D
    
    D --> H[User Pauses]
    H --> I[Save State]
    I --> J[Resume Option]
    J --> D
```

**Training Modes:**
1. **Sequential**: Phrases play in order, loop back to first
2. **Random**: Intelligent randomization avoiding recent repeats  
3. **Single**: Focus on one phrase for intensive learning

**Background Playback:**
- Android MediaSession integration
- Lock screen controls
- Phone call interruption handling
- Battery optimization compatibility

### 8.3 Progress Tracking System
```dart
class ProgressTracker {
  static const int MASTERY_THRESHOLD = 100; // repetitions for mastery
  
  Future<void> updatePhraseProgress(String phraseId, PlaybackEvent event) async {
    final phrase = await _repository.getPhrase(phraseId);
    final newProgress = phrase.progressPercentage + 1;
    
    await _repository.updatePhraseProgress(phraseId, newProgress);
    
    if (newProgress >= MASTERY_THRESHOLD) {
      _achievementService.unlockAchievement('phrase_mastered');
      _notificationService.showMasteryNotification(phrase.name);
    }
  }
  
  Future<DailyStats> calculateDailyStats(DateTime date) async {
    final sessions = await _repository.getSessionsForDate(date);
    return DailyStats(
      totalTime: sessions.fold(Duration.zero, (total, session) => total + session.duration),
      totalRepetitions: sessions.fold(0, (total, session) => total + session.repetitions),
      activePhrases: sessions.expand((session) => session.phrasesUsed).toSet().length,
      averageSessionLength: _calculateAverage(sessions.map((s) => s.duration)),
    );
  }
}
```

## 9. UI Architecture & Navigation

### 9.1 Screen Flow Architecture
```mermaid
graph TD
    A[Splash Screen] --> B{First Launch?}
    B -->|Yes| C[Authentication Screen]
    B -->|No| D[Home Screen]
    
    C --> E[Google Login]
    C --> F[Guest Mode]
    E --> D
    F --> D
    
    D --> G[Record Phrase]
    D --> H[Phrase Library] 
    D --> I[Start Training]
    D --> J[View Statistics]
    D --> K[Settings]
    
    G --> L[Save Phrase Dialog]
    L --> H
    
    H --> M[Edit Phrase]
    H --> N[Delete Phrase]
    H --> O[Toggle Active]
    
    I --> P[Training Session]
    P --> Q[Session Complete]
    Q --> D
```

### 9.2 Animation System
```dart
class ParrotAnimations {
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);
  
  // Parrot character animations
  static Animation<double> createBreathingAnimation(AnimationController controller) {
    return Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeInOut)
    );
  }
  
  static Animation<double> createBlinkAnimation(AnimationController controller) {
    return TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 10),
    ]).animate(controller);
  }
  
  // UI element animations
  static Widget createStaggeredList(List<Widget> children) {
    return AnimateList(
      interval: Duration(milliseconds: 100),
      effects: [
        FadeEffect(duration: Duration(milliseconds: 300)),
        SlideEffect(begin: Offset(0, 0.2), duration: Duration(milliseconds: 300)),
      ],
      children: children,
    );
  }
}
```

## 10. Testing Strategy

### 10.1 Unit Testing Architecture
```dart
// BLoC Testing
group('TrainingSessionBloc', () {
  late TrainingSessionBloc bloc;
  late MockAudioRepository mockAudioRepository;
  late MockProgressRepository mockProgressRepository;
  
  setUp(() {
    mockAudioRepository = MockAudioRepository();
    mockProgressRepository = MockProgressRepository();
    bloc = TrainingSessionBloc(mockAudioRepository, mockProgressRepository);
  });
  
  test('should emit TrainingInProgress when StartTraining is added', () async {
    // Arrange
    final phrases = [mockPhrase1, mockPhrase2];
    when(() => mockAudioRepository.getActivePhrases()).thenAnswer((_) async => phrases);
    
    // Act
    bloc.add(StartTraining(mode: TrainingMode.sequential));
    
    // Assert
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<TrainingInProgress>().having((state) => state.playlist, 'playlist', phrases),
      ]),
    );
  });
});

// Widget Testing
group('PhraseCardWidget', () {
  testWidgets('should display phrase information correctly', (tester) async {
    // Arrange
    final phrase = Phrase(
      id: '1',
      name: 'Test Phrase',
      duration: Duration(seconds: 5),
      progressPercentage: 75,
      isActive: true,
    );
    
    // Act
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PhraseCardWidget(phrase: phrase),
      ),
    ));
    
    // Assert
    expect(find.text('Test Phrase'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });
});
```

### 10.2 Integration Testing
```dart
// Database Integration Tests
group('PhraseRepository Integration', () {
  late PhraseRepository repository;
  
  setUp(() async {
    await Hive.initFlutter();
    repository = PhraseRepositoryImpl();
  });
  
  test('should persist phrases across app restarts', () async {
    // Add phrase
    final phrase = Phrase(name: 'Test', audioFilePath: '/test.aac');
    await repository.addPhrase(phrase);
    
    // Simulate app restart
    await Hive.close();
    await Hive.initFlutter();
    repository = PhraseRepositoryImpl();
    
    // Verify persistence
    final phrases = await repository.getAllPhrases();
    expect(phrases.where((p) => p.name == 'Test'), hasLength(1));
  });
});

// Audio System Integration Tests
group('Audio Recording Integration', () {
  test('should record and playback audio successfully', () async {
    final recorder = AudioRecorder();
    final player = AudioPlayer();
    
    // Record audio
    await recorder.startRecording('/temp/test.aac');
    await Future.delayed(Duration(seconds: 2));
    await recorder.stopRecording();
    
    // Verify file exists and can be played
    final file = File('/temp/test.aac');
    expect(file.existsSync(), isTrue);
    
    await player.setFilePath('/temp/test.aac');
    expect(player.duration, greaterThan(Duration(seconds: 1)));
  });
});
```

### 10.3 Performance Testing
```dart
// Memory leak detection
group('Memory Management', () {
  test('should not leak audio resources', () async {
    final initialMemory = _getMemoryUsage();
    
    // Perform audio operations
    for (int i = 0; i < 100; i++) {
      final player = AudioPlayer();
      await player.setUrl('asset://test.mp3');
      await player.play();
      await player.dispose();
    }
    
    final finalMemory = _getMemoryUsage();
    expect(finalMemory - initialMemory, lessThan(50 * 1024 * 1024)); // Less than 50MB growth
  });
  
  test('should maintain 60fps during animations', () async {
    final frameMetrics = <FrameTiming>[];
    
    // Setup frame monitoring
    WidgetsBinding.instance.addTimingsCallback((timings) {
      frameMetrics.addAll(timings);
    });
    
    // Trigger complex animations
    await tester.pumpAndSettle(Duration(seconds: 2));
    
    // Verify performance
    final slowFrames = frameMetrics.where((frame) => 
      frame.totalSpan.inMilliseconds > 16.67 // >60fps
    );
    expect(slowFrames.length / frameMetrics.length, lessThan(0.1)); // <10% slow frames
  });
});
```