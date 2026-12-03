const canvas = document.getElementById("board");
const ctx = canvas.getContext("2d");
const scoreEl = document.getElementById("score");
const bestEl = document.getElementById("best");
const statusEl = document.getElementById("status");

const GRID = 20;
const TILES = canvas.width / GRID;
let snake, food, dx, dy, score, loop, started;
let best = Number(localStorage.getItem("snakeBest") || 0);
bestEl.textContent = best;

function init() {
  snake = [{ x: 10, y: 10 }];
  dx = 0;
  dy = 0;
  score = 0;
  started = false;
  scoreEl.textContent = score;
  statusEl.textContent = "Press any Arrow Key to start";
  placeFood();
  clearInterval(loop);
  loop = setInterval(tick, 110);
  draw();
}

function placeFood() {
  food = {
    x: Math.floor(Math.random() * TILES),
    y: Math.floor(Math.random() * TILES)
  };
}

function tick() {
  if (!started) return;
  const head = { x: snake[0].x + dx, y: snake[0].y + dy };

  if (
    head.x < 0 || head.x >= TILES ||
    head.y < 0 || head.y >= TILES ||
    snake.some(s => s.x === head.x && s.y === head.y)
  ) {
    clearInterval(loop);
    statusEl.textContent = "Game Over! Click Restart";
    return;
  }

  snake.unshift(head);
  if (head.x === food.x && head.y === food.y) {
    score += 10;
    scoreEl.textContent = score;
    if (score > best) {
      best = score;
      localStorage.setItem("snakeBest", best);
      bestEl.textContent = best;
    }
    placeFood();
  } else {
    snake.pop();
  }
  draw();
}

function draw() {
  ctx.fillStyle = "#0f172a";
  ctx.fillRect(0, 0, canvas.width, canvas.height);

  ctx.fillStyle = "#f43f5e";
  ctx.fillRect(food.x * GRID + 2, food.y * GRID + 2, GRID - 4, GRID - 4);

  snake.forEach((seg, i) => {
    ctx.fillStyle = i === 0 ? "#38bdf8" : "#0ea5e9";
    ctx.fillRect(seg.x * GRID + 1, seg.y * GRID + 1, GRID - 2, GRID - 2);
  });
}

document.addEventListener("keydown", e => {
  const dirs = {
    ArrowUp: [0, -1],
    ArrowDown:,
    ArrowLeft: [-1, 0],
    ArrowRight: [1, 0]
  };
  if (!(e.key in dirs)) return;
  e.preventDefault();
  const [nx, ny] = dirs[e.key];
  if (started && nx === -dx && ny === -dy) return;
  dx = nx;
  dy = ny;
  started = true;
  statusEl.textContent = "Playing...";
});

document.getElementById("restart").addEventListener("click", init);
init();
