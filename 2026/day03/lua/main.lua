-- board is 0-indexed (board[y][x]) to keep the same index math; board.len is its size

local function flat_box(board, x, y)
  if not board[y][x] then
    return 0
  end

  local boxes = 0
  local size = 1
  while x + size < board.len and y + size < board.len do
    if board[y + size][x] and board[y][x + size] and board[y + size][x + size] then
      boxes = boxes + 1
    end
    size = size + 1
  end
  return boxes
end

local function rotatable_box(board, x, y)
  if not board[y][x] then
    return 0
  end

  local boxes = 0
  local size = 2
  while y + size < board.len do
    for rot = 1, size - 1 do
      if x - rot >= 0
        and x + size - rot < board.len
        and board[y + size - rot][x - rot]
        and board[y + rot][x + size - rot]
        and board[y + size][x + size - 2 * rot]
      then
        boxes = boxes + 1
      end
    end
    size = size + 1
  end
  return boxes
end

local function part1(board)
  local boxes = 0
  for y = 0, board.len - 1 do
    for x = 0, board.len - 1 do
      boxes = boxes + flat_box(board, x, y)
    end
  end
  return boxes
end

local function part2(board)
  local boxes = 0
  for y = 0, board.len - 1 do
    for x = 0, board.len - 1 do
      boxes = boxes + flat_box(board, x, y) + rotatable_box(board, x, y)
    end
  end
  return boxes
end

local f = assert(io.open(arg[1]))
local inp = f:read("*a")
f:close()

local board = { len = 0 }
local cols = 0
for line in inp:gmatch("[^\n]+") do
  local row = {}
  for x = 1, #line do
    row[x - 1] = line:sub(x, x) == "#"
  end
  cols = #line
  board[board.len] = row
  board.len = board.len + 1
end
assert(board.len > 0 and board.len == cols)

print("Part 1: " .. part1(board))
print("Part 2: " .. part2(board))
