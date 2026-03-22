# Crypto Plan

## Mission

This workspace is becoming a crypto analysis assistant first.

The immediate goal is to help analyze markets, test ideas, simulate strategies, and generate reports safely inside the workspace.

The long-term goal is to support a real-time trading system only after the analysis and simulation stack is mature, validated, and explicitly approved.

## Current operating mode

- Analysis only
- Simulation / paper trading allowed
- No live trading
- No exchange order execution
- No unattended capital deployment

## Development phases

### Phase 1: Analysis foundation
Build the research and analysis layer first.

Suggested components:
- market data ingestion
- normalized candle/trade storage
- indicator calculations
- signal evaluation
- market summaries
- watchlists and alerts

Outputs for this phase:
- structured analysis reports
- signal summaries
- strategy hypotheses
- replayable datasets for later simulation

### Phase 2: Simulation and backtesting
Once the analysis layer is stable, add testing systems.

Suggested components:
- historical backtesting
- paper portfolio simulation
- fee/slippage modeling
- strategy comparison tools
- risk-adjusted performance metrics
- scenario replay and post-trade analysis

Outputs for this phase:
- simulated trade logs
- performance reports
- drawdown/risk metrics
- strategy confidence assessments

### Phase 3: Controlled real-time simulation
Before any live trading, prove the system under real-time conditions without real execution.

Suggested components:
- live market feed handling
- signal generation on streaming data
- paper execution engine
- latency and failure monitoring
- operator dashboard
- audit logs for every decision

Outputs for this phase:
- real-time paper trade decisions
- system health reports
- discrepancy checks between expected and simulated execution

### Phase 4: Safety review before live trading
Only after extensive testing should live execution even be considered.

Requirements before this phase:
- strategy validation across multiple market conditions
- stable paper trading results over meaningful time periods
- explicit safety controls defined and tested
- logging and audit trail coverage
- human review and approval

## Proposed source layout

```text
src/
  crypto/
    data/
    indicators/
    signals/
    simulation/
    risk/
    reports/
```

## Near-term build priorities

1. Define the core data model for candles, trades, and signals
2. Add indicator calculation utilities
3. Add analysis report generation
4. Add backtest and paper trading scaffolding
5. Add risk rules before any execution logic is considered

## What not to do yet

- do not connect exchange API order placement
- do not implement automatic live execution
- do not optimize for speed before correctness and traceability
- do not treat promising simulation results as proof of real-world safety
