// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class RepublicaDominicanaCedulaDeIdentidadYElectoralReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "001-1391820-5";
        if (RepublicaDominicanaCedulaDeIdentidadYElectoral.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(RepublicaDominicanaCedulaDeIdentidadYElectoral.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(RepublicaDominicanaCedulaDeIdentidadYElectoralError error) => error switch
        {
                RepublicaDominicanaCedulaDeIdentidadYElectoralError.Characters => "This number contains characters that are not allowed.",
                RepublicaDominicanaCedulaDeIdentidadYElectoralError.Length => "This number has the wrong number of characters.",
                RepublicaDominicanaCedulaDeIdentidadYElectoralError.Checksum => "This number looks mistyped: its check digit does not match.",
                RepublicaDominicanaCedulaDeIdentidadYElectoralError.Date => "The date of birth in this number is not a real date.",
                RepublicaDominicanaCedulaDeIdentidadYElectoralError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = RepublicaDominicanaCedulaDeIdentidadYElectoral.Validate("\u00a701-1391820-5");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(RepublicaDominicanaCedulaDeIdentidadYElectoral id) => $"stored {id.Value.Length} characters";

        var id = RepublicaDominicanaCedulaDeIdentidadYElectoral.Parse("001-1391820-5");
        Assert.Equal("00113918205", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("00113918205", RepublicaDominicanaCedulaDeIdentidadYElectoral.Compact("001-1391820-5"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["001-1391820-5", "\u00a701-1391820-5", ""];
        var accepted = inputs.Where(RepublicaDominicanaCedulaDeIdentidadYElectoral.IsValid).ToArray();
        Assert.Equal(new[] { "001-1391820-5" }, accepted);

        var problems = inputs.Select(RepublicaDominicanaCedulaDeIdentidadYElectoral.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<RepublicaDominicanaCedulaDeIdentidadYElectoralException>(() => RepublicaDominicanaCedulaDeIdentidadYElectoral.Parse("\u00a701-1391820-5"));
        Assert.Equal(RepublicaDominicanaCedulaDeIdentidadYElectoralError.Characters, thrown.Error);
        Assert.False(RepublicaDominicanaCedulaDeIdentidadYElectoral.TryParse("\u00a701-1391820-5", out _));
    }
}
