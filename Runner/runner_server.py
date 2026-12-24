"""Local Python runner for Coding Lab.

Run on the Mac that is connected to the iPhone:
    python3 runner_server.py --host 0.0.0.0 --port 8765
"""
from __future__ import annotations

import ast
import json
import subprocess
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

CHECKS = {
    "hide_card": [
        ("16 цифр", "assert hide_card('1234567890123456') == '************3456'"),
        ("пробелы", "assert hide_card('3456 9012 5678 1234') == '************1234'"),
        ("лишние пробелы по краям", "assert hide_card('  103 43948 19446 323  ') == '************6323'"),
    ],
    "same_parity": [
        ("пустой список", "assert same_parity([]) == []"),
        ("чётные", "assert same_parity([6, 0, 67, -7, 10, -20]) == [6, 0, 10, -20]"),
        ("нечётные", "assert same_parity([-7, 0, 67, -9, 70, -29, 90]) == [-7, 67, -9, -29]"),
    ],
    "is_valid": [
        ("4 цифры", "assert is_valid('4367') is True"),
        ("6 цифр", "assert is_valid('900876') is True"),
        ("буквы запрещены", "assert is_valid('89abc1') is False"),
        ("неверная длина", "assert is_valid('467') is False"),
    ],
    "convert": [
        ("смешанный регистр", "assert convert('BEEgeek') == 'beegeek'"),
        ("нижний регистр не меняем", "assert convert('abcdef') == 'abcdef'"),
        ("цифры сохраняются", "assert convert('ABCdef123') == 'abcdef123'"),
    ],
    "filter_anagrams": [
        ("обычные слова", "assert filter_anagrams('abba', ['aabb', 'abcd', 'bbaa', 'dada']) == ['aabb', 'bbaa']"),
        ("длинное слово", "assert filter_anagrams('tommarvoloriddle', ['iamlordvoldemort', 'iamdevolremort']) == ['iamlordvoldemort']"),
        ("нет совпадений", "assert filter_anagrams('abba', ['aaab', 'dbcd', 'bdaa', 'badb']) == []"),
    ],
    "index_of_nearest": [
        ("пустой список", "assert index_of_nearest([], 17) == -1"),
        ("ближайший элемент", "assert index_of_nearest([7, 13, 3, 5, 18], 0) == 2"),
        ("равное расстояние: левый", "assert index_of_nearest([7, 5, 4, 4, 3], 4) == 2"),
    ],
    "get_biggest": [
        ("однозначные числа", "assert get_biggest([1, 2, 3]) == 321"),
        ("разная длина", "assert get_biggest([61, 228, 9, 3, 11]) == 961322811"),
        ("одинаковый префикс", "assert get_biggest([62, 626]) == 62662"),
    ],
}


def validate_source(code: str) -> str | None:
    try:
        tree = ast.parse(code)
    except SyntaxError as exc:
        return f"SyntaxError: {exc}"
    blocked = {"os", "subprocess", "socket", "shutil", "pathlib", "ctypes"}
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for alias in node.names:
                if alias.name.split(".")[0] in blocked:
                    return f"Запрещённый импорт: {alias.name}"
        if isinstance(node, ast.ImportFrom) and (node.module or "").split(".")[0] in blocked:
            return f"Запрещённый импорт: {node.module}"
    return None


def execute(task_id: str, code: str) -> dict:
    if task_id not in CHECKS:
        return {"passed": False, "checks": [], "stdout": "", "stderr": "Неизвестное задание"}
    source_error = validate_source(code)
    if source_error:
        return {"passed": False, "checks": [], "stdout": "", "stderr": source_error}
    checks = "\n".join(f"print('CHECK:{name}')\n{assertion}" for name, assertion in CHECKS[task_id])
    program = code + "\n" + checks
    try:
        completed = subprocess.run([sys.executable, "-I", "-c", program], capture_output=True, text=True, timeout=3)
    except subprocess.TimeoutExpired:
        return {"passed": False, "checks": [], "stdout": "", "stderr": "Превышен лимит 3 секунды"}
    lines = completed.stdout.splitlines()
    passed_names = [line.removeprefix("CHECK:") for line in lines if line.startswith("CHECK:")]
    checks_result = [{"name": name, "passed": True, "message": f"{name}: PASS"} for name in passed_names]
    if completed.returncode:
        failed = CHECKS[task_id][len(checks_result)][0] if len(checks_result) < len(CHECKS[task_id]) else "неизвестная проверка"
        checks_result.append({"name": failed, "passed": False, "message": f"{failed}: FAIL — исправь код и повтори"})
    return {"passed": completed.returncode == 0, "checks": checks_result, "stdout": completed.stdout, "stderr": completed.stderr}


class Handler(BaseHTTPRequestHandler):
    def do_OPTIONS(self):
        self.send_response(204); self.send_header("Access-Control-Allow-Origin", "*"); self.send_header("Access-Control-Allow-Headers", "Content-Type"); self.end_headers()

    def do_POST(self):
        if self.path != "/run":
            self.send_error(404); return
        length = int(self.headers.get("Content-Length", "0"))
        payload = json.loads(self.rfile.read(length))
        result = execute(payload.get("task_id", ""), payload.get("code", ""))
        body = json.dumps(result, ensure_ascii=False).encode()
        self.send_response(200); self.send_header("Content-Type", "application/json; charset=utf-8"); self.send_header("Content-Length", str(len(body))); self.send_header("Access-Control-Allow-Origin", "*"); self.end_headers(); self.wfile.write(body)

    def log_message(self, format, *args):
        print(format % args)


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8765)
    args = parser.parse_args()
    print(f"Coding Lab runner: http://{args.host}:{args.port}")
    ThreadingHTTPServer((args.host, args.port), Handler).serve_forever()
