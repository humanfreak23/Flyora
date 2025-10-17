from pathlib import Path
from typing import Dict


def load_named_queries(file_path: str) -> Dict[str, str]:
    path = Path(file_path)
    src = path.read_text(encoding="utf-8")
    queries = {}
    current_name = None
    current_lines = []
    for line in src.splitlines():
        if line.strip().startswith("-- name:"):
            # flush previous
            if current_name and current_lines:
                queries[current_name] = "\n".join(current_lines).strip()
                current_lines = []
            current_name = line.split(":", 1)[1].strip()
        else:
            if current_name:
                current_lines.append(line)
    if current_name and current_lines:
        queries[current_name] = "\n".join(current_lines).strip()
    return queries
