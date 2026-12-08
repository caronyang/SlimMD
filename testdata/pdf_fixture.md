# PDF pagination fixture

This document exercises the print stylesheet: a diagram taller than one A4
page must be scaled to fit instead of pushing a blank page out, and the pages
around it must stay free of empty gaps.

Filler paragraph so the diagram does not start on the very first line of the
page. It repeats a few times to move the page boundary into an interesting
place, the way a real document would.

Filler paragraph so the diagram does not start on the very first line of the
page. It repeats a few times to move the page boundary into an interesting
place, the way a real document would.

Filler paragraph so the diagram does not start on the very first line of the
page. It repeats a few times to move the page boundary into an interesting
place, the way a real document would.

## A tall flowchart

```mermaid
flowchart TD
    A[Assign a firmware update<br/>to the device] --> B[Server sends the<br/>update command]
    B --> C[Device downloads the<br/>firmware over HTTPS]
    C --> D{Checksum matches<br/>the server value?}
    D -->|No| E[Abort the update<br/>and report]
    D -->|Yes| F[Place the firmware<br/>in the target location]
    F --> G[Reboot the device]
    G --> H[Start updating<br/>the firmware]
    H --> I[Report the update<br/>result]
```

## A sequence diagram after it

```mermaid
sequenceDiagram
    participant Operator
    participant Server
    participant Device
    Operator->>Server: Assign the update
    Server->>Device: Download path + checksum
    Device->>Server: Request the firmware
    Server-->>Device: Firmware image
    Device->>Device: Verify checksum
    Device-->>Server: Report the result
```

## Closing section

Text after the diagrams, to make sure the pagination continues normally and
no trailing blank page is produced.
