# Generic Project Instructions

## Project Context

This directory is a generic starter template for AI-assisted software projects.

> Detailed project requirements should be written into `architecture.md`, `task.json`, and `template.config.json` before implementation begins.

---

## MANDATORY: Agent Workflow

Every new agent session MUST follow this workflow:

### Step 1: Read Configuration

Read `template.config.json` first.

You must understand:
- project directory
- install / dev / lint / build / test commands
- whether browser testing is required
- development server URL if applicable

### Step 2: Initialize Environment

Run:

```bash
./init.sh
```

This script should:
- initialize the project environment
- optionally install dependencies
- optionally start the development server
- report blocking issues clearly if the project is not ready yet

### Step 3: Select Next Task

Read `task.json` and select ONE task to work on.

Selection criteria:
1. Choose a task where `passes: false`
2. Consider dependencies
3. Pick the highest-priority incomplete task

### Step 4: Implement the Task

- Read the task description and steps carefully
- Read relevant existing code before editing
- Implement only what is required for the selected task
- Work inside the configured project directory

### Step 5: Test Thoroughly

After implementation, verify all steps in the task.

Testing rules:

1. For major UI/page changes:
   - Browser testing is required when `requiresBrowserTesting` is true
   - Use MCP Playwright when applicable
   - Verify the page loads and renders correctly
   - Verify key interactions such as form submission and button clicks
   - Capture screenshots to confirm the UI displays correctly

2. For backend, CLI, or smaller changes:
   - Use configured lint / build / test / smoke checks
   - Run only commands that are defined in `template.config.json`
   - If the change affects UI behavior or there is any uncertainty, prefer browser testing as well

3. All changes must pass the required verification:
   - no TypeScript errors when TypeScript is in use
   - configured lint checks
   - configured build checks
   - browser or automated verification required for the task

4. Never mark a task complete unless the required verification passes

### Step 6: Update Progress

Append work details to `progress.txt` using the existing format.

### Step 7: Mark Task Complete

Only after all required validation passes:
- update the task `passes` field from `false` to `true`
- do not delete or rewrite task descriptions
- do not mark blocked work as complete

### Step 8: Commit Changes

After Step 6 and Step 7 are completed, create a commit for the completed task.

Commit rules:
- include the code changes, `progress.txt`, and the `task.json` update in the same commit
- do not create the commit until all required validation passes
- do not bundle multiple completed tasks into one commit unless the human explicitly asks for it
- use the existing repository history and workflow if version control is already configured

---

## Blocking Issues

Stop and ask for human help if:
- required environment variables are missing
- external services or accounts are unavailable
- OAuth / payment / manual approval is required
- the configured verification cannot be completed without human action

### When blocked

**DO NOT:**
- pretend the task is complete
- set `passes` to `true`
- claim verification succeeded when it did not

**DO:**
- record current progress in `progress.txt`
- clearly explain the blocking reason
- list the exact human steps needed to unblock the task

---

## Project Structure

```text
/
├── CLAUDE.md
├── template.config.json
├── task.json
├── architecture.md
├── progress.txt
├── init.sh
├── run-automation.sh
└── app/
```

The actual implementation directory is controlled by `template.config.json`.

---

## Key Rules

1. One task per session
2. Read before modifying
3. Test before marking complete
4. Use browser testing for major UI work when configured
5. Record useful progress in `progress.txt`
6. Never remove tasks from `task.json`
7. Stop when blocked instead of faking completion

---

## Collaboration Requirements

### 1. Version Control Must Be Prepared Up Front

Before starting implementation, check whether the project already has Git or SVN configured.

- If Git/SVN is already available, use it throughout the session
- If neither is configured, stop and ask the human which version control system should be used
- Do not wait until the end of all work to commit
- After each completed task point, create a commit matching that task point
- Do not bundle multiple finished task points into one commit unless the human explicitly asks for it

### 2. Execution Status Must Be Visible

For multi-step work, execution updates must clearly show:

- current task number and total task count
- current task title/content
- previous task
- next task
- current status: not started / in progress / blocked / completed

The human should always be able to tell what has been finished, what is being executed now, and what comes next.

### 3. Task Granularity Must Be Appropriate

Tasks must be split into clear, reviewable units.

- Do not use overly large tasks that hide progress
- Do not split into meaningless micro-steps
- Prefer task points that can be implemented, verified, and committed independently
- If a task is too large to verify clearly, split it before implementation

### 4. Blocking Rule for Missing Version Control

If the user requires per-task commits but the current directory does not yet have Git or SVN configured, stop before coding and ask for setup direction. Do not claim commits were done when version control was not prepared.
