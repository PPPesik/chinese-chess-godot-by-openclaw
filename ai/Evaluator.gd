"""
局面评估器
评估当前局面的分数（红方为正，黑方为负）
"""
class_name Evaluator
extends RefCounted

# 评估局面
static func evaluate(board: Array, side_to_move: bool) -> float:
    var score := 0.0
    
    # 子力价值
    for i in range(board.size()):
        var piece = board[i]
        if piece != null:
            var piece_type = piece[0]
            var is_red = piece[1]
            var value = Rules.get_piece_value(piece_type)
            
            # 位置价值
            var x = i % 9
            var y = i / 9
            var pos_value = Rules.get_position_value(piece_type, x, y, is_red)
            
            var total = value + pos_value
            if is_red:
                score += total
            else:
                score -= total
    
    return score

# 快速评估（用于MCTS展开）
static func quick_evaluate(board: Array) -> float:
    return evaluate(board, true)

# 检查是否获胜
static func has_winner(board: Array) -> int:
    return Rules.is_game_over(board)
