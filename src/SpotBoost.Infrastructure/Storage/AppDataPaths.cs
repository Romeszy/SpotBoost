namespace SpotBoost.Infrastructure.Storage;

public sealed class AppDataPaths
{
    private const string ApplicationDirectoryName = "SpotBoost";
    private const string PortableDataDirectoryName = "Data";
    private const string PortableMarkerFileName = "portable.mode";

    private AppDataPaths(string rootDirectory)
    {
        RootDirectory = Path.GetFullPath(rootDirectory);
        SettingsFilePath = Path.Combine(RootDirectory, "settings.json");
        LogDirectory = Path.Combine(RootDirectory, "logs");
    }

    public string RootDirectory { get; }

    public string SettingsFilePath { get; }

    public string LogDirectory { get; }

    public static AppDataPaths Resolve()
    {
        return Resolve(
            AppContext.BaseDirectory,
            Environment.GetFolderPath(
                Environment.SpecialFolder.LocalApplicationData));
    }

    public static AppDataPaths Resolve(
        string applicationBaseDirectory,
        string localApplicationDataDirectory)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(applicationBaseDirectory);
        ArgumentException.ThrowIfNullOrWhiteSpace(localApplicationDataDirectory);

        string baseDirectory = Path.GetFullPath(applicationBaseDirectory);
        if (File.Exists(Path.Combine(baseDirectory, PortableMarkerFileName)))
        {
            return new AppDataPaths(Path.Combine(baseDirectory, PortableDataDirectoryName));
        }

        string localRoot = Path.GetFullPath(localApplicationDataDirectory);
        string rootDirectory = Path.Combine(localRoot, ApplicationDirectoryName);
        string legacyDirectory = Path.Combine(localRoot, "SpotifyBooster");
        foreach (string fileName in new[] { "settings.json", "settings.schema1.backup.json", "settings.schema2.backup.json" })
        {
            string source = Path.Combine(legacyDirectory, fileName);
            string destination = Path.Combine(rootDirectory, fileName);
            if (File.Exists(source) && !File.Exists(destination))
            {
                Directory.CreateDirectory(rootDirectory);
                try
                {
                    File.Move(source, destination);
                }
                catch (IOException) when (File.Exists(destination))
                {
                    // Another instance completed the migration first.
                }
            }
        }

        return new AppDataPaths(rootDirectory);
    }
}
