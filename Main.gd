"""
中国象棋主逻辑
"""
extends Node2D

const CELL_SIZE := 80
const PIECE_RADIUS := 30

# 棋盘 (9x10)
var board: Array = []
var selected_pos: Vector2i = Vector2i(-1, -1)
var turn := true  # true = 红方(AI), false = 黑方(玩家)
var game_over := false
var ai_thinking := false

# UI
@onready var pieces_container := $Pieces
@onready var status_label := $StatusLabel

# 棋子纹理（使用文字代替）
var piece_textures = {
    "红帅": "帅", "红仕": "仕", "红相": "相", "红马": "马",
    "红车": "车", "红炮": "炮", "红兵": "兵",
    "黑将": "将", "黑士": "士", "黑象": "象",
    "黑马": "馬", "黑車": "車", "黑炮": "炮", "黑卒": "卒"
}

func _ready():
    init_board()
    update_display()
    # AI先手
    make_ai_move()

func init_board():
    board.clear()
    for i in range(90):
        board.append(null)
    
    # 黑方
    board[0] = [Rules.PieceType.CHARIOT, false]   # 黑車
    board[1] = [Rules.PieceType.HORSE, false]      # 黑马
    board[2] = [Rules.PieceType.ELEPHANT, false]  # 黑象
    board[3] = [Rules.PieceType.ADVISOR, false]   # 黑士
    board[4] = [Rules.PieceType.KING, false]      # 黑将
    board[5] = [Rules.PieceType.ADVISOR, false]   # 黑士
    board[6] = [Rules.PieceType.ELEPHANT, false]  # 黑象
    board[7] = [Rules.PieceType.HORSE, false]      # 黑马
    board[8] = [Rules.PieceType.CHARIOT, false]   # 黑車
    
    board[9] = null
    board[10] = null
    board[11] = null
    board[12] = null
    board[13] = null
    board[14] = null
    board[15] = null
    board[16] = null
    board[17] = null
    
    board[18] = null
    board[19] = [Rules.PieceType.CANNON, false]    # 黑炮
    board[20] = null
    board[21] = null
    board[22] = null
    board[23] = null
    board[24] = null
    board[25] = null
    board[26] = [Rules.PieceType.CANNON, false]    # 黑炮
    board[27] = null
    
    board[36] = [Rules.PieceType.PAWN, false]     # 黑卒
    board[38] = [Rules.PieceType.PAWN, false]
    board[40] = [Rules.PieceType.PAWN, false]
    board[42] = [Rules.PieceType.PAWN, false]
    board[44] = [Rules.PieceType.PAWN, false]
    
    # 红方
    board[54] = [Rules.PieceType.PAWN, true]       # 红兵
    board[56] = [Rules.PieceType.PAWN, true]
    board[58] = [Rules.PieceType.PAWN, true]
    board[60] = [Rules.PieceType.PAWN, true]
    board[62] = [Rules.PieceType.PAWN, true]
    
    board[63] = null
    board[64] = [Rules.PieceType.CANNON, true]     # 红炮
    board[65] = null
    board[66] = null
    board[67] = null
    board[68] = null
    board[69] = null
    board[70] = [Rules.PieceType.CANNON, true]
    board[71] = null
    
    board[72] = null
    board[73] = null
    board[74] = null
    board[75] = null
    board[76] = null
    board[77] = null
    board[78] = null
    board[79] = null
    board[80] = null
    
    board[81] = [Rules.PieceType.CHARIOT, true]    # 红車
    board[82] = [Rules.PieceType.HORSE, true]       # 红马
    board[83] = [Rules.PieceType.ELEPHANT, true]   # 红相
    board[84] = [Rules.PieceType.ADVISOR, true]    # 红仕
    board[85] = [Rules.PieceType.KING, true]        # 红帅
    board[86] = [Rules.PieceType.ADVISOR, true]    # 红仕
    board[87] = [Rules.PieceType.ELEPHANT, true]   # 红相
    board[88] = [Rules.PieceType.HORSE, true]      # 红马
    board[89] = [Rules.PieceType.CHARIOT, true]    # 红車

func _draw():
    # 画棋盘
    draw_board()
    # 画棋子
    draw_pieces()

func draw_board():
    var offset = CELL_SIZE / 2
    
    # 背景
    draw_rect(Rect2(0, 0, 9 * CELL_SIZE, 10 * CELL_SIZE), Color(245, 222, 179))
    
    # 格子线
    for i in range(9):
        var x = i * CELL_SIZE + offset
        draw_line(Vector2(x, offset), Vector2(x, 9 * CELL_SIZE + offset), Color.BLACK, 2)
    
    for i in range(10):
        var y = i * CELL_SIZE + offset
        draw_line(Vector2(offset, y), Vector2(8 * CELL_SIZE + offset, y), Color.BLACK, 2)
    
    # 楚河汉界
    var font = ThemeDB.fallback_font
    draw_string(ThemeDB.fallback_font, Vector2(2.5 * CELL_SIZE, 4.5 * CELL_SIZE + 5), "楚  河  汉  界", HORIZONTAL_ALIGNMENT_CENTER, -1, 20)
    
    # 九宫斜线
    draw_line(Vector2(3 * CELL_SIZE + offset, 0 + offset), Vector2(5 * CELL_SIZE + offset, 2 * CELL_SIZE + offset), Color.BLACK, 2)
    draw_line(Vector2(5 * CELL_SIZE + offset, 0 + offset), Vector2(3 * CELL_SIZE + offset, 2 * CELL_SIZE + offset), Color.BLACK, 2)
    draw_line(Vector2(3 * CELL_SIZE + offset, 7 * CELL_SIZE + offset), Vector2(5 * CELL_SIZE + offset, 9 * CELL_SIZE + offset), Color.BLACK, 2)
    draw_line(Vector2(5 * CELL_SIZE + offset, 7 * CELL_SIZE + offset), Vector2(3 * CELL_SIZE + offset, 9 * CELL_SIZE + offset), Color.BLACK, 2)

