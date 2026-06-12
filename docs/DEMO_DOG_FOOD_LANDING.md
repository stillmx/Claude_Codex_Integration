# Demo: Dog Food Landing Page

This demo shows how `Claude_Codex_Integration` works in a real project.

The goal is simple: Claude builds a small landing page, Codex audits it, Claude fixes only what is necessary, and Codex validates the final result.

## Purpose

This demo proves the main workflow:

```text
Claude builds.
Codex audits.
Claude fixes.
Codex validates.
```

The user does not work blindly. Claude does not approve its own work. Codex acts as an independent auditor and explains what is wrong, why it matters, and what should be corrected.

## Requirements

Before starting this demo, `Claude_Codex_Integration` must be installed globally.

Then open a new empty project folder and configure it with:

```text
Still, configura este proyecto para Claude+Codex_Integration.
```

After setup, the project should contain files and folders like:

```text
CLAUDE.md
AGENTS.md
.still/
.claude/
.agents/
.codex/
scripts/
docs/
prompts/
```

## Step 1: Ask Claude to build the landing page

Open Claude Code in the configured project and ask:

```text
Crea una landing simple para una tienda de alimento para perros en un solo archivo llamado demo.html.

Debe tener:
- Header
- Hero principal
- Boton o CTA
- Seccion de productos
- Footer
- Estilos CSS en el mismo archivo
- JavaScript solo si es necesario

No uses frameworks.
No instales dependencias.
```

## Expected Claude behavior

Claude should create:

```text
demo.html
```

Claude should also prepare a Codex audit in:

```text
.still/AUDIT_QUEUE.md
```

Claude should finish with a message similar to:

```text
Auditoria Codex:
Preparada en .still/AUDIT_QUEUE.md

Siguiente paso:
Abre Codex en este mismo proyecto y escribe:
Revisa este proyecto.
```

## Step 2: Ask Codex to audit the project

Open Codex in the same project and write:

```text
Revisa este proyecto.
```

## Expected Codex behavior

Codex should:

1. Read the Still instructions.
2. Read `.still/AUDIT_QUEUE.md`.
3. Audit `demo.html`.
4. Avoid modifying the product file unless explicitly authorized.
5. Write a full report in:

```text
.still/CODEX_REPORT.md
```

6. Write a user-friendly summary in:

```text
.still/CODEX_USER_SUMMARY.md
```

7. Explain the findings directly in the chat.

## Example Codex result: NEEDS_FIX

Codex may detect issues like:

```text
Estado: NEEDS_FIX

Que encontre:
- The main CTA does not navigate or perform any action.
- The mobile layout overflows horizontally.
- Some text has insufficient contrast.

Impacto:
- The user cannot use the main action.
- The page is not reliable on mobile devices.
- Accessibility and readability are affected.

Recomendacion:
Vuelve a Claude y escribe:
Revisa .still/CODEX_REPORT.md, corrige solo lo necesario y deja preparada una nueva auditoria para Codex.
```

## Step 3: Ask Claude to fix only what Codex reported

Return to Claude and write:

```text
Revisa .still/CODEX_REPORT.md, corrige solo lo necesario y deja preparada una nueva auditoria para Codex.
```

## Expected Claude behavior

Claude should:

1. Read the Codex report.
2. Modify only the necessary files.
3. Avoid rebuilding the entire page.
4. Explain what was corrected.
5. Prepare a new audit in:

```text
.still/AUDIT_QUEUE.md
```

6. Tell the user to return to Codex:

```text
Abre Codex en este mismo proyecto y escribe:
Revisa este proyecto.
```

## Step 4: Ask Codex to validate again

Return to Codex and write:

```text
Revisa este proyecto.
```

## Expected final Codex result: PASS

If the fixes are correct, Codex should finish with:

```text
Auditoria Codex finalizada.
Estado: PASS

Que encontre:
- The reported issues were corrected.
- The page renders correctly.
- No blocking issues remain for this task.

Recomendacion:
No hacen falta cambios adicionales para esta tarea.

Estado final:
Puedes considerar esta tarea finalizada.
```

Codex should also update:

```text
.still/CODEX_REPORT.md
.still/CODEX_USER_SUMMARY.md
.still/AUDIT_QUEUE.md
.still/STATUS.md
.still/NEXT_STEPS.md
.still/LAST_RESULT.md
```

## Final expected workflow

At the end of the demo, the project should show this flow:

```text
Claude created demo.html
Claude prepared Codex audit
Codex found issues
Claude fixed only those issues
Codex validated the result
Final status: PASS
```

## Why this demo matters

This demo shows the main value of `Claude_Codex_Integration`:

```text
Do not let one AI build and approve its own work.
```

With this workflow:

* Claude builds quickly.
* Codex audits independently.
* The user understands what is wrong.
* Claude fixes only what matters.
* Codex validates the final result.
* The project does not move forward blindly.

## Key benefit

`Claude_Codex_Integration` makes AI-assisted development safer and more reliable by adding a practical review loop between Claude and Codex.
