# ZERO HOUR — Multiplayer Architecture Notes

## Goals
- Responsive matches on mobile networks.
- Consistent authoritative match outcomes.
- Protection against trivial client-side cheating.
- Scalable deployment as concurrency requirements become known.

## Initial architecture direction
The client should send player inputs and requests; trusted server-side systems should validate important gameplay outcomes such as damage, inventory, match results, and progression.

## Systems to prototype
1. Lobby and matchmaking.
2. Room/session lifecycle.
3. Player movement replication.
4. Weapon firing and hit validation.
5. Match state and results.
6. Reconnection and disconnect handling.

## Decisions still open
- Networking framework and transport.
- Dedicated server hosting provider and regions.
- Expected players per Battle Royale match.
- Match tick rate and bandwidth budget.
- Authentication and persistence provider.
- Anti-cheat approach and moderation tools.

## Security principles
- Never trust the client for currency, inventory ownership, damage, or final match results.
- Keep secrets and service credentials out of the Unity client and Git repository.
- Use TLS for service communication.
- Rate-limit sensitive endpoints and log security-relevant events.
- Define retention and privacy practices before collecting player data.
