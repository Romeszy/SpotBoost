using SpotBoost.Contracts.Updates;

namespace SpotBoost.Core.Abstractions;

public interface IUpdateService
{
    Task<UpdateContract?> CheckAsync(CancellationToken cancellationToken = default);
}
