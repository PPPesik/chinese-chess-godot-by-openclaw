## 中国象棋规则

### 棋子类型与价值
- 帅/将: 10000
- 仕/士: 20
- 相/象: 20
- 车: 100
- 马: 40
- 炮: 45
- 兵/卒: 10

### 走法规则
"""

class_name Rules
extends RefCounted

# 棋子类型
enum PieceType {
    KING,   # 帅/将
    ADVISOR, # 仕/士
    ELEPHANT, # 相/象
    HORSE,  # 马
    CHARIOT, # 车
    CANNON, # 炮
    PAWN    # 兵/卒
}

# 红方(0) / 黑方(1)
enum Side { RED, BLACK }

# 棋子: [类型, 是否红方]
# 红方: 帅仕相马车炮兵
# 黑方: 将士象马車炮卒

static func get_piece_value(piece_type: int) -> int:
    match piece_type:
        PieceType.KING: return 10000
        PieceType.ADVISOR: return 20
        PieceType.ELEPHANT: return 20
        PieceType.CHARIOT: return 100
        PieceType.HORSE: return 40
        PieceType.CANNON: return 45
        PieceType.PAWN: return 10
    return 0

# 位置价值表（红方视角)
static func get_position_value(piece_type: int, x: int, y: int, is_red: bool) -> int:
    var v := 0
    
    if not is_red:
        y = 9 - y  # 翻转坐标
    
    match piece_type:
        PieceType.KING:
            v = [0, -3, -6, -9, -12, -9, -6, -3, 0,
                 3,  6,  9, 12,  9,  6,  3, 0][y * 9 + x]
        PieceType.ADVISOR:
            v = [0, 0, -3, 0, 0, 0, -3, 0, 0,
                 0,  0,  0,  0,  0,  0,  0, 0, 0,
                 0,  0,  0,  0,  0,  0,  0, 0, 0,
                -3,  0,  0,  0,  6,  0,  0, 0,-3][y * 9 + x]
        PieceType.ELEPHANT:
            v = [0, 0, -14,-6, -10, -6,-14, 0, 0,
                 0, -8,  0,  0,  0,  0,  0, -8, 0,
                 0,  0,  0,  0,  0,  0,  0,  0, 0,
                 0,  0,  0,  0,  0,  0,  0,  0, 0,
                -6,  0,  6,  0, 10,  0,  6,  0, -6,
                 0,  0,  0,  0,  0,  0,  0,  0, 0,
                 0, -6,  0,  6,  0,  6,  0, -6, 0,
                 0,  0, -6,  0,  0,  0, -6,  0, 0][y * 9 + x]
        PieceType.HORSE:
            v = [0, -8,  0,  0,  0,  0,  0, -8, 0,
                 0,  0,  0,  0,  0,  0,  0,  0, 0,
                 0,  0,  4,  6,  8,  6,  4,  0, 0,
                 0,  4, -2,  8,  8,  8, -2,  4, 0,
                 0,  2,  8, 12, 16, 12,  8,  2, 0,
                 0,  4,  2, 14, 14, 14,  2,  4, 0,
                 0,  2, 12, 14, 16, 14, 12,  2, 0,
                 0,  4,  8, 16, 24, 16,  8,  4, 0,
                 0,  2,  8, 14, 14, 14,  8,  2, 0][y * 9 + x]
        PieceType.CHARIOT:
            v = [14, 14, 12, 18, 16, 18, 12, 14, 14,
                 16, 20, 18, 24, 26, 24, 18, 20, 16,
                 12, 14, 12, 18, 18, 18, 12, 14, 12,
                 12, 16, 14, 20, 22, 20, 14, 16, 12,
                 12, 14, 12, 18, 18, 18, 12, 14, 12,
                 14, 16, 14, 20, 22, 20, 14, 16, 14,
                 14, 14, 12, 18, 18, 18, 12, 14, 14,
                 14, 16, 14, 20, 22, 20, 14, 16, 14,
                 14, 14, 12, 18, 18, 18, 12, 14, 14][y * 9 + x]
        PieceType.CANNON:
            v = [0,  2,  6,  4,  0,  4,  6,  2,  0,
                 0,  4,  2,  6,  6,  6,  2,  4,  0,
                 4,  0,  4,  2,  8,  2,  4,  0,  4,
                 2,  6,  2,  0,  4,  0,  2,  6,  2,
                 4,  0,  8,  4, 10,  4,  8,  0,  4,
                 2,  6,  2,  0,  4,  0,  2,  6, 2,
                 4,  0,  4,  2,  8,  2,  4,  0, 4,
                 2,  4,  2,  6,  6,  6,  2,  4, 2,
                 0,  2,  4,  0,  0,  0,  4,  2, 0][y * 9 + x]
        PieceType.PAWN:
            v = [0,  0,  0,  0,  0,  0,  0,  0,  0,
                 0,  0,  0,  0,  0,  0,  0,  0, 0,
                 0,  0,  0,  0,  0,  0,  0,  0, 0,
                 0,  0,  0, -4, -8, -4,  0,  0, 0,
                 0,  2,  4,  4,  6,  4,  4,  2, 0,
                 4,  4,  6,  8, 10,  8,  6,  4, 4,
                 6,  8, 10, 14, 16, 14, 10,  8, 6,
                 8, 12, 16, 20, 24, 20, 16, 12, 8,
                 10,14, 20, 26, 32, 26, 20, 14,10][y * 9 + x]
    
    return v if is_red else -v

# 检查坐标是否在棋盘内
static func is_on_board(x: int, y: int) -> bool:
    return x >= 0 and x < 9 and y >= 0 and y < 10

# 检查是否在九宫内
static func is_in_palace(x: int, y: int, is_red: bool) -> bool:
    if is_red:
        return x >= 3 and x <= 5 and y >= 7 and y <= 9
    else:
        return x >= 3 and x <= 5 and y >= 0 and y <= 2

# 检查是否过河
static func is_across_river(y: int, is_red: bool) -> bool:
    if is_red:
        return y < 5
    else:
        return y > 4

# 获取合法走法
static func get_legal_moves(board: Array, x: int, y: int) -> Array:
    # board: 9x10 数组, 每个元素是 [type, is_red] 或 null
    var piece = board[y * 9 + x]
    if piece == null:
        return []
    
    var piece_type = piece[0]
    var is_red = piece[1]
    var moves: Array = []
    
    match piece_type:
        PieceType.KING:
            var dirs = [[0, 1], [0, -1], [1, 0], [-1, 0]]
            for d in dirs:
                var nx = x + d[0]
                var ny = y + d[1]
                if is_on_board(nx, ny) and is_in_palace(nx, ny, is_red):
                    var target = board[ny * 9 + nx]
                    if target == null or target[1] != is_red:
                        moves.append([nx, ny])
        
        PieceType.ADVISOR:
            var dirs = [[1, 1], [1, -1], [-1, 1], [-1, -1]]
            for d in dirs:
                var nx = x + d[0]
                var ny = y + d[1]
                if is_on_board(nx, ny) and is_in_palace(nx, ny, is_red):
                    var target = board[ny * 9 + nx]
                    if target == null or target[1] != is_red:
                        moves.append([nx, ny])
        
        PieceType.ELEPHANT:
            var dirs = [[2, 2], [2, -2], [-2, 2], [-2, -2]]
            var blocks = [[1, 1], [1, -1], [-1, 1], [-1, -1]]
            for i in range(dirs.size()):
                var nx = x + dirs[i][0]
                var ny = y + dirs[i][1]
                var bx = x + blocks[i][0]
                var by = y + blocks[i][1]
                if is_on_board(nx, ny) and not is_across_river(ny, is_red):
                    if board[by * 9 + bx] == null:
                        var target = board[ny * 9 + nx]
                        if target == null or target[1] != is_red:
                            moves.append([nx, ny])
        
        PieceType.HORSE:
            var jumps = [[2, 1, 1, 0], [2, -1, 1, 0], [-2, 1, -1, 0], [-2, -1, -1, 0],
                        [1, 2, 0, 1], [1, -2, 0, -1], [-1, 2, 0, 1], [-1, -2, 0, -1]]
            for j in jumps:
                var nx = x + j[0]
                var ny = y + j[1]
                var bx = x + j[2]
                var by = y + j[3]
                if is_on_board(nx, ny):
                    if board[by * 9 + bx] == null:
                        var target = board[ny * 9 + nx]
                        if target == null or target[1] != is_red:
                            moves.append([nx, ny])
        
        PieceType.CHARIOT:
            var dirs = [[0, 1], [0, -1], [1, 0], [-1, 0]]
            for d in dirs:
                var nx = x + d[0]
                var ny = y + d[1]
                while is_on_board(nx, ny):
                    var target = board[ny * 9 + nx]
                    if target == null:
                        moves.append([nx, ny])
                    else:
                        if target[1] != is_red:
                            moves.append([nx, ny])
                        break
                    nx += d[0]
                    ny += d[1]
        
        PieceType.CANNON:
            var dirs = [[0, 1], [0, -1], [1, 0], [-1, 0]]
            for d in dirs:
                var nx = x + d[0]
                var ny = y + d[1]
                var jumped = false
                while is_on_board(nx, ny):
                    var target = board[ny * 9 + nx]
                    if not jumped:
                        if target == null:
                            moves.append([nx, ny])
                        else:
                            jumped = true
                    else:
                        if target != null:
                            if target[1] != is_red:
                                moves.append([nx, ny])
                            break
                    nx += d[0]
                    ny += d[1]
        
        PieceType.PAWN:
            var forward = -1 if is_red else 1
            # 前进
            var ny = y + forward
            if is_on_board(x, ny):
                var target = board[ny * 9 + x]
                if target == null or target[1] != is_red:
                    moves.append([x, ny])
            # 过河后可以横走
            if is_across_river(y, is_red):
                for dx in [-1, 1]:
                    nx = x + dx
                    if is_on_board(nx, y):
                        var target = board[y * 9 + nx]
                        if target == null or target[1] != is_red:
                            moves.append([nx, y])
    
    return moves

# 检查是否被将军
static func is_in_check(board: Array, is_red: bool) -> bool:
    # 找到将的位置
    var king_pos = [-1, -1]
    for i in range(board.size()):
        var piece = board[i]
        if piece != null and piece[0] == PieceType.KING and piece[1] == is_red:
            king_pos = [i % 9, i / 9]
            break
    
    if king_pos[0] < 0:
        return false
    
    # 检查是否被对方棋子攻击
    var opponent = not is_red
    for i in range(board.size()):
        var piece = board[i]
        if piece != null and piece[1] == opponent:
            var px = i % 9
            var py = i / 9
            var moves = get_legal_moves(board, px, py)
            for m in moves:
                if m[0] == king_pos[0] and m[1] == king_pos[1]:
                    return true
    
    return false

# 检查游戏是否结束
static func is_game_over(board: Array) -> int:
    # 0: 未结束, 1: 红胜, 2: 黑胜
    var red_king = false
    var black_king = false
    
    for i in range(board.size()):
        var piece = board[i]
        if piece != null:
            if piece[0] == PieceType.KING:
                if piece[1]:
                    black_king = true
                else:
                    red_king = true
    
    if not red_king:
        return 2  # 黑胜
    if not black_king:
        return 1  # 红胜
    
    return 0
