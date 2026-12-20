# Flujo de git y worktrees

Decidido por Johan el 2026-12-17. Las reglas cortas están en `AGENTS.md`; aquí está el detalle.

## Estado
- La rama `staging` y las reglas de GitHub para `main` y `staging` existen desde 2026-12-17: solo se entra por PR, sin force push ni borrado, y para el administrador también. `staging` acepta solo squash y `main` solo merge commit.
- Los bloqueos de cada agente viven en `.claude/settings.json` (Claude) y `.codex/rules/git.rules` (Codex). Los de Claude están probados. Los de Codex pasan `codex execpolicy check`, pero no se confirmó que Codex cargue reglas de esta carpeta sin marcarla como de confianza.

## Ciclo de una tarea
1. Claude crea el worktree y la rama `feat/<nombre>` desde `main`.
2. Claude desarrolla y prueba en local.
3. Claude hace commit, push y abre un PR a `staging` con auto-merge y squash.
4. Codex prueba en el entorno desplegado de `staging`.
5. Si falta algo que pedían el ticket, la tarea o el plan, la tarea vuelve a Claude.
6. Si es un bug menor, Codex abre `fix/<nombre>` desde `staging`, lo arregla, lo prueba y abre un PR con auto-merge hacia `staging`, con squash. Así `staging` no arrastra una rama que ya se integró con squash.
7. Codex prueba otra vez en `staging` y, si todo va bien, `staging` entra a `main` por PR con merge commit.
8. Al terminar se borran el worktree y la rama.

## Quién hace qué
| | Claude | Codex |
|---|---|---|
| Crear worktree y rama `feat/*` | sí | no |
| Crear rama `fix/*` | sí, desde `staging` | sí, desde `staging` |
| Commit, push y PR con auto-merge | sí | sí, solo en `fix/*` hacia `staging` |
| Push directo a `main` o `staging` | no | no |

## Worktrees
Los worktrees viven fuera del repo, en `C:\Users\suare\proyectos\portfolio-wt\<rama>`.

Antes de crear uno:
```
git worktree list
(Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB
Get-NetTCPConnection -State Listen | Where-Object LocalPort -In 3000..3005
```
- Máximo 5 worktrees, sin contar el repo principal. Un worktree parado ocupa disco (unos 570 MB de `node_modules`), no memoria.
- La memoria se gasta al levantar el servidor: el dev lo levanta solo si quedan 4 GB de RAM libres.
- Si no se cumple, no crea el worktree, deja la tarea en cola y le avisa a Johan.

Crear:
```
git worktree add C:\Users\suare\proyectos\portfolio-wt\feat-nombre -b feat/nombre main
Copy-Item .env.local C:\Users\suare\proyectos\portfolio-wt\feat-nombre\.env.local
npm install
npm run dev -- -p 3001
```
- Un puerto distinto por worktree: 3001, 3002 y así. El 3000 queda para el repo principal.
- `.env.local` se copia con el comando de arriba, sin abrirlo, y nunca se commitea. Si ya existe en el destino, no se sobrescribe.
- Los worktrees solo reciben archivos que estén commiteados. `.claude/settings.local.json` es local y no viaja.

Borrar al terminar:
```
git worktree remove C:\Users\suare\proyectos\portfolio-wt\feat-nombre
```
```
powershell -File scripts\limpiar-ramas.ps1
```
`git branch -d` rechaza una rama integrada con squash y `git branch -D` está bloqueado. El script borra una rama local solo si GitHub tiene un PR mergeado cuyo último commit es el de la rama. Deja las ramas con trabajo sin mergear y las que están abiertas en un worktree.

## Bloqueos
La lista está en `AGENTS.md`. Son reglas de cada herramienta, no una barrera de seguridad: cubren la forma habitual de cada comando. Variantes como `git -C . push` o una opción puesta al final pueden esquivarlas. Lo que las vuelve firmes son las reglas de GitHub sobre `main` y `staging`, que se aplican en el servidor. Para cambiarlas: Settings, Rules, Rulesets del repo.
