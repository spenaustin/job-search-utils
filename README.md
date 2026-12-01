# Job Search Utilities

Two scheduled [Claude](https://claude.com/claude-code) tasks plus a folder convention that automate the grind of a job search:

| Piece | What it does |
|---|---|
| **Daily Job Search** (`tasks/daily-job-search.md`) | Every morning: reads your job-alert emails (and public job feeds), filters against your preferences, picks ~10 new roles, and for each creates a posting summary, a **tailored one-page resume** (docx + PDF) and **interview prep notes**. |
| **Interview Roundup** (`tasks/interview-roundup.md`) | Every morning: scans Gmail for recruiter/interview mail, flags urgent items, suggests pipeline statuses and draft replies, and publishes a private phone-friendly page plus a push notification. |
| **Workflow** | A shared workspace folder (`profile.md`, `base-resume.docx`, `seen-jobs.csv`, `jobs/`) that ties the two together, plus optional per-job prep sessions. |

**Safety by design:** Gmail access is read-only by instruction. The tasks never apply to jobs, fill forms, log in, create accounts, or send messages. You apply and reply yourself. Resumes may be reordered and re-keyworded but must never invent experience.

> These are Claude Code **scheduled tasks** (Claude desktop app). They run on your machine, so the computer must be awake at the scheduled time.

## Requirements

- Claude desktop app (Code tab) with scheduled tasks, on Windows (the setup script is PowerShell; the prompts are OS-agnostic if you adapt the paths)
- A Gmail account that receives your job alerts
- The **Gmail connector** enabled in Claude (step 3)
- Your resume in Word format (`.docx`)

## Setup

### 1. Clone and run the setup script

```powershell
git clone https://github.com/spenaustin/job-search-utils.git job_search_utils
cd job_search_utils
.\scripts\setup.ps1 -Workspace "$HOME\Job Search"
```

This creates your **workspace** folder (default `~\Job Search`) containing `profile.md`, `seen-jobs.csv` and `jobs\`, and renders the task prompts into `dist\` with your workspace path filled in. Re-running is safe; it never overwrites your existing `profile.md` or `seen-jobs.csv`.

Your personal data lives in the workspace, **outside this repo**, so it can't be committed by accident. (`.gitignore` also blocks `*.docx`, `*.pdf`, `profile.md`, etc.)

### 2. Copy your resume into the workspace

Copy your current resume to:

```
<workspace>\base-resume.docx
```

- It must be `.docx`. This is the **source of truth**: tailored copies are derived from it and Claude is instructed never to invent or inflate anything not in it.
- Keep it to **one page** and simply formatted (no text boxes/tables-in-tables) so tailored copies keep the layout.
- Optionally also keep `base-resume.pdf` alongside for reference.
- Update it whenever your experience changes; every future tailored resume picks it up.

### 3. Set up Gmail access (read-only)

1. In the Claude desktop app, open **Settings → Connectors** and add/enable **Gmail**; sign in to the Google account that receives your job alerts.
2. **Restrict it to read-only with tool permissions.** Google's consent screen is not read-only: it asks for access to view mail *and* manage drafts, and the connector's tool list includes send, reply, forward, draft, label and trash tools. The read-only control is in Claude's connector settings instead: open the Gmail connector's **Tool permissions**, leave the read-only group (search/read threads and messages, list labels) on **Always allow**, and set the **write/delete** group to **Needs approval** or, better, **Blocked**. The tasks only use `search_threads`, `get_thread`, `get_message` and `list_labels`.
   - Exact setting names and which plans expose per-tool controls can differ; Anthropic's [Gmail connector docs](https://claude.com/docs/connectors/google/gmail) and [Google Workspace connector help article](https://support.claude.com/en/articles/10166901-use-google-workspace-connectors) are the authority.
   - The task prompts also forbid any mailbox changes, but that is an instruction, not enforcement. Blocking the write tools is what actually enforces it.
3. Make sure the connector is enabled for scheduled tasks too, not just interactive sessions.

If you want alerts in a dedicated inbox, create a separate Gmail account for alerts and use that one.

### 4. Subscribe to job-board alerts

The Daily Job Search treats alert emails as its primary source. Create saved searches **with email alerts (daily)** for your target titles and remote filter on as many of these as you like, all delivered to the Gmail account from step 3:

| Board | Where | Sender the task looks for |
|---|---|---|
| LinkedIn | Jobs → search → *Set alert* | `jobalerts-noreply@linkedin.com`, `jobs-noreply@linkedin.com` |
| Indeed | Search → *Be the first to see new jobs* | `donotreply@jobalert.indeed.com`, `alert@indeed.com` |
| Built In | builtin.com → Jobs → save search / alert | `@builtin.com` |
| Wellfound | Saved searches → email alerts | `@wellfound.com` |
| Levels.fyi | Jobs → alerts | `@levels.fyi` |
| Welcome to the Jungle | Search → *Create alert* | `@welcometothejungle.com` |
| ZipRecruiter | Search → *Get job alerts* | `@ziprecruiter.com` |
| Glassdoor | Search → *Create job alert* | `@glassdoor.com` |

Tips:
- Use specific queries per target role ("senior data engineer", "senior analytics engineer") with the *Remote* filter.
- If a board's sender address differs from the table, add it to **Extra sender addresses** in `profile.md`.
- Public feeds (RemoteOK, Himalayas, We Work Remotely, Hacker News "Who is hiring?") need no signup; the task reads them directly.
- Use only alert subscriptions, not auto-apply features.

### 5. Edit `profile.md`

Open `<workspace>\profile.md` and fill in every section: target roles and title variants, location rules, salary floor/target, resume page limit, preferred stack, **experience highlights** (3-5 real accomplishments with metrics; interview prep is built around these), job boards, **companies to exclude** (current employer, active conversations), and known company slugs for Greenhouse/Lever/Ashby boards.

The tasks read this file on every run, so you can tune results at any time without touching the prompts.

### 6. Create the scheduled tasks

The rendered prompts are in `dist\`. In the Claude desktop app (Code tab), ask Claude:

> Create a scheduled task named `daily-job-search` that runs daily at 6:30 AM using the prompt in `<repo>\dist\daily-job-search.md`.
>
> Create a scheduled task named `morning-interview-roundup` that runs daily at 6:45 AM using the prompt in `<repo>\dist\interview-roundup.md`.

(Or use the app's **Scheduled** page and paste the file contents, minus the `---` front-matter header.) Run the Daily Job Search a few minutes before the roundup so the roundup can include that day's job list.

Click **Run now** on each once to approve tool permissions (Gmail reads, web fetch, file writes, Artifact publishing, push notifications) so scheduled runs don't stall on prompts.

### 7. Optional: pipeline organization and prep sessions

Scheduled runs can't start sessions, so the daily summary ends with `Threads needed: <job folders>`. When you want to work on a role, ask Claude to open a prep session for that folder. Many people also create sidebar groups matching the roundup's pipeline stages: *New – to apply, Applied – waiting on recruiter, Recruiter screen, In progress – interviews, Final stages, Offer, Closed*. The roundup only **suggests** moves.

## Daily routine

1. Skim the roundup page/notification.
2. Open the day's `jobs\YYYY-MM-DD_summary.md`.
3. For roles you like, review `resume-<Company>.pdf` and `prep.md`, then **apply yourself**.
4. Change a row's `status` in `seen-jobs.csv` (e.g. `new` → `applied`) so you can track it.

## Workspace layout

```
<workspace>/
  profile.md            your preferences (edit this)
  base-resume.docx      source-of-truth resume (you provide)
  seen-jobs.csv         dedupe log: date,company,title,url,status
  roundup-url.txt       auto-managed URL of your private roundup page
  jobs/
    YYYY-MM-DD_summary.md
    YYYY-MM-DD_company_title/
      posting.md  resume.docx  resume-Company.pdf  prep.md
```

## Repo layout

```
tasks/        task prompt templates ({{WORKSPACE}} placeholder)
templates/    starter profile.md and seen-jobs.csv
scripts/      setup.ps1
dist/         rendered prompts (generated, gitignored)
```

## Customizing

- Change search behaviour, filters, or output by editing `tasks/*.md`, then re-run `setup.ps1` and update the scheduled task prompt.
- Keep the guardrails (read-only Gmail, no applying, no invented experience) unless you fully understand the trade-offs.

## Privacy

Your resume, profile, email contents and job history stay on your machine in the workspace folder. Email content is sent to Claude for processing under your Claude account's terms. The roundup page is a private artifact; check its sharing settings before sending the link to anyone.

## Troubleshooting

- **No jobs found:** check that alerts are arriving in the connected Gmail account and that sender addresses match (step 4).
- **Task didn't run:** the computer was asleep/off, or the task is disabled.
- **Resume over one page:** lower the content in `base-resume.docx` or raise `Page limit` in `profile.md`.
- **Same job keeps appearing:** make sure `seen-jobs.csv` is in the workspace and its header row is intact.

## License

MIT, see [LICENSE](LICENSE).
