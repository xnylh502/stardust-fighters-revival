"""Fast parser for extracted Lua config tables and lazybone protocol files."""

import re
from pathlib import Path
from typing import Any


class LuaTableParser:
    """Recursive-descent parser for Lua table literals used in CSV.tables.* files."""

    __slots__ = ("s", "n", "i")

    def __init__(self, text: str):
        self.s = text
        self.n = len(text)
        self.i = 0

    def skip_ws_and_comments(self) -> None:
        s, n = self.s, self.n
        i = self.i
        while i < n:
            c = s[i]
            if c in " \t\r\n":
                i += 1
            elif c == "-" and i + 1 < n and s[i + 1] == "-":
                if i + 3 < n and s[i + 2] == "[" and s[i + 3] == "[":
                    end = s.find("]]", i + 4)
                    i = n if end < 0 else end + 2
                else:
                    end = s.find("\n", i + 2)
                    i = n if end < 0 else end + 1
            else:
                break
        self.i = i

    def parse_value(self) -> Any:
        self.skip_ws_and_comments()
        if self.i >= self.n:
            return None
        c = self.s[self.i]
        if c == "{":
            return self.parse_table()
        if c == "'" or c == '"':
            return self.parse_string()
        if c == "[" and self.i + 1 < self.n and self.s[self.i + 1] == "[":
            return self.parse_long_string()
        if c in "-+0123456789.":
            return self.parse_number()
        # Identifier / boolean / nil
        start = self.i
        while self.i < self.n and (self.s[self.i].isalnum() or self.s[self.i] in "_."):
            self.i += 1
        tok = self.s[start:self.i]
        if tok == "true":
            return True
        if tok == "false":
            return False
        if tok == "nil":
            return None
        return tok

    def parse_string(self) -> str:
        s, n = self.s, self.n
        quote = s[self.i]
        i = self.i + 1
        out = []
        while i < n:
            c = s[i]
            if c == "\\":
                i += 1
                if i < n:
                    esc = s[i]
                    if esc == "n":
                        out.append("\n")
                    elif esc == "r":
                        out.append("\r")
                    elif esc == "t":
                        out.append("\t")
                    else:
                        out.append(esc)
                    i += 1
            elif c == quote:
                self.i = i + 1
                return "".join(out)
            else:
                out.append(c)
                i += 1
        self.i = i
        return "".join(out)

    def parse_long_string(self) -> str:
        end = self.s.find("]]", self.i + 2)
        if end < 0:
            res = self.s[self.i + 2:]
            self.i = self.n
            return res
        res = self.s[self.i + 2:end]
        self.i = end + 2
        return res

    def parse_number(self) -> int | float:
        s, n = self.s, self.n
        start = self.i
        if s[self.i] in "+-":
            self.i += 1
        if self.i + 1 < n and s[self.i] == "0" and s[self.i + 1] in "xX":
            self.i += 2
            while self.i < n and s[self.i] in "0123456789abcdefABCDEF":
                self.i += 1
            return int(s[start:self.i], 16)
        is_float = False
        while self.i < n and s[self.i].isdigit():
            self.i += 1
        if self.i < n and s[self.i] == ".":
            is_float = True
            self.i += 1
            while self.i < n and s[self.i].isdigit():
                self.i += 1
        if self.i < n and s[self.i] in "eE":
            is_float = True
            self.i += 1
            if self.i < n and s[self.i] in "+-":
                self.i += 1
            while self.i < n and s[self.i].isdigit():
                self.i += 1
        tok = s[start:self.i]
        return float(tok) if is_float else int(tok)

    def parse_table(self) -> Any:
        # Expect '{'
        self.i += 1
        arr: list[Any] = []
        dct: dict[Any, Any] = {}
        is_dict = False
        while True:
            self.skip_ws_and_comments()
            if self.i >= self.n:
                break
            if self.s[self.i] == "}":
                self.i += 1
                break
            if self.s[self.i] == "[":
                is_dict = True
                self.i += 1
                key = self.parse_value()
                self.skip_ws_and_comments()
                if self.i < self.n and self.s[self.i] == "]":
                    self.i += 1
                self.skip_ws_and_comments()
                if self.i < self.n and self.s[self.i] == "=":
                    self.i += 1
                val = self.parse_value()
                dct[key] = val
            else:
                # Check for ident = val
                save = self.i
                val = self.parse_value()
                self.skip_ws_and_comments()
                if self.i < self.n and self.s[self.i] == "=" and isinstance(val, str):
                    is_dict = True
                    self.i += 1
                    dct[val] = self.parse_value()
                else:
                    if is_dict:
                        dct[len(dct) + 1] = val
                    else:
                        arr.append(val)
            self.skip_ws_and_comments()
            if self.i < self.n and self.s[self.i] in ",;":
                self.i += 1
        if is_dict:
            if arr:
                for idx, v in enumerate(arr, 1):
                    dct.setdefault(idx, v)
            return dct
        return arr


_COL_RE = re.compile(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*curTable\[(\d+)\]", re.M)


def load_csv_lua_table(path: str | Path) -> dict[Any, dict[str, Any]]:
    """Load an extracted CSV.tables.* Lua file into {row_key: {col_name: value}}."""
    text = Path(path).read_text(encoding="utf-8", errors="ignore")
    # Locate start of CSV.tables.<name> = {
    m = re.search(r"CSV\.tables\.[A-Za-z0-9_]+\s*=\s*\{", text)
    if not m:
        return {}
    parser = LuaTableParser(text)
    parser.i = m.end() - 1
    raw_table = parser.parse_table()

    # Extract column names from attriTbl tail
    tail = text[parser.i:]
    cols = [(name, int(idx) - 1) for name, idx in _COL_RE.findall(tail)]

    if isinstance(raw_table, list):
        items = list(enumerate(raw_table, 1))
    elif isinstance(raw_table, dict):
        items = list(raw_table.items())
    else:
        return {}

    result: dict[Any, dict[str, Any]] = {}
    if cols:
        for k, row in items:
            if isinstance(row, list):
                row_len = len(row)
                obj = {name: (row[idx] if idx < row_len else None) for name, idx in cols}
                obj["_raw"] = row
                result[k] = obj
            elif isinstance(row, dict):
                result[k] = row
    else:
        for k, row in items:
            result[k] = row
    return result
