$Prompt = @"
Revisa este proyecto.

Sigue Still Assisted Handoff:
- Lee .still/AUDIT_QUEUE.md, .still/LOCKS.md, .still/STATUS.md y .still/NEXT_STEPS.md.
- Audita en modo read-only.
- No modifiques archivos de producto salvo autorización explícita.
- Escribe el diagnóstico en .still/CODEX_REPORT.md.
- Si la cola está vacía pero hay archivos de producto, registra un Process issue.
"@
Write-Output $Prompt
