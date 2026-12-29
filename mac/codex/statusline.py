"""A Codex statusline provider using newline-delimited MCP over stdio."""

import json
import math
from pathlib import Path
import subprocess
import sys


URI = "ui://developer-statusline/footer"
TOOL = {
    "name": "statusline",
    "title": "Developer statusline",
    "description": "Show project, branch, model, context, and usage limits.",
    "inputSchema": {"type": "object", "properties": {}},
    "_meta": {
        "openai/ui": {"entrypoints": [{"type": "statusline", "resourceUri": URI}]}
    },
}


def text(value, color):
    # Bound external labels and strip terminal control characters.
    label = " ".join(str(value).split())
    label = "".join(char for char in label if char.isprintable())
    return {"type": "text", "props": {"color": color}, "children": [label[:160]]}


def branch_name(cwd):
    """Read the displayed thread's checkout, with a bounded subprocess."""
    try:
        result = subprocess.run(
            ["git", "-C", cwd, "rev-parse", "--abbrev-ref", "HEAD"],
            capture_output=True, text=True, timeout=0.5, check=False,
        )
        if result.returncode == 0:
            branch = result.stdout.strip()
            return "detached" if branch == "HEAD" else branch
    except (OSError, subprocess.TimeoutExpired, UnicodeError):
        pass
    return None


def number(value):
    return isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value)


def remaining(used):
    return max(0, min(100, 100 - used))


def usage_color(left, default):
    return "red" if left <= 10 else "yellow" if left <= 25 else default


def window_label(minutes, fallback):
    if not number(minutes) or minutes <= 0:
        return fallback
    if minutes % 10080 == 0:
        return f"{minutes / 10080:g}w"
    if minutes % 1440 == 0:
        return f"{minutes / 1440:g}d"
    if minutes % 60 == 0:
        return f"{minutes / 60:g}h"
    return f"{minutes:g}m"


def render(state):
    """Version-1 UI: all thread-specific values come from this read's snapshot."""
    thread = state.get("thread") or {}
    model = thread.get("model") or {}
    children = []
    cwd = (thread.get("workspace") or {}).get("cwd")
    if cwd:
        children.append(text(Path(cwd).name or cwd, "status-path"))
        if branch := branch_name(cwd):
            children.append(text(f"git:{branch}", "status-branch"))
    model_label = model.get("display_name") or "Codex"
    if reasoning := model.get("reasoning_level"):
        model_label += f" · {reasoning}"
    children.append(text(model_label, "status-model"))
    if agent_state := (thread.get("agent") or {}).get("state"):
        children.append(text(agent_state, "status-state"))

    context = (thread.get("usage") or {}).get("context") or {}
    used = context.get("used_percentage")
    if not number(used):
        tokens, size = context.get("used_tokens"), context.get("context_window_size")
        if number(tokens) and number(size) and size > 0:
            used = tokens / size * 100
    if number(used):
        left = remaining(used)
        children.append(text(f"ctx {left:.0f}% left", usage_color(left, "status-usage")))

    limits = (state.get("account") or {}).get("rate_limits") or []
    for limit in limits[:3]:
        for key, fallback in (("primary_limit", "primary"), ("secondary_limit", "secondary")):
            window = limit.get(key) or {}
            used = window.get("used_percent")
            if number(used):
                left = remaining(used)
                label = window_label(window.get("window_minutes"), fallback)
                if len(limits) > 1:
                    label = f"{limit.get('limit_name') or limit.get('limit_id') or 'usage'} {label}"
                children.append(text(f"{label} {left:.0f}% left", usage_color(left, "status-limit")))
    return {
        "type": "row",
        "props": {"gap": 2, "rowGap": 0, "wrap": "wrap"},
        "children": children,
    }


def respond(method, params):
    if method == "initialize":
        return {
            "protocolVersion": "2025-06-18",
            "capabilities": {"tools": {}, "resources": {}},
            "serverInfo": {"name": "developer-statusline", "version": "1.0"},
        }
    if method == "ping":
        return {}
    if method == "tools/list":
        return {"tools": [TOOL]}
    if method == "tools/call":
        if params.get("name") != TOOL["name"]:
            raise ValueError("Unknown tool name")
        return {
            "content": [{"type": "text", "text": f"The statusline resource is {URI}."}]
        }
    if method == "resources/list":
        return {
            "resources": [
                {"name": "footer", "uri": URI, "mimeType": "application/json"}
            ]
        }
    if method == "resources/templates/list":
        return {"resourceTemplates": []}
    if method == "resources/read":
        if params.get("uri") != URI:
            raise ValueError("Unknown resource URI")
        state = params.get("_meta", {}).get("com.openai/codex-statusline-state", {})
        return {
            "contents": [
                {
                    "uri": URI,
                    "mimeType": "application/json",
                    "text": json.dumps(render(state), ensure_ascii=False),
                }
            ]
        }
    raise KeyError(method)


def main():
    for line in sys.stdin.buffer:
        reply = {"jsonrpc": "2.0", "id": None}
        try:
            request = json.loads(line)
            if not isinstance(request, dict) or not isinstance(
                request.get("method"), str
            ):
                reply["error"] = {"code": -32600, "message": "Invalid request"}
            elif "id" not in request:
                continue
            else:
                reply["id"] = request["id"]
                reply["result"] = respond(request["method"], request.get("params", {}))
        except json.JSONDecodeError:
            reply["error"] = {"code": -32700, "message": "Parse error"}
        except KeyError:
            reply["error"] = {"code": -32601, "message": "Method not found"}
        except (TypeError, ValueError, AttributeError):
            reply["error"] = {"code": -32602, "message": "Invalid parameters"}
        print(json.dumps(reply), flush=True)


if __name__ == "__main__":
    main()
