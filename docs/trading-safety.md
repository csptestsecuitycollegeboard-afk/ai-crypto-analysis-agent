# Trading Safety

## Safety posture

This workspace must remain analysis-first and simulation-first.

Live trading is not enabled.

Any future move toward real execution must be deliberate, slow, testable, and explicitly approved.

## Current allowed activities

- market analysis
- indicator calculation
- signal generation
- backtesting
- paper trading
- reporting and monitoring

## Current forbidden activities

- placing live buy/sell orders
- connecting order execution to exchange accounts
- unattended real-money deployment
- enabling autonomous capital allocation

## Core safety principles

### 1. Separate analysis from execution
Analysis code should not automatically become execution code.

Keep these layers distinct:
- market data and analysis
- signal generation
- simulation
- risk controls
- future execution layer

### 2. Require simulation before trust
No strategy should be considered for live use without:
- historical backtesting
- paper trading in real-time conditions
- review of drawdowns, volatility, and failure cases

### 3. Log every decision
The system should keep audit-quality logs for:
- incoming market data snapshots used for decisions
- generated signals
- simulated trades
- rejected trades and why they were rejected
- safety rule triggers

### 4. Build risk controls before execution
Before live trading is considered, define and test:
- max position sizing
- max daily loss
- per-asset exposure caps
- kill switch conditions
- stale data detection
- duplicate order prevention
- cooldowns after abnormal conditions

### 5. Keep a human in the loop
Before any live trading phase:
- require explicit operator approval
- review strategies manually
- review system health manually
- confirm that fail-safe behavior works under degraded conditions

## Minimum gate before live trading consideration
All of the following should be true first:
- consistent simulation framework exists
- paper trading has run successfully for a meaningful period
- strategy performance is evaluated net of fees/slippage assumptions
- risk controls are implemented and tested
- audit logs are complete and understandable
- human approval is explicitly given

## Recommended future controls

### Technical controls
- read-only market data credentials by default
- separate credentials for any future execution environment
- environment flag that defaults to simulation mode
- hard block on live execution unless manually enabled in a dedicated reviewed path
- alerting on failures, stale data, and limit breaches

### Operational controls
- checklist before enabling any live environment
- written rollback procedure
- documented kill switch process
- post-mortem review for every major simulation or execution anomaly

## Non-goal for now

This workspace is not a live trading bot.

Right now it is a research, analysis, and simulation environment only.
