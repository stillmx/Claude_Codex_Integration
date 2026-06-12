# Still Role Matrix v2.9

| Scenario | Claude | Codex |
|---|---|---|
| Create UI / page / app | Builder | Auditor |
| Refactor | Planner + Builder | Regression reviewer |
| Bug investigation | Architect + reviewer | Investigator |
| Tests | Decides scope | Audits and suggests coverage |
| Agents / prompts | Designer | Safety and ambiguity auditor |
| Final approval | Reviews Codex report | Provides findings |

Default:

```text
Claude builds and prepares handoff.
Codex audits and reports.
```
