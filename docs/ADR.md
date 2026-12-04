## ADR-1: Project tree architecture

Author: Christian Farrel Tanmel

**Context:** Project tree architecture is being decided.
**Decision:** We selected MVVM Feature-first architecture, which separate app directories by features.
**Rationale:** We decided to use Feature-first because the SRS module separate member's job by features (pets & time, shop & wallet, expeditions & achievements) not by layers.
**Rejected alternative:** We did not use Layer-first because as said, the SRS module separate member's job by features.
**Consequences:** For the team workflow, it is cleaner and more efficient to use Feature-first. It also helps the team to navigate between the app directories, for example something related to pets broke. So the we only need to go inside pets directory and ignore other directories to fix the problem.