func draw_pieces():
    var offset = CELL_SIZE / 2
    
    for i in range(board.size()):
        var piece = board[i]
        if piece == null:
            continue
        
        var x = i % 9
        var y = i / 9
        var pos = Vector2(x * CELL_SIZE + offset, y * CELL_SIZE + offset)
        
        var piece_type = piece[0]
        var is_red = piece[1]
        
        # 选中高亮
        if selected_pos.x == x and selected_pos.y == y:
            draw_circle(pos, PIECE_RADIUS + 5, Color(1, 1, 0, 0.5))
        
        # 棋子背景
        var color = Color(1, 0.8, 0.6) if is_red else Color(0.6, 0.6, 0.6)
        draw_circle(pos, PIECE_RADIUS, color)
        draw_arc(pos, PIECE_RADIUS, 0, TAU, 32, Color.BLACK, 3)
        
        # 棋子文字
        var text = get_piece_char(piece_type, is_red)
        var font_size = 24
        var text_color = Color.RED if is_red else Color.BLACK
        draw_string(ThemeDB.fallback_font, pos - Vector2(8, 8), text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, text_color)

func get_piece_char(piece_type: int, is_red: bool) -> String:
    match piece_type:
        Rules.PieceType.KING: return "帅" if is_red else "将"
        Rules.PieceType.ADVISOR: return "仕" if is_red else "士"
        Rules.PieceType.ELEPHANT: return "相" if is_red else "象"
        Rules.PieceType.HORSE: return "馬" if is_red else "馬"
        Rules.PieceType.CHARIOT: return "車" if is_red else "車"
        Rules.PieceType.CANNON: return "炮" if is_red else "炮"
        Rules.PieceType.PAWN: return "兵" if is_red else "卒"
    return "?"

func update_display():
    queue_redraw()
    update_status()

func update_status():
    if game_over:
        var result = Rules.is_game_over(board)
        if result == 1:
            status_label.text = "游戏结束：红方获胜！"
        elif result == 2:
            status_label.text = "游戏结束：黑方获胜！"
    else:
        if turn:
            status_label.text = "AI思考中..."
        else:
            status_label.text = "你的回合（黑方）"

func _input(event):
    if game_over or ai_thinking or turn:
        return
    
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        var x = int(event.position.x / CELL_SIZE)
        var y = int(event.position.y / CELL_SIZE)
        
        if x >= 0 and x < 9 and y >= 0 and y < 10:
            handle_click(x, y)

func handle_click(x: int, y: int):
    var clicked_piece = board[y * 9 + x]
    
    if selected_pos.x >= 0:
        # 已选中棋子，尝试移动
        var moves = Rules.get_legal_moves(board, selected_pos.x, selected_pos.y)
        var is_valid = false
        
        for m in moves:
            if m[0] == x and m[1] == y:
                is_valid = true
                break
        
        if is_valid:
            # 执行移动
            make_move(selected_pos.x, selected_pos.y, x, y)
            selected_pos = Vector2i(-1, -1)
        else:
            # 点击其他己方棋子
            if clicked_piece != null and clicked_piece[1] == false:
                selected_pos = Vector2i(x, y)
            else:
                selected_pos = Vector2i(-1, -1)
    else:
        # 选中棋子
        if clicked_piece != null and clicked_piece[1] == false:
            selected_pos = Vector2i(x, y)
    
    update_display()

func make_move(from_x: int, from_y: int, to_x: int, to_y: int):
    var piece = board[from_y * 9 + from_x]
    board[to_y * 9 + to_x] = piece
    board[from_y * 9 + from_x] = null
    
    # 切换回合
    turn = not turn
    
    # 检查游戏结束
    var result = Rules.is_game_over(board)
    if result != 0:
        game_over = true
        update_display()
        return
    
    # AI走棋
    make_ai_move()

func make_ai_move():
    if game_over:
        return
    
    ai_thinking = true
    status_label.text = "AI思考中..."
    
    # 异步执行AI
    await get_tree().create_timer(0.1).timeout
    
    var mcts = MCTS.new()
    var best_move = mcts.search(board, true)  # AI是红方
    
    ai_thinking = false
    
    if best_move.size() > 0:
        make_move(best_move[0], best_move[1], best_move[2], best_move[3])
    else:
        # AI无合法走法
        game_over = true
        status_label.text = "游戏结束：黑方获胜！"
