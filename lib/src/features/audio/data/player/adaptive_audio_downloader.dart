import "dart:async";
import "dart:math";

class AdaptiveHostPolicy {
  final int maxConcurrency;
  final Duration baseInterval;
  final Duration jitter;
  final Duration maxInterval;

  const AdaptiveHostPolicy({
    required this.maxConcurrency,
    required this.baseInterval,
    required this.jitter,
    required this.maxInterval,
  });

  static const Set<String> _fastCdnHosts = {
    "verses.quran.foundation",
    "mirrors.quranicaudio.com",
    "cdn.islamic.network",
    "download.quranicaudio.com",
  };

  factory AdaptiveHostPolicy.forBaseUrl(String baseUrl) {
    final host = Uri.tryParse(baseUrl)?.host.toLowerCase() ?? "";
    if (_fastCdnHosts.contains(host) || host.endsWith(".r2.dev")) {
      return const AdaptiveHostPolicy(
        maxConcurrency: 5,
        baseInterval: Duration(milliseconds: 25),
        jitter: Duration(milliseconds: 25),
        maxInterval: Duration(milliseconds: 1000),
      );
    }
    return const AdaptiveHostPolicy(
      maxConcurrency: 3,
      baseInterval: Duration(milliseconds: 150),
      jitter: Duration(milliseconds: 75),
      maxInterval: Duration(milliseconds: 2000),
    );
  }
}

class DownloadCancelledAudioException implements Exception {
  const DownloadCancelledAudioException();
}

class RateLimitedAudioException implements Exception {
  final int? statusCode;
  final Duration? retryAfter;

  const RateLimitedAudioException({this.statusCode, this.retryAfter});

  @override
  String toString() =>
      "RateLimitedAudioException(statusCode: $statusCode, retryAfter: $retryAfter)";
}

class NonRetryableAudioException implements Exception {
  final Object cause;

  const NonRetryableAudioException(this.cause);

  @override
  String toString() => "NonRetryableAudioException($cause)";
}

typedef SleepFn = Future<void> Function(Duration duration);
typedef NowFn = DateTime Function();

class AdaptiveRateLimiter {
  final AdaptiveHostPolicy policy;
  final Random _random;
  final NowFn _now;
  final SleepFn _sleep;

  int _activeLimit;
  int _activeSlots = 0;
  Duration _currentInterval;
  DateTime _nextAllowedAt;
  DateTime _blockedUntil;
  int _rateLimitStreak = 0;
  int _consecutiveSuccesses = 0;
  final List<Completer<void>> _waiters = [];

  AdaptiveRateLimiter({
    required this.policy,
    Random? random,
    NowFn? now,
    SleepFn? sleep,
  }) : _random = random ?? Random(),
       _now = now ?? DateTime.now,
       _sleep = sleep ?? Future<void>.delayed,
       _activeLimit = policy.maxConcurrency,
       _currentInterval = policy.baseInterval,
       _nextAllowedAt = DateTime.fromMillisecondsSinceEpoch(0),
       _blockedUntil = DateTime.fromMillisecondsSinceEpoch(0);

  int get activeLimit => _activeLimit;
  Duration get currentInterval => _currentInterval;
  int get rateLimitStreak => _rateLimitStreak;

  void _wakeWaiters() {
    if (_waiters.isEmpty) return;
    final pending = List<Completer<void>>.from(_waiters);
    _waiters.clear();
    for (final waiter in pending) {
      if (!waiter.isCompleted) {
        waiter.complete();
      }
    }
  }

