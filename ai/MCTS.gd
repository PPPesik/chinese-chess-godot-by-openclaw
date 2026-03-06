"""
蒙特卡洛树搜索 (MCTS) AI
"""
class_name MCTS
extends RefCounted

const EXPLORATION := 1.414  # UCB1 探索参数
const SIMULATIONS := 10000  # 每步模拟次数

var board: Array
var side_to_move: bool  # true = 红方(AI), false = 黑方(玩家)

class Node:
    var move: Array  # [from_x, from_y, to_x, to_y]
    var parent: Node
    var children: Array = []
    var wins: float = 0.0
    var visits: float = 0.0
    var untried_moves: Array = []
    
    func _init(m: Array = [], p: Node = null):
        move = m
        parent = p
    
    func ucb1(total_visits: float) -> float:
        if visits == 0:
            return 1e9  # 未访问过的节点优先探索
        return wins / visits + EXPLORATION * sqrt(log(total_visits) / visits)

# 复制棋盘
static func copy_board(b: Array) -> Array:
    var new_board: Array = []
    for piece in b:
        if piece != null:
            new_board.append([piece[0], piece[1]])
        else:
            new_board.append(null)
    return new_board

# 执行走法
static func make_move(b: Array, move: Array, is_red: bool) -> Array:
    var new_board = copy_board(b)
    var from_x = move[0]
    var from_y = move[1]
    var to_x = move[2]
    var to_y = move[3]
    
    var piece = new_board[from_y * 9 + from_x]
    new_board[to_y * 9 + to_x] = piece
    new_board[from_y * 9 + from_x] = null
    
    return new_board

# 获取所有合法走法
static func get_all_moves(b: Array, is_red: bool) -> Array:
    var moves: Array = []
    for i in range(b.size()):
        var piece = b[i]
        if piece != null and piece[1] == is_red:
            var x = i % 9
            var y = i / 9
            var piece_moves = Rules.get_legal_moves(b, x, y)
            for m in piece_moves:
                moves.append([x, y, m[0], m[1]])
    return moves

# 选择最佳走法（UCB1）
static func select_child(node: Node) -> Node:
    var best_child: Node = null
    var best_ucb := -1e9
    
    for child in node.children:
        var ucb = child.ucb1(node.visits)
        if ucb > best_ucb:
            best_ucb = ucb
            best_child = child
    
    return best_child

# 展开
func expand(node: Node) -> Node:
    var move = node.untried_moves.pop_back()
    var new_board = make_move(board, move, side_to_move)
    
    var child = Node.new(move)
    child.parent = node
    
    # 获取新局面的走法（对方走）
    var opponent = not side_to_move
    child.untried_moves = get_all_moves(new_board, opponent)
    
    node.children.append(child)
    return child

# 模拟
func simulate(board_state: Array) -> float:
    var b = copy_board(board_state)
    var is_red = side_to_move  # 当前局面谁走棋
    
    var winner = Evaluator.has_winner(b)
    if winner == 1:
        return 1.0 if side_to_move else -1.0  # 红胜
    elif winner == 2:
        return -1.0 if side_to_move else 1.0  # 黑胜
    
    var sim_moves = 0
    var max_sim_moves = 200  # 限制模拟步数
    
    while sim_moves < max_sim_moves:
        winner = Evaluator.has_winner(b)
        if winner != 0:
            if winner == 1:
                return 1.0 if side_to_move else -1.0
            else:
                return -1.0 if side_to_move else 1.0
        
        var moves = get_all_moves(b, is_red)
        if moves.size() == 0:
            # 无合法走法，算输
            return -1.0 if is_red else 1.0
        
        # 随机走一步
        var move = moves[randi() % moves.size()]
        b = make_move(b, move, is_red)
        is_red = not is_red
        sim_moves += 1
    
    # 局面评估
    return Evaluator.quick_evaluate(b) / 1000.0

# 回溯
func backpropagate(node: Node, result: float):
    var n = node
    while n != null:
        n.visits += 1
        # 视角转换：每层视角不同
        var perspective = (n.parent == null) or (n.parent.parent == null)
        if perspective:
            n.wins += result
        else:
            n.wins -= result
        n = n.parent

# MCTS主循环
func search(b: Array, is_red: bool) -> Array:
    board = b
    side_to_move = is_red
    
    var root = Node.new()
    root.untried_moves = get_all_moves(board, side_to_move)
    
    for _ in range(SIMULATIONS):
        # 选择
        var node = root
        while node.untried_moves.size() == 0 and node.children.size() > 0:
            node = select_child(node)
        
        # 展开
        if node.untried_moves.size() > 0:
            node = expand(node)
        
        # 模拟
        var new_board = board
        if node.move.size() > 0:
            new_board = make_move(board, node.move, side_to_move)
        
        var result = simulate(new_board)
        
        # 回溯
        backpropagate(node, result)
    
    # 选择最佳走法（访问次数最多）
    var best_move: Array = []
    var best_visits := -1
    
    for child in root.children:
        if child.visits > best_visits:
            best_visits = child.visits
            best_move = child.move
    
    return best_move
