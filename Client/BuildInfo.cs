namespace BlazorApp.Client;

/// <summary>Contents of /build-info.json, written by scripts/write-build-info.sh during the deploy workflow.</summary>
public sealed class BuildInfo
{
    public string? ShortCommit { get; set; }
    public string? CommitUrl { get; set; }
    public string? Description { get; set; }
    public string? CodeChangedPacific { get; set; }
    public string? DeployedPacific { get; set; }
    public bool Preview { get; set; }
    public int? PullRequestNumber { get; set; }
    public List<BuildInfoChange>? Recent { get; set; }
}

public sealed class BuildInfoChange
{
    public string? ShortCommit { get; set; }
    public string? CommitUrl { get; set; }
    public string? Description { get; set; }
    public string? ChangedPacific { get; set; }
}
