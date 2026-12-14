import "dart:math";

import "package:al_quran_v3/src/features/audio/data/player/adaptive_audio_downloader.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("AdaptiveHostPolicy", () {
    test("uses higher concurrency for CDN hosts than rate-sensitive hosts", () {
      final quranCom = AdaptiveHostPolicy.forBaseUrl(
        "https://verses.quran.foundation/Alafasy/mp3",
      );
      final quranicAudio = AdaptiveHostPolicy.forBaseUrl(
        "https://mirrors.quranicaudio.com/everyayah/Husary_64kbps",
      );
      final everyAyah = AdaptiveHostPolicy.forBaseUrl(
        "https://everyayah.com/data/Abdul_Basit_Murattal_64kbps",
      );

      expect(quranCom.maxConcurrency, equals(5));
      expect(quranicAudio.maxConcurrency, equals(5));
      expect(everyAyah.maxConcurrency, equals(3));
      expect(
        everyAyah.baseInterval,
        greaterThan(quranCom.baseInterval),
      );
    });
  });

  group("AdaptiveAudioDownloader", () {
    test(
      "downloads items concurrently within maxConcurrency and reports monotonic progress",
      () async {
        DateTime fakeNow = DateTime(2026, 1, 1);
        final limiter = AdaptiveRateLimiter(
          policy: const AdaptiveHostPolicy(
            maxConcurrency: 3,
            baseInterval: Duration.zero,
            jitter: Duration.zero,
            maxInterval: Duration(milliseconds: 500),
          ),
          random: Random(0),
          now: () => fakeNow,
          sleep: (d) async {
            fakeNow = fakeNow.add(d);
          },
        );
        final downloader = AdaptiveAudioDownloader(limiter: limiter);

        int active = 0;
        int maxObserved = 0;
        final List<int> completedHistory = [];
        final List<double> progressHistory = [];

        final items = List.generate(9, (i) => i + 1);
        await downloader.downloadItems<int>(
          items: items,
          totalItems: items.length,
          isCancelled: () => false,
          onProgress: (completed, progress) {
            completedHistory.add(completed);
            progressHistory.add(progress);
          },
          downloadItem: (item, onItemProgress) async {
            active++;
            if (active > maxObserved) maxObserved = active;
            onItemProgress(50, 100);
            await Future<void>.delayed(Duration(milliseconds: (item % 3) * 5 + 5));
            onItemProgress(100, 100);
            active--;
          },
        );

        expect(maxObserved, greaterThan(1));
        expect(maxObserved, lessThanOrEqualTo(3));
        expect(completedHistory.last, equals(9));
        expect(progressHistory.last, closeTo(1.0, 0.0001));
        for (int i = 1; i < completedHistory.length; i++) {
          expect(completedHistory[i], greaterThanOrEqualTo(completedHistory[i - 1]));
        }
      },
    );

    test(
      "reduces concurrency, increases pacing, and retries cleanly on HTTP 429",
      () async {
        DateTime fakeNow = DateTime(2026, 1, 1);
        final limiter = AdaptiveRateLimiter(
          policy: const AdaptiveHostPolicy(
            maxConcurrency: 4,
            baseInterval: Duration(milliseconds: 50),
            jitter: Duration.zero,
            maxInterval: Duration(milliseconds: 1000),
          ),
          random: Random(0),
          now: () => fakeNow,
          sleep: (d) async {
            fakeNow = fakeNow.add(d);
          },
        );
        final downloader = AdaptiveAudioDownloader(
          limiter: limiter,
          maxAttempts: 4,
        );

        final attempts = <int, int>{};
        await downloader.downloadItems<int>(
          items: const [1, 2, 3, 4],
          totalItems: 4,
          isCancelled: () => false,
          onProgress: (_, _) {},
          downloadItem: (item, onItemProgress) async {
            final n = (attempts[item] ?? 0) + 1;
            attempts[item] = n;
            if (item == 1 && n == 1) {
              throw const RateLimitedAudioException(
                statusCode: 429,
                retryAfter: Duration(seconds: 3),
              );
            }
            onItemProgress(100, 100);
          },
        );

        expect(attempts[1], equals(2));
        expect(limiter.activeLimit, lessThan(4));
        expect(
          limiter.currentInterval.inMilliseconds,
          greaterThan(50),
        );
      },
    );

    test("stops immediately when cancelled", () async {
      DateTime fakeNow = DateTime(2026, 1, 1);
      final limiter = AdaptiveRateLimiter(
        policy: const AdaptiveHostPolicy(
          maxConcurrency: 3,
          baseInterval: Duration.zero,
          jitter: Duration.zero,
          maxInterval: Duration(milliseconds: 500),
        ),
        random: Random(0),
        now: () => fakeNow,
        sleep: (d) async {
          fakeNow = fakeNow.add(d);
        },
      );
      final downloader = AdaptiveAudioDownloader(limiter: limiter);

      bool cancelled = false;
      int started = 0;

      await expectLater(
        () => downloader.downloadItems<int>(
          items: List.generate(20, (i) => i + 1),
          totalItems: 20,
          isCancelled: () => cancelled,
          onProgress: (_, _) {},
          downloadItem: (item, _) async {
            started++;
            if (started >= 3) {
              cancelled = true;
            }
            await Future<void>.delayed(const Duration(milliseconds: 5));
          },
        ),
        throwsA(isA<DownloadCancelledAudioException>()),
      );
      expect(started, lessThan(20));
    });

    test("fails fast on NonRetryableAudioException without retrying", () async {
      DateTime fakeNow = DateTime(2026, 1, 1);
      final limiter = AdaptiveRateLimiter(
        policy: const AdaptiveHostPolicy(
          maxConcurrency: 2,
          baseInterval: Duration.zero,
          jitter: Duration.zero,
          maxInterval: Duration(milliseconds: 500),
        ),
        random: Random(0),
        now: () => fakeNow,
        sleep: (d) async {
          fakeNow = fakeNow.add(d);
        },
      );
      final downloader = AdaptiveAudioDownloader(
        limiter: limiter,
        maxAttempts: 4,
      );

      int calls = 0;
      await expectLater(
        () => downloader.downloadItems<int>(
          items: const [1],
          totalItems: 1,
          isCancelled: () => false,
          onProgress: (_, _) {},
          downloadItem: (_, _) async {
            calls++;
            throw NonRetryableAudioException(Exception("404 Not Found"));
          },
        ),
        throwsException,
      );
      expect(calls, equals(1));
    });

    test("parseRetryAfter parses integer seconds and clamps bounds", () {
      expect(
        AdaptiveAudioDownloader.parseRetryAfter("5"),
        equals(const Duration(seconds: 5)),
      );
      expect(
        AdaptiveAudioDownloader.parseRetryAfter("120"),
        equals(const Duration(seconds: 60)),
      );
      expect(AdaptiveAudioDownloader.parseRetryAfter("0"), isNull);
      expect(AdaptiveAudioDownloader.parseRetryAfter("invalid"), isNull);
      expect(AdaptiveAudioDownloader.parseRetryAfter(null), isNull);
    });
  });
}
