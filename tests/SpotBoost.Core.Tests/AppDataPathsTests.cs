using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Logging.Abstractions;
using SpotBoost.Infrastructure.Diagnostics;
using SpotBoost.Infrastructure.Logging;
using SpotBoost.Infrastructure.Persistence;
using SpotBoost.Infrastructure.Storage;

namespace SpotBoost.Core.Tests;

public sealed class AppDataPathsTests : IDisposable
{
    private readonly string temporaryDirectory = Path.Combine(
        Path.GetTempPath(),
        "SpotBoost.Tests",
        Guid.NewGuid().ToString("N"));

    [Fact]
    public void Resolve_WithPortableMarker_UsesDataDirectoryForSettingsAndLogs()
    {
        string applicationDirectory = Path.Combine(
            temporaryDirectory,
            "portable-app");
        string fakeLocalAppData = Path.Combine(
            temporaryDirectory,
            "unused-local-app-data");
        Directory.CreateDirectory(applicationDirectory);
        File.WriteAllText(
            Path.Combine(applicationDirectory, "portable.mode"),
            string.Empty);

        AppDataPaths paths = AppDataPaths.Resolve(
            applicationDirectory,
            fakeLocalAppData);

        string expectedRoot = Path.Combine(applicationDirectory, "Data");
        Assert.Equal(Path.GetFullPath(expectedRoot), paths.RootDirectory);
        Assert.Equal(
            Path.Combine(expectedRoot, "settings.json"),
            paths.SettingsFilePath);
        Assert.Equal(Path.Combine(expectedRoot, "logs"), paths.LogDirectory);

        var settingsService = new JsonSettingsService(
            NullLogger<JsonSettingsService>.Instance,
            new InMemoryErrorSink(),
            paths);
        Assert.Equal(paths.SettingsFilePath, settingsService.SettingsFilePath);

        using (var loggerProvider = new AsyncFileLoggerProvider(paths))
        {
            loggerProvider.CreateLogger("PortableMode").LogInformation(
                "Portable logging test.");
        }

        Assert.True(File.Exists(Path.Combine(
            paths.LogDirectory,
            "spotboost.log")));
        Assert.False(Directory.Exists(fakeLocalAppData));
    }

    [Fact]
    public void Resolve_WithoutPortableMarker_UsesSuppliedLocalAppDataRoot()
    {
        string applicationDirectory = Path.Combine(
            temporaryDirectory,
            "installed-app");
        string fakeLocalAppData = Path.Combine(
            temporaryDirectory,
            "fake-local-app-data");
        Directory.CreateDirectory(applicationDirectory);

        AppDataPaths paths = AppDataPaths.Resolve(
            applicationDirectory,
            fakeLocalAppData);

        string expectedRoot = Path.Combine(
            fakeLocalAppData,
            "SpotBoost");
        Assert.Equal(Path.GetFullPath(expectedRoot), paths.RootDirectory);
        Assert.Equal(
            Path.Combine(expectedRoot, "settings.json"),
            paths.SettingsFilePath);
        Assert.Equal(Path.Combine(expectedRoot, "logs"), paths.LogDirectory);

        var settingsService = new JsonSettingsService(
            NullLogger<JsonSettingsService>.Instance,
            new InMemoryErrorSink(),
            paths);
        Assert.Equal(paths.SettingsFilePath, settingsService.SettingsFilePath);

        using (var loggerProvider = new AsyncFileLoggerProvider(paths))
        {
            loggerProvider.CreateLogger("InstalledMode").LogInformation(
                "Installed logging test.");
        }

        Assert.True(File.Exists(Path.Combine(
            paths.LogDirectory,
            "spotboost.log")));
        Assert.False(Directory.Exists(Path.Combine(
            applicationDirectory,
            "Data")));
    }

    [Fact]
    public void Resolve_MigratesLegacySettingsOnceAndPreservesCurrentSettings()
    {
        string legacy = Directory.CreateDirectory(Path.Combine(temporaryDirectory, "SpotifyBooster")).FullName;
        string original = Path.Combine(legacy, "settings.json");
        File.WriteAllText(original, "legacy settings");
        AppDataPaths paths = AppDataPaths.Resolve(temporaryDirectory, temporaryDirectory);
        Assert.Equal("legacy settings", File.ReadAllText(paths.SettingsFilePath));
        Assert.False(File.Exists(original));

        File.WriteAllText(original, "older settings");
        AppDataPaths.Resolve(temporaryDirectory, temporaryDirectory);
        Assert.Equal("legacy settings", File.ReadAllText(paths.SettingsFilePath));
    }

    public void Dispose()
    {
        if (Directory.Exists(temporaryDirectory))
        {
            Directory.Delete(temporaryDirectory, recursive: true);
        }
    }
}
