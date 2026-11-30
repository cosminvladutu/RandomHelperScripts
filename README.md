# RandomHelperScripts

A collection of small helper scripts for everyday development tasks. More scripts will be added over time.

## Scripts

### Install-Skill.ps1

Installs an agent skill globally so it is available in GitHub Copilot CLI, VS Code and Visual Studio (including Insiders).

**How it works**

1. Takes the path to a skill file (or a folder containing it).
2. Reads the skill `name` from the file's frontmatter (or uses `-Name`).
3. Copies the file as `SKILL.md` into `<skill root>\<name>\` for each target root, under the current user's profile (resolved dynamically, so it works on any machine).

Default target roots: `~\.copilot\skills`, `~\.claude\skills`, `~\.agents\skills`.

**Usage**

```powershell
.\Install-Skill.ps1                       # prompts for the path
.\Install-Skill.ps1 -Path C:\Downloads\SKILL.md
.\Install-Skill.ps1 -Path C:\skills\my-skill -FileName my-skill.md
.\Install-Skill.ps1 -Path .\SKILL.md -Targets .copilot\skills,D:\shared\skills
```

| Parameter   | Description                                                              | Default                                      |
|-------------|--------------------------------------------------------------------------|----------------------------------------------|
| `-Path`     | Skill file or folder (prompted if omitted)                               | -                                            |
| `-FileName` | Skill file name to look for when `-Path` is a folder                     | `SKILL.md`                                   |
| `-Name`     | Skill folder name                                                        | `name` from frontmatter                      |
| `-Targets`  | Skill roots, relative to the user profile or absolute                    | `.copilot\skills`, `.claude\skills`, `.agents\skills` |

Existing skills with the same name are overwritten. Restart your tools afterwards to load the skill.
