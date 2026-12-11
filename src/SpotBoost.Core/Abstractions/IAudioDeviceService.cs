using SpotBoost.Core.Models;

namespace SpotBoost.Core.Abstractions;

public interface IAudioDeviceService
{
    string? LastEnumerationError { get; }

    void ClearEnumerationError();

    IReadOnlyList<AudioDeviceInfo> GetCaptureDevices();

    IReadOnlyList<AudioDeviceInfo> GetRenderDevices();

    IReadOnlyList<AudioDeviceInfo> GetCaptureDeviceInventory();

    IReadOnlyList<AudioDeviceInfo> GetRenderDeviceInventory();
}