  Future<void> acquireSlot({required bool Function() isCancelled}) async {
    while (_activeSlots >= _activeLimit) {
      if (isCancelled()) throw const DownloadCancelledAudioException();
      final completer = Completer<void>();
      _waiters.add(completer);
      final timer = Timer(const Duration(milliseconds: 100), () {
        if (!completer.isCompleted) {
          completer.complete();
        }
      });
      await completer.future;
      timer.cancel();
      _waiters.remove(completer);
    }
    if (isCancelled()) throw const DownloadCancelledAudioException();

    final now = _now();
    DateTime targetStart = now;
    if (_nextAllowedAt.isAfter(targetStart)) {
      targetStart = _nextAllowedAt;
    }
    if (_blockedUntil.isAfter(targetStart)) {
      targetStart = _blockedUntil;
    }

    final jitterMs = policy.jitter.inMilliseconds > 0
        ? _random.nextInt(policy.jitter.inMilliseconds + 1)
        : 0;
    _nextAllowedAt = targetStart
        .add(_currentInterval)
        .add(Duration(milliseconds: jitterMs));
    _activeSlots++;

    final waitDuration = targetStart.difference(now);
    if (waitDuration > Duration.zero) {
      try {
        await sleepCancelAware(waitDuration, isCancelled: isCancelled);
      } catch (_) {
        releaseSlot();
        rethrow;
      }
    }
  }

  void releaseSlot() {
    if (_activeSlots > 0) {
      _activeSlots--;
    }
    _wakeWaiters();
  }

  Duration onRateLimited({Duration? retryAfter}) {
    _rateLimitStreak++;
    _activeLimit = max(1, _activeLimit ~/ 2);
    final doubledMs = max(_currentInterval.inMilliseconds * 2, 350);
    _currentInterval = Duration(
      milliseconds: min(policy.maxInterval.inMilliseconds, doubledMs),
    );

    final expSeconds = min(30, 2 * (1 << min(_rateLimitStreak - 1, 4)));
    final expMs = expSeconds * 1000;
    int backoffMs;
    if (retryAfter != null && retryAfter > Duration.zero) {
      backoffMs = max(retryAfter.inMilliseconds, expMs).clamp(1500, 60000);
    } else {
      backoffMs = expMs + _random.nextInt(500);
    }

    final candidateBlock = _now().add(Duration(milliseconds: backoffMs));
    if (candidateBlock.isAfter(_blockedUntil)) {
      _blockedUntil = candidateBlock;
    }
    if (_blockedUntil.isAfter(_nextAllowedAt)) {
      _nextAllowedAt = _blockedUntil;
    }
    _consecutiveSuccesses = 0;
    _wakeWaiters();
    return Duration(milliseconds: backoffMs);
  }

  void onSuccess() {
    _rateLimitStreak = 0;
    _consecutiveSuccesses++;
    if (_consecutiveSuccesses >= 20) {
      _consecutiveSuccesses = 0;
      final reducedMs = (_currentInterval.inMilliseconds * 3) ~/ 4;
      _currentInterval = Duration(
        milliseconds: max(policy.baseInterval.inMilliseconds, reducedMs),
      );
      if (_currentInterval <= policy.baseInterval &&
          _activeLimit < policy.maxConcurrency) {
        _activeLimit++;
        _wakeWaiters();
      }
    }
  }

  Future<void> sleepCancelAware(
    Duration duration, {
    required bool Function() isCancelled,
  }) async {
    if (duration <= Duration.zero) return;
    final end = _now().add(duration);
    while (true) {
      if (isCancelled()) throw const DownloadCancelledAudioException();
      final remaining = end.difference(_now());
      if (remaining <= Duration.zero) return;
      final slice = remaining > const Duration(milliseconds: 100)
          ? const Duration(milliseconds: 100)
          : remaining;
      await _sleep(slice);
    }
  }
}

class AdaptiveAudioDownloader {
  final AdaptiveRateLimiter limiter;
  final int maxAttempts;
  final Duration transientRetryBase;

  AdaptiveAudioDownloader({
    required this.limiter,
    this.maxAttempts = 4,
    this.transientRetryBase = const Duration(milliseconds: 500),
  });

  static Duration? parseRetryAfter(String? rawHeader) {
    final trimmed = rawHeader?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final seconds = int.tryParse(trimmed);
    if (seconds == null || seconds <= 0) return null;
    return Duration(milliseconds: (seconds * 1000).clamp(1000, 60000));
  }

