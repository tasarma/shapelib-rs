# Issue tracker: GitHub (with groundwork)

Issues for this repo live in GitHub Issues on **tasarma/shapelib-rs**. Use the `gh` CLI for all operations.

**Always pass `-R tasarma/shapelib-rs`.** This clone also has an `upstream` remote pointing at OSGeo/shapelib, so `gh` cannot safely infer the repo. Never create, comment on or label anything upstream: this is a personal fork with no upstream PRs.

## Source of truth: groundwork

Epics and user stories are owned by the groundwork plugin. They live as files in `docs/pm/` (`epics/EPIC-NNN-*.md`, `stories/US-NNN-*.md`), configured by `docs/pm/workflow.yaml`. `/groundwork:sync` pushes them **one way** to GitHub. On every sync it overwrites the title, body and labels of each issue that has a `tracker_id`.

Rules:

- **Never create an epic or story with `gh issue create`.** When a skill (`to-tickets`, `to-spec`, etc.) produces story-sized work, write a story file in `docs/pm/stories/` from `docs/pm/templates/user-story.md`. Set the frontmatter `id` (next free `US-NNN`), `title`, `epic` and `status: draft`, and leave `tracker_id` empty. Then tell the user to review it with `/groundwork:stories` and push it with `/groundwork:sync`. Only `approved` stories sync, and the `definition_of_ready` in `workflow.yaml` gates approval.
- **To change a story or epic, edit its file**, not the GitHub issue. Edits made on GitHub are lost at the next sync.
- **Groundwork-synced issues** have the `epic`, `user-story` or `epic:EPIC-NNN` label, or a `[US-NNN]` / `[EPIC-NNN]` title prefix. On these, **only add comments**. Never change their labels, title or body.
- **Everything else** (bugs, small tasks, chores, exploration) can be a plain GitHub issue. The conventions below apply to those.

## Conventions

- **Create an issue**: `gh issue create -R tasarma/shapelib-rs --title "..." --body "..."`. Use a heredoc for multi-line bodies.
- **Read an issue**: `gh issue view <number> -R tasarma/shapelib-rs --json number,title,body,labels,comments`.
- **List issues**: `gh issue list -R tasarma/shapelib-rs --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'` with appropriate `--label` and `--state` filters.
- **Make an issue a sub-issue of a parent**: link from the child side so the parent's body stays untouched. Use `gh issue create -R tasarma/shapelib-rs --parent <parent> ...`, or `gh api --method POST repos/tasarma/shapelib-rs/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>`. Without sub-issues, put `Part of #<parent>` at the top of the child body. A non-story issue that belongs to a story may be a sub-issue of the story's tracker issue (`tracker_id` in the story file).
- **Comment on an issue**: `gh issue comment <number> -R tasarma/shapelib-rs --body "..."`
- **Apply / remove labels** (non-groundwork issues only): `gh issue edit <number> -R tasarma/shapelib-rs --add-label "..."` / `--remove-label "..."`
- **Close**: `gh issue close <number> -R tasarma/shapelib-rs --comment "..."`. Closing a story issue is fine once its definition of done (in `workflow.yaml`) holds.

## Pull requests as a triage surface

**PRs as a request surface: no.** _(Set to `yes` if this repo treats external PRs as feature requests; `/triage` reads this flag.)_

When set to `yes`, PRs run through the same labels and states as issues, using the `gh pr` equivalents:

- **Read a PR**: `gh pr view <number> -R tasarma/shapelib-rs --comments` and `gh pr diff <number> -R tasarma/shapelib-rs` for the diff.
- **List external PRs for triage**: `gh api --paginate 'repos/tasarma/shapelib-rs/pulls?state=open' --jq '.[] | select(.author_association | IN("OWNER","MEMBER","COLLABORATOR") | not) | {number, title, author: .user.login, author_association, labels: [.labels[].name]}'`.
- **Comment / label / close**: `gh pr comment`, `gh pr edit --add-label`/`--remove-label`, `gh pr close` (all with `-R tasarma/shapelib-rs`).

GitHub shares one number space across issues and PRs, so a bare `#42` may be either: resolve with `gh pr view 42` and fall back to `gh issue view 42`.

## When a skill says "publish to the issue tracker"

- Story-sized work: write a draft story file in `docs/pm/stories/` as described under **Source of truth** above, and hand off to `/groundwork:stories` and `/groundwork:sync`.
- Anything else: create a GitHub issue on tasarma/shapelib-rs.

## When a skill says "fetch the relevant ticket"

Read the GitHub issue as in **Read an issue** above. If it is a groundwork-synced issue, also read its file in `docs/pm/` (find it by `tracker_id` or the `[US-NNN]` id). The file is authoritative.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with **child** issues as tickets. These are plain GitHub issues (exploration, not backlog), so groundwork never touches them.

- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body. `gh issue create -R tasarma/shapelib-rs --label wayfinder:map`.
- **Child ticket**: an issue linked to the map as a GitHub sub-issue (see **Make an issue a sub-issue of a parent**). Where sub-issues aren't enabled, add the child to a task list in the map body and put `Part of #<map>` at the top of the child body. Labels: `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: GitHub's **native issue dependencies**. Add an edge with `gh api --method POST repos/tasarma/shapelib-rs/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`, where `<blocker-db-id>` is the blocker's numeric **database id** (`gh api repos/tasarma/shapelib-rs/issues/<n> --jq .id`, _not_ the `#number` or `node_id`). GitHub reports `issue_dependencies_summary.blocked_by` (open blockers only, the live gate). Where dependencies aren't available, fall back to a `Blocked by: #<n>, #<n>` line at the top of the child body. A ticket is unblocked when every blocker is closed.
- **Frontier query**: list the map's open children (`gh issue list -R tasarma/shapelib-rs --state open`, scoped to the map's sub-issues / task list), drop any with an open blocker (`issue_dependencies_summary.blocked_by > 0`, or an open issue in the `Blocked by` line) or an assignee; first in map order wins.
- **Claim**: `gh issue edit <n> -R tasarma/shapelib-rs --add-assignee @me`, the session's first write.
- **Resolve**: `gh issue comment <n> -R tasarma/shapelib-rs --body "<answer>"`, then `gh issue close <n> -R tasarma/shapelib-rs`, then append a context pointer (gist + link) to the map's Decisions-so-far.
- **Promoting a finding to the backlog**: if wayfinding produces story-sized work, write a draft story file (see **Source of truth**). Don't turn the wayfinder issue into a story.
