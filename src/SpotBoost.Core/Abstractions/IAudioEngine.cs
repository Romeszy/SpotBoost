using SpotBoost.Core.Configuration;
using SpotBoost.Core.Models;

namespace SpotBoost.Core.Abstractions;

public interface IAudioEngine : IAsyncDisposable
{
    event EventHandler<AudioEngineStatus>? StatusChanged;

    event EventHandler<AudioEngineMetrics>? MetricsUpdated;

    AudioEngineStatus Status { get; }

    Task StartAsync(
        AudioRoute route,
        AudioProcessingSettings settings,
        CancellationToken cancellationToken = default);

    Task StopAsync(CancellationToken cancellationToken = default);

    void UpdateProcessingSettings(AudioProcessingSettings settings);

    void PanicReset();
}
