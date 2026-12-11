using SpotBoost.Core.Models;

namespace SpotBoost.Core.Abstractions;

public interface IAudioApplicationProcessDetector
{
    Task<IReadOnlyList<DetectedAudioApplicationProcess>> DetectAsync(
        IReadOnlyCollection<AudioApplicationKind> applicationKinds,
        IReadOnlyCollection<string> customProcessNames,
        CancellationToken cancellationToken = default);
}