  Future<void> downloadItems<T>({
    required List<T> items,
    required int totalItems,
    int initialCompleted = 0,
    required Future<void> Function(
      T item,
      void Function(int received, int total) onItemProgress,
    )
    downloadItem,
    required void Function(int completedItems, double overallProgress)
    onProgress,
    required bool Function() isCancelled,
  }) async {
    if (items.isEmpty) {
      final frac = totalItems > 0
          ? (initialCompleted / totalItems).clamp(0.0, 1.0)
          : 1.0;
      onProgress(initialCompleted, frac);
      return;
    }

    int nextIndex = 0;
    int completedCount = initialCompleted;
    final Map<int, double> inFlightFractions = {};
    Object? firstError;
    StackTrace? firstStackTrace;

    void emitProgress() {
      if (firstError != null || isCancelled()) return;
      final inFlightSum = inFlightFractions.values.fold<double>(
        0.0,
        (a, b) => a + b,
      );
      final frac = totalItems > 0
          ? ((completedCount + inFlightSum) / totalItems).clamp(0.0, 1.0)
          : 1.0;
      onProgress(completedCount.clamp(0, totalItems), frac);
    }

    emitProgress();

    final workerCount = min(limiter.policy.maxConcurrency, items.length);

    bool shouldStop() => isCancelled() || firstError != null;

    Future<void> runWorker() async {
      while (!shouldStop()) {
        if (nextIndex >= items.length) break;
        final idx = nextIndex++;
        final item = items[idx];

        try {
          await _downloadSingleWithRetry(
            item: item,
            downloadItem: (it, onItemProg) => downloadItem(it, (rec, tot) {
              if (tot > 0) {
                inFlightFractions[idx] = (rec / tot).clamp(0.0, 1.0);
                emitProgress();
              }
              onItemProg(rec, tot);
            }),
            isCancelled: shouldStop,
          );
          inFlightFractions.remove(idx);
          completedCount++;
          emitProgress();
        } on DownloadCancelledAudioException {
          inFlightFractions.remove(idx);
          return;
        } catch (e, st) {
          inFlightFractions.remove(idx);
          if (firstError == null) {
            firstError = e;
            firstStackTrace = st;
            limiter._wakeWaiters();
          }
          return;
        }
      }
    }

    await Future.wait(List.generate(workerCount, (_) => runWorker()));

    if (isCancelled()) {
      throw const DownloadCancelledAudioException();
    }
    if (firstError != null) {
      Error.throwWithStackTrace(firstError!, firstStackTrace!);
    }
  }

  Future<void> _downloadSingleWithRetry<T>({
    required T item,
    required Future<void> Function(
      T item,
      void Function(int received, int total) onItemProgress,
    )
    downloadItem,
    required bool Function() isCancelled,
  }) async {
    Object? lastError;
    StackTrace? lastStackTrace;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      if (isCancelled()) {
        throw const DownloadCancelledAudioException();
      }
      await limiter.acquireSlot(isCancelled: isCancelled);
      try {
        await downloadItem(item, (_, _) {});
        limiter.onSuccess();
        return;
      } on DownloadCancelledAudioException {
        rethrow;
      } on RateLimitedAudioException catch (e, st) {
        lastError = e;
        lastStackTrace = st;
        limiter.onRateLimited(retryAfter: e.retryAfter);
      } on NonRetryableAudioException catch (e) {
        Error.throwWithStackTrace(e.cause, StackTrace.current);
      } catch (e, st) {
        lastError = e;
        lastStackTrace = st;
        if (attempt < maxAttempts) {
          await limiter.sleepCancelAware(
            transientRetryBase * attempt,
            isCancelled: isCancelled,
          );
        }
      } finally {
        limiter.releaseSlot();
      }
    }

    if (lastError != null && lastStackTrace != null) {
      Error.throwWithStackTrace(lastError, lastStackTrace);
    }
    throw Exception("Download failed after $maxAttempts attempts");
  }
}
