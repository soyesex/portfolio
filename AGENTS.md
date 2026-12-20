<!-- BEGIN:nextjs-agent-rules -->
# This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` before writing any code. Heed deprecation notices.
<!-- END:nextjs-agent-rules -->

# Flujo de trabajo en git

Dos agentes comparten este repo: Claude es el dev y Codex es QA. Los commits y los PRs se escriben en inglés. El detalle y los comandos están en `docs/flujo-git.md`; léelo antes de crear un worktree.

## Ramas
- `main` es producción y `staging` es la rama de integración y QA. Cada una recibe cambios solo por PR.
- Cada tarea vive en una rama corta, `feat/<nombre>` o `fix/<nombre>`, con su propio worktree.
- Claude abre `feat/*` y `fix/*`. Codex abre solo `fix/*`. Toda `fix/*` nace de `staging`.
- Los commits siguen Conventional Commits: `feat:`, `fix:`, `test:`, `chore:`, `docs:`.

## PRs
- Todo PR se abre con auto-merge (`gh pr merge --auto`).
- Una `feat/*` entra a `staging` con squash. `staging` entra a `main` con merge commit.
- Los arreglos `fix/*` entran a `staging` por PR con squash. Nadie hace push directo a `staging` ni a `main`.

## Bugs que encuentra QA
- Si falta algo que el ticket, la tarea o el plan pedían de forma explícita, vuelve a Claude.
- Si es un bug menor que no necesita rehacer trabajo, Codex lo arregla en un `fix/*`, lo prueba, lo sube y lo vuelve a probar en el entorno desplegado.

## Worktrees
- Máximo 5 worktrees a la vez, sin contar el repo principal. Antes de crear uno o de levantar su servidor, el dev comprueba que quedan 4 GB de RAM libres. Si no se cumple, no lo crea, deja la tarea en cola y se lo dice a Johan.
- Cada worktree usa su propio puerto.
- Al terminar, el dev quita el worktree y borra la rama local con `scripts/limpiar-ramas.ps1`, que solo borra ramas cuyo PR ya se mergeó. `git branch -D` sigue bloqueado.

## Comandos que nadie ejecuta
`git push --force`, `git reset --hard`, `git clean -f`, `git checkout .`, `git restore .`, `git branch -D`, `git rebase`, `git push` a `main` o a `staging`, cualquier comando con `--no-verify`, `gh repo delete`, y leer, editar o commitear `.env.local`. Un worktree nuevo recibe `.env.local` con un comando de copia, sin abrir el archivo.

## Código
- Sin comentarios que expliquen decisiones o código: quien lea debe leer el código, no el comentario. Se permiten solo las directivas técnicas (lint, tipos) cuando no hay otra forma.
- El código debe ser legible para una persona y para una máquina: nombres completos y descriptivos, funciones cortas con una sola responsabilidad, archivos pequeños, tipos explícitos y sin trucos.
