# Codex statusline

A dependency-free Python stdio MCP provider adapted from Codex's create-statusline
starter. Uses UI extensions version 1 and the active thread's snapshot.

Shows project directory, Git branch, model/reasoning, agent state, context remaining,
and available account usage windows. Missing usage fields are omitted. Percentages
show the allowance remaining; yellow means 25% or less and red means 10% or less.
Git reads use the displayed thread's working directory with a 500 ms timeout.
Detached HEAD is labeled `detached`; non-Git directories omit the branch.

## Install

From this repository, register the provider on the machine running Codex:

```sh
codex mcp add developer-statusline -- /usr/bin/python3 -u "$PWD/mac/codex/statusline.py"
```

Use an available Python 3.8+ interpreter on other machines. The repository must
remain at the registered path; re-run registration if you move it.

Start a new conversation, open `/statusline`, choose **Choose a status line
provider**, then select **Developer statusline**. Switch between threads with
different working directories to verify that the footer follows the active one.

Edit `render` to customize fields. Restart the provider's stdio process after
changes (restarting Codex also does this). To revert, choose **Default status line**
in the provider picker. To unregister:

```sh
codex mcp remove developer-statusline
```
