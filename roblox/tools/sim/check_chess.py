#!/usr/bin/env python3
"""Proves every Chess Park puzzle in RegionFun.server.luau with python-chess:
the position is legal with White to move, the answer is checkmate, and no wrong choice is checkmate.
Usage: python3 tools/sim/check_chess.py   (needs: pip install chess)"""
import re, sys
import chess

src = open("src/server/RegionFun.server.luau", encoding="utf-8").read()
start = src.index("local PUZZLES: { Puzzle } = {")
end = src.index("local pieceFolder", start)
block = src[start:end]
KIND = {"P": chess.PAWN, "N": chess.KNIGHT, "B": chess.BISHOP, "R": chess.ROOK, "Q": chess.QUEEN, "K": chess.KING}
WORD = {"pawn": chess.PAWN, "knight": chess.KNIGHT, "bishop": chess.BISHOP, "rook": chess.ROOK, "queen": chess.QUEEN, "king": chess.KING}
bad = 0
puzzles = re.split(r'\n\t\t\{\n\t\t\ttitle = ', block)[1:]
for n, pz in enumerate(puzzles, 1):
    board = chess.Board(None)
    board.turn = chess.WHITE
    for kind, white, at in re.findall(r'kind = "(\w)", white = (true|false), at = "(\w\d)"', pz):
        board.set_piece_at(chess.parse_square(at), chess.Piece(KIND[kind], white == "true"))
    board.castling_rights = 0
    answer = re.search(r'answer = "([^"]+)"', pz).group(1)
    wrong = re.findall(r'"([^"]+)"', re.search(r'wrong = \{([^}]*)\}', pz).group(1))

    def move_for(text):
        m = re.match(r"(\w+) (?:to|takes) ([a-h][1-8])$", text)
        if not m:
            return None
        ptype, to = WORD[m.group(1).lower()], chess.parse_square(m.group(2))
        moves = [mv for mv in board.legal_moves if mv.to_square == to and board.piece_type_at(mv.from_square) == ptype]
        return moves[0] if len(moves) == 1 else None

    problems = []
    if not board.is_valid():
        problems.append(f"position not legal: {board.status()!r}")
    mv = move_for(answer)
    if mv is None:
        problems.append(f"answer '{answer}' is not one legal move")
    else:
        board.push(mv)
        if not board.is_checkmate():
            problems.append(f"answer '{answer}' is not checkmate")
        board.pop()
    for w in wrong:
        wm = move_for(w)
        if wm is None:
            problems.append(f"wrong choice '{w}' is not one legal move")
            continue
        board.push(wm)
        if board.is_checkmate():
            problems.append(f"wrong choice '{w}' is ALSO checkmate")
        board.pop()
    title = pz.split('"')[1]
    print(f"puzzle {n}: {title}: " + ("OK" if not problems else "; ".join(problems)))
    bad += len(problems)
print(f"{len(puzzles)} chess puzzles, {bad} problems")
sys.exit(1 if bad or not puzzles else 0)
