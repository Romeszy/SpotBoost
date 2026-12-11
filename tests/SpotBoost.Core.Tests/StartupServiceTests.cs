using SpotBoost.Infrastructure.Windows;

namespace SpotBoost.Core.Tests;

public sealed class StartupServiceTests
{
    [Fact]
    public void BuildStartupCommand_QuotesAbsolutePathAndAddsMinimizedSwitch()
    {
        string command = StartupService.BuildStartupCommand(
            @"C:\Users\Test User\SpotBoost\SpotBoost.App.exe");

        Assert.Equal(
            "\"C:\\Users\\Test User\\SpotBoost\\SpotBoost.App.exe\" --minimized",
            command);
    }

    [Theory]
    [InlineData("")]
    [InlineData("SpotBoost.App.exe")]
    [InlineData(@"C:\SpotBoost\SpotBoost.App.dll")]
    [InlineData("C:\\SpotBoost\\bad\"name.exe")]
    [InlineData("C:\\SpotBoost\\bad\rname.exe")]
    [InlineData("C:\\SpotBoost\\bad\nname.exe")]
    public void BuildStartupCommand_RejectsUnsafeOrUnsupportedPath(string path)
    {
        Assert.ThrowsAny<ArgumentException>(
            () => StartupService.BuildStartupCommand(path));
    }
}
