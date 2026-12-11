using SpotBoost.Core.Models;

namespace SpotBoost.Core.Abstractions;

public interface ISpotifyProcessDetector
{
    Task<IReadOnlyList<SpotifyProcessInfo>> DetectAsync(CancellationToken cancellationToken = default);
}
