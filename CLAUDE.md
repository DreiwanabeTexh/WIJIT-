@AGENTS.md

## Claude Code specifics
- Use the Superpowers skills for TDD (`test-driven-development`), brainstorming and code review; use Spec Kit skills (`/speckit-specify`, `/speckit-clarify`, `/speckit-plan`, `/speckit-tasks`, `/speckit-analyze`, `/speckit-implement`; Codex uses `$speckit-*`) for spec, plan and tasks.
- When Superpowers and Spec Kit both want to write a plan, **Spec Kit's `tasks.md` wins**.
- Use the Dart/Flutter MCP server for analyze/test/widget inspection when available, and Context7 for drift, Flutter and Android API docs.
- Prefer reusing existing code and built-ins (ponytail) before writing new code.
