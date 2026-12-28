(() => {
  "use strict";

  const canvas = document.getElementById("game");
  const ctx = canvas.getContext("2d");
  const W = 540;
  const H = 400;
  const stage = canvas.parentElement;
  const actionButton = document.getElementById("game-action");
  const M = window.FrightFlightMechanics;
  const economy = window.RiddaroEconomy;
  const difficultySelect = document.getElementById("difficulty");

  function resizeCanvas() {
    const rect = stage.getBoundingClientRect();
    const pixelRatio = window.devicePixelRatio || 1;
    const width = Math.max(1, Math.round(rect.width * pixelRatio));
    const height = Math.max(1, Math.round(rect.height * pixelRatio));
    if (canvas.width !== width || canvas.height !== height) {
      canvas.width = width;
      canvas.height = height;
    }
    ctx.setTransform(canvas.width / W, 0, 0, canvas.height / H, 0, 0);
  }

  window.addEventListener("resize", resizeCanvas, { passive: true });
  resizeCanvas();

  const economyState = (() => {
    try {
      return {
        coins: Number(localStorage.getItem("riddaroCoins") || 0),
        gems: Number(localStorage.getItem("riddaroGems") || 0),
        streak: Number(localStorage.getItem("riddaroDailyStreak") || 0),
        lastRewardDate: localStorage.getItem("riddaroLastDailyReward"),
      };
    } catch {
      return { coins: 0, gems: 0, streak: 0, lastRewardDate: null };
    }
  })();

  const dailyReward = economy.claimDailyReward(economyState);
  if (dailyReward.claimed) {
    localStorage.setItem("riddaroCoins", String(economyState.coins));
    localStorage.setItem("riddaroGems", String(economyState.gems));
    localStorage.setItem("riddaroDailyStreak", String(economyState.streak));
    localStorage.setItem("riddaroLastDailyReward", economyState.lastRewardDate);
  }

  const keys = new Set();
  const state = {
    difficulty: difficultySelect?.value || "normal",
    reducedMotion: window.matchMedia("(prefers-reduced-motion: reduce)").matches,
    mode: "menu",
    score: 0,
    highScore: Number(localStorage.getItem("frightFlightHighScore") || 0),
    credits: Number(localStorage.getItem("frightFlightCredits") || 0),
    round: 1,
    kills: 0,
    targetKills: 6,
    time: 0,
    spawnTimer: 0,
    shake: 0,
    damageFlash: 0,
  };

  const player = {
    x: 170,
    y: 360,
    vx: 0,
    vy: 0,
    radius: 27,
    health: 100,
    nitro: 100,
    angle: 0,
    invulnerable: 0,
    mineCooldown: 0,
    missileCooldown: 0,
    cannonCooldown: 0,
    boostCooldown: 0,
    evasive: 0,
    shield: 0,
  };

  const enemies = [];
  const projectiles = [];
  const enemyProjectiles = [];
  const particles = [];
  const powerups = [];
  const assets = {
    player: new Image(),
    drone: new Image(),
    striker: new Image(),
    ace: new Image(),
  };
  assets.player.src = "assets/player-plane.svg";
  assets.drone.src = "assets/enemy-drone.svg";
  assets.striker.src = "assets/enemy-striker.svg";
  assets.ace.src = "assets/enemy-ace.svg";
  const clouds = Array.from({ length: 24 }, (_, i) => ({
    x: (i * 193) % W,
    y: 70 + ((i * 137) % 520),
    radius: 24 + (i % 5) * 12,
    speed: 8 + (i % 4) * 4,
  }));

  function clamp(value, min, max) {
    return Math.max(min, Math.min(max, value));
  }

  function distance(a, b) {
    return Math.hypot(a.x - b.x, a.y - b.y);
  }

  function reset() {
    state.difficulty = difficultySelect?.value || "normal";
    state.mode = "playing";
    state.score = 0;
    state.round = 1;
    state.kills = 0;
    state.targetKills = 6;
    state.time = 0;
    state.spawnTimer = 0.6;
    player.x = 170;
    player.y = 360;
    player.vx = 0;
    player.vy = 0;
    player.health = 100;
    player.nitro = 100;
    player.invulnerable = 0;
    player.shield = 0;
    player.mineCooldown = 0;
    player.missileCooldown = 0;
    player.cannonCooldown = 0;
    enemies.length = 0;
    projectiles.length = 0;
    enemyProjectiles.length = 0;
    particles.length = 0;
    powerups.length = 0;
  }

  function startOrRestart() {
    if (state.mode === "menu" || state.mode === "gameover") reset();
  }

  function spawnEnemy() {
    const difficulty = M.difficulties[state.difficulty];
    const roll = Math.random();
    const type = state.round >= 3 && roll > 0.72
      ? "ace"
      : state.round >= 2 && roll > 0.48
        ? "striker"
        : "drone";
    const enemy = {
      type,
      x: W + 70,
      y: 90 + Math.random() * (H - 180),
      vx: -(type === "striker" ? 150 : type === "ace" ? 115 : 95) * difficulty.speed - state.round * 8,
      vy: 0,
      radius: type === "ace" ? 34 : 28,
      health: Math.ceil((type === "ace" ? 3 : type === "striker" ? 2 : 1) * difficulty.health),
      phase: Math.random() * Math.PI * 2,
      fireCooldown: (1 + Math.random() * 2) * difficulty.fireRate,
      hitFlash: 0,
    };
    enemies.push(enemy);
  }

  function spawnPowerup(x, y) {
    if (Math.random() > 1 / 7) return;
    const kinds = M.powerUpTypes;
    const kindName = kinds[Math.floor(Math.random() * kinds.length)];
    const kind = kindName === "EnergyBonus"
      ? "repair"
      : kindName === "PointBonus"
        ? "credits"
        : kindName === "ShapeDistorter"
          ? "shield"
          : "nitro";
    powerups.push({
      x,
      y,
      vx: -55,
      kind,
      phase: Math.random() * 6,
    });
  }

  function burst(x, y, color, count = 12) {
    for (let i = 0; i < count; i++) {
      const angle = Math.random() * Math.PI * 2;
      const speed = 40 + Math.random() * 180;
      particles.push({
        x,
        y,
        vx: Math.cos(angle) * speed,
        vy: Math.sin(angle) * speed,
        life: 0.35 + Math.random() * 0.55,
        maxLife: 0.9,
        size: 2 + Math.random() * 5,
        color,
      });
    }
  }

  function addProjectile(type) {
    if (type === "mine" && player.mineCooldown <= 0) {
      projectiles.push({
        type,
        x: player.x - 22,
        y: player.y,
        vx: -110,
        vy: 20,
        radius: 12,
        life: 5,
        damage: 1,
      });
      player.mineCooldown = M.mineCooldownFrames / M.frameRate;
      burst(player.x - 20, player.y, "#b9f4ff", 4);
    }
    if (type === "missile" && player.missileCooldown <= 0) {
      projectiles.push({
        type,
        x: player.x + 34,
        y: player.y,
        vx: 520,
        vy: 0,
        radius: 8,
        life: 2.2,
        damage: 2,
      });
      player.missileCooldown = M.missileCooldownFrames / M.frameRate;
      burst(player.x + 30, player.y, "#ff9c69", 5);
    }
    if (type === "cannon" && player.cannonCooldown <= 0) {
      for (const offset of [-8, 0, 8]) {
        projectiles.push({
          type,
          x: player.x + 38,
          y: player.y + offset,
          vx: 720,
          vy: offset * 1.5,
          radius: 5,
          life: 1.4,
          damage: 1,
        });
      }
      player.cannonCooldown = M.cannonCooldownFrames / M.frameRate;
    }
  }

  function damagePlayer(amount) {
    if (player.invulnerable > 0 || player.evasive > 0 || player.shield > 0) return;
    player.health = clamp(player.health - amount, 0, 100);
    player.invulnerable = 0.75;
    state.damageFlash = 0.25;
    state.shake = 8;
    burst(player.x, player.y, "#ff6b64", 16);
    if (player.health <= 0) endGame();
  }

  function endGame() {
    state.mode = "gameover";
    state.highScore = Math.max(state.highScore, state.score);
    localStorage.setItem("frightFlightHighScore", String(state.highScore));
    localStorage.setItem("frightFlightCredits", String(state.credits));
  }

  function completeRound() {
    state.mode = "round";
    const reward = 80 + state.round * 35;
    state.credits += reward;
    localStorage.setItem("frightFlightCredits", String(state.credits));
  }

  function nextRound() {
    state.round += 1;
    state.kills = 0;
    state.targetKills = 5 + state.round * 2;
    state.mode = "playing";
    player.health = clamp(player.health + 35, 0, 100);
    player.nitro = 100;
    enemies.length = 0;
    enemyProjectiles.length = 0;
  }

  actionButton.addEventListener("click", () => {
    if (state.mode === "round") nextRound();
    else if (state.mode === "menu" || state.mode === "gameover") startOrRestart();
  });

  let spacePressedAt = 0;
  window.addEventListener("keydown", (event) => {
    if (event.code === "Enter") {
      event.preventDefault();
      if (state.mode === "menu" || state.mode === "gameover") reset();
      else if (state.mode === "round") nextRound();
    }
    if (event.code === "Space" && state.mode === "playing") {
      const now = performance.now();
      if (now - spacePressedAt < 280 && player.nitro > M.loopThreshold) {
        player.evasive = 0.55;
        player.nitro -= M.loopThreshold + 15;
        state.shake = 5;
        burst(player.x, player.y, "#72dcff", 18);
      }
      spacePressedAt = now;
    }
    if (["ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight", "KeyW", "KeyA", "KeyS", "KeyD", "KeyZ", "KeyX", "KeyC", "Space"].includes(event.code)) {
      event.preventEventDefault?.();
      event.preventDefault();
    }
    keys.add(event.code);
  });

  window.addEventListener("keyup", (event) => keys.delete(event.code));

  for (const button of document.querySelectorAll("[data-key]")) {
    const code = button.dataset.key;
    button.addEventListener("pointerdown", (event) => {
      event.preventDefault();
      button.setPointerCapture?.(event.pointerId);
      keys.add(code);
    });
    button.addEventListener("pointerup", () => keys.delete(code));
    button.addEventListener("pointercancel", () => keys.delete(code));
  }

  function updatePlayer(dt) {
    let ix = 0;
    let iy = 0;
    if (keys.has("ArrowLeft") || keys.has("KeyA")) ix -= 1;
    if (keys.has("ArrowRight") || keys.has("KeyD")) ix += 1;
    if (keys.has("ArrowUp") || keys.has("KeyW")) iy -= 1;
    if (keys.has("ArrowDown") || keys.has("KeyS")) iy += 1;
    const length = Math.hypot(ix, iy);
    if (length) {
      ix /= length;
      iy /= length;
    }

    const boosting = keys.has("Space") && player.nitro > 0;
    if (boosting) {
      player.nitro = clamp(player.nitro - M.nitroBoostCostPerFrame * M.frameRate * dt, 0, 100);
    } else {
      player.nitro = clamp(player.nitro + M.nitroPerFrame * M.frameRate * dt, 0, 100);
    }
    const speed = boosting ? 360 : 260;
    const acceleration = boosting ? 7.5 : 5.5;
    const targetVx = ix * speed;
    const targetVy = iy * speed;
    player.vx += (targetVx - player.vx) * Math.min(1, acceleration * dt);
    player.vy += (targetVy - player.vy) * Math.min(1, acceleration * dt);
    if (!length) {
      player.vx *= Math.pow(0.05, dt);
      player.vy *= Math.pow(0.05, dt);
    }
    player.x = clamp(player.x + player.vx * dt, 55, W - 55);
    player.y = clamp(player.y + player.vy * dt, 70, H - 70);
    player.angle += ((player.vy / speed) - player.angle) * Math.min(1, dt * 7);
    player.invulnerable = Math.max(0, player.invulnerable - dt);
    player.evasive = Math.max(0, player.evasive - dt);
    player.shield = Math.max(0, player.shield - dt);
    player.mineCooldown = Math.max(0, player.mineCooldown - dt);
    player.missileCooldown = Math.max(0, player.missileCooldown - dt);
    player.cannonCooldown = Math.max(0, player.cannonCooldown - dt);

    if (keys.has("KeyZ")) addProjectile("mine");
    if (keys.has("KeyX")) addProjectile("missile");
    if (keys.has("KeyC")) addProjectile("cannon");
  }

  function update(dt) {
    state.time += dt;
    state.shake = Math.max(0, state.shake - 30 * dt);
    state.damageFlash = Math.max(0, state.damageFlash - dt);

    for (const cloud of clouds) {
      cloud.x -= cloud.speed * dt;
      if (cloud.x < -100) cloud.x = W + 100;
    }

    for (let i = particles.length - 1; i >= 0; i--) {
      const p = particles[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vx *= Math.pow(0.08, dt);
      p.vy *= Math.pow(0.08, dt);
      p.life -= dt;
      if (p.life <= 0) particles.splice(i, 1);
    }

    if (state.mode !== "playing") return;
    updatePlayer(dt);
    state.spawnTimer -= dt;
    if (state.spawnTimer <= 0) {
      spawnEnemy();
      state.spawnTimer = Math.max(0.42, 1.25 - state.round * 0.08) * (0.75 + Math.random() * 0.6);
    }

    for (let i = projectiles.length - 1; i >= 0; i--) {
      const shot = projectiles[i];
      shot.x += shot.vx * dt;
      shot.y += shot.vy * dt;
      shot.life -= dt;
      if (shot.type === "mine") {
        shot.vy = 20 + Math.sin(state.time * 6 + i) * 15;
      }
      if (shot.type === "missile") {
        let nearest = null;
        let nearestDistance = Infinity;
        for (const enemy of enemies) {
          const d = distance(shot, enemy);
          if (d < nearestDistance) {
            nearest = enemy;
            nearestDistance = d;
          }
        }
        if (nearest) {
          const angle = Math.atan2(nearest.y - shot.y, nearest.x - shot.x);
          shot.vx += (Math.cos(angle) * 620 - shot.vx) * Math.min(1, 3.5 * dt);
          shot.vy += (Math.sin(angle) * 620 - shot.vy) * Math.min(1, 3.5 * dt);
        }
      }
      if (shot.x > W + 50 || shot.x < -50 || shot.life <= 0) projectiles.splice(i, 1);
    }

    for (let i = enemies.length - 1; i >= 0; i--) {
      const enemy = enemies[i];
      enemy.phase += dt * (enemy.type === "striker" ? 5 : 2.2);
      enemy.hitFlash = Math.max(0, enemy.hitFlash - dt);
      enemy.fireCooldown -= dt;
      enemy.x += enemy.vx * dt;
      if (enemy.type === "drone") {
        enemy.y += Math.sin(enemy.phase) * 72 * dt;
      } else if (enemy.type === "striker") {
        enemy.y += Math.sin(enemy.phase) * 125 * dt;
        enemy.vx -= 18 * dt;
      } else {
        enemy.y += Math.sin(enemy.phase * 0.7) * 95 * dt;
        enemy.vx += (-(95 + state.round * 8) - enemy.vx) * dt;
      }
      enemy.y = clamp(enemy.y, 90, H - 90);

      if (enemy.type === "ace" && enemy.fireCooldown <= 0) {
        const angle = Math.atan2(player.y - enemy.y, player.x - enemy.x);
        enemyProjectiles.push({
          x: enemy.x - 25,
          y: enemy.y,
          vx: Math.cos(angle) * 280,
          vy: Math.sin(angle) * 280,
          radius: 8,
        });
        enemy.fireCooldown = 1.35;
      } else if (enemy.type === "striker" && enemy.fireCooldown <= 0) {
        enemyProjectiles.push({
          x: enemy.x - 24,
          y: enemy.y,
          vx: -330,
          vy: 0,
          radius: 7,
        });
        enemy.fireCooldown = 1.9;
      }

      if (enemy.x < -70) {
        enemies.splice(i, 1);
        damagePlayer(enemy.type === "ace" ? 20 : 12);
        continue;
      }

      if (distance(player, enemy) < player.radius + enemy.radius) {
        enemies.splice(i, 1);
        damagePlayer(enemy.type === "ace" ? 24 : 18);
        burst(enemy.x, enemy.y, "#ffb14c", 18);
        continue;
      }

      for (let j = projectiles.length - 1; j >= 0; j--) {
        const shot = projectiles[j];
        if (distance(shot, enemy) < shot.radius + enemy.radius) {
          projectiles.splice(j, 1);
          enemy.health -= shot.damage;
          enemy.hitFlash = 0.12;
          burst(shot.x, shot.y, shot.type === "missile" ? "#ff9c69" : "#82eaff", 8);
          if (enemy.health <= 0) {
            enemies.splice(i, 1);
            state.kills += 1;
            state.score += (enemy.type === "ace" ? 350 : enemy.type === "striker" ? 220 : 150) * state.round;
            burst(enemy.x, enemy.y, "#ffcf70", 26);
            spawnPowerup(enemy.x, enemy.y);
            if (state.kills >= state.targetKills) completeRound();
          }
          break;
        }
      }
    }

    for (let i = enemyProjectiles.length - 1; i >= 0; i--) {
      const shot = enemyProjectiles[i];
      shot.x += shot.vx * dt;
      shot.y += shot.vy * dt;
      if (shot.x < -30 || shot.x > W + 30 || shot.y < -30 || shot.y > H + 30) {
        enemyProjectiles.splice(i, 1);
      } else if (distance(player, shot) < player.radius + shot.radius) {
        enemyProjectiles.splice(i, 1);
        damagePlayer(10);
      }
    }

    for (let i = powerups.length - 1; i >= 0; i--) {
      const item = powerups[i];
      item.x += item.vx * dt;
      item.phase += dt * 4;
      if (distance(player, item) < 38) {
        if (item.kind === "repair") player.health = clamp(player.health + 25, 0, 100);
        if (item.kind === "nitro") player.nitro = 100;
        if (item.kind === "credits") state.credits += 25;
        if (item.kind === "shield") player.shield = 6;
        burst(item.x, item.y, "#76f2d2", 12);
        powerups.splice(i, 1);
      } else if (item.x < -40) {
        powerups.splice(i, 1);
      }
    }
  }

  function drawBackground() {
    const gradient = ctx.createLinearGradient(0, 0, 0, H);
    gradient.addColorStop(0, "#2784a4");
    gradient.addColorStop(0.55, "#7bd5dd");
    gradient.addColorStop(1, "#e1cf78");
    ctx.fillStyle = gradient;
    ctx.fillRect(0, 0, W, H);

    ctx.fillStyle = "#173f5d";
    ctx.beginPath();
    ctx.moveTo(0, H);
    ctx.lineTo(0, 570);
    ctx.lineTo(180, 430);
    ctx.lineTo(330, 620);
    ctx.lineTo(520, 390);
    ctx.lineTo(720, 610);
    ctx.lineTo(900, 470);
    ctx.lineTo(W, 590);
    ctx.lineTo(W, H);
    ctx.closePath();
    ctx.fill();

    ctx.fillStyle = "#f4ffff50";
    for (const cloud of clouds) {
      ctx.beginPath();
      ctx.arc(cloud.x, cloud.y, cloud.radius, 0, Math.PI * 2);
      ctx.arc(cloud.x + cloud.radius * 0.8, cloud.y + 5, cloud.radius * 0.7, 0, Math.PI * 2);
      ctx.fill();
    }
  }

  function drawPlane(x, y, angle = 0, enemy = false, hit = false) {
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(angle);
    ctx.scale(enemy ? -1 : 1, 1);
    const enemyAsset = enemy === "ace"
      ? assets.ace
      : enemy === "striker"
        ? assets.striker
        : enemy === "drone"
          ? assets.drone
          : null;
    const asset = enemyAsset || (!enemy ? assets.player : null);
    if (asset?.complete && asset.naturalWidth > 0) {
      ctx.drawImage(asset, -52, -52, 104, 104);
      ctx.restore();
      return;
    }
    ctx.shadowColor = enemy ? "#ff6b3d" : "#6ee7ff";
    ctx.shadowBlur = hit ? 24 : 8;
    ctx.fillStyle = hit ? "#fff" : enemy ? "#bb5b46" : "#55b7cf";
    ctx.strokeStyle = enemy ? "#3e2435" : "#14384b";
    ctx.lineWidth = 4;

    ctx.beginPath();
    ctx.moveTo(42, 0);
    ctx.lineTo(12, -15);
    ctx.lineTo(-28, -18);
    ctx.lineTo(-42, -7);
    ctx.lineTo(-18, 0);
    ctx.lineTo(-42, 9);
    ctx.lineTo(-25, 20);
    ctx.lineTo(14, 14);
    ctx.closePath();
    ctx.fill();
    ctx.stroke();

    ctx.beginPath();
    ctx.moveTo(-2, -12);
    ctx.lineTo(-22, -42);
    ctx.lineTo(-4, -15);
    ctx.closePath();
    ctx.fill();
    ctx.stroke();

    ctx.beginPath();
    ctx.moveTo(-2, 12);
    ctx.lineTo(-22, 42);
    ctx.lineTo(-4, 15);
    ctx.closePath();
    ctx.fill();
    ctx.stroke();

    ctx.fillStyle = enemy ? "#ffd3aa" : "#dffcff";
    ctx.beginPath();
    ctx.ellipse(12, 0, 10, 8, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
  }

  function drawProjectile(shot, enemy = false) {
    ctx.save();
    ctx.translate(shot.x, shot.y);
    ctx.fillStyle = enemy ? "#ff9b58" : shot.type === "missile" ? "#ffcf70" : "#baf7ff";
    ctx.shadowColor = ctx.fillStyle;
    ctx.shadowBlur = 12;
    ctx.beginPath();
    if (enemy || shot.type === "mine") {
      ctx.arc(0, 0, shot.radius, 0, Math.PI * 2);
    } else {
      ctx.ellipse(0, 0, shot.radius * 2.2, shot.radius, 0, 0, Math.PI * 2);
    }
    ctx.fill();
    ctx.restore();
  }

  function drawPowerup(item) {
    const colors = {
      repair: "#74e28a",
      nitro: "#58d3ff",
      credits: "#ffd45a",
      shield: "#b69cff",
    };
    ctx.save();
    ctx.translate(item.x, item.y);
    ctx.rotate(item.phase);
    ctx.fillStyle = colors[item.kind];
    ctx.strokeStyle = "#ffffff";
    ctx.lineWidth = 3;
    ctx.beginPath();
    for (let i = 0; i < 6; i++) {
      const angle = i * Math.PI / 3;
      const px = Math.cos(angle) * 24;
      const py = Math.sin(angle) * 24;
      if (i === 0) ctx.moveTo(px, py);
      else ctx.lineTo(px, py);
    }
    ctx.closePath();
    ctx.fill();
    ctx.stroke();
    ctx.restore();
  }

  function drawHUD() {
    ctx.save();
    ctx.fillStyle = "#081822bd";
    ctx.strokeStyle = "#d7f7ff";
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.roundRect(18, 18, 280, 92, 14);
    ctx.fill();
    ctx.stroke();
    ctx.fillStyle = "#fff";
    ctx.font = "28px Impact, sans-serif";
    ctx.fillText(`ROUND ${state.round}`, 34, 48);
    ctx.font = "19px Impact, sans-serif";
    ctx.fillText(`${state.kills} / ${state.targetKills} intercepted`, 34, 78);
    ctx.fillText(`${state.credits} credits`, 34, 103);
    ctx.fillText(`${economyState.coins} Coins  •  ${economyState.gems} Gems`, 34, 124);

    ctx.fillStyle = "#081822bd";
    ctx.beginPath();
    ctx.roundRect(W - 306, 18, 288, 92, 14);
    ctx.fill();
    ctx.stroke();
    ctx.fillStyle = "#fff";
    ctx.font = "18px Impact, sans-serif";
    ctx.fillText("HULL", W - 290, 45);
    ctx.fillText("NITRO", W - 290, 78);
    ctx.fillStyle = "#4e7e82";
    ctx.fillRect(W - 220, 30, 180, 18);
    ctx.fillRect(W - 220, 63, 180, 18);
    ctx.fillStyle = player.health > 35 ? "#66dd9b" : "#ff7b67";
    ctx.fillRect(W - 220, 30, 180 * player.health / 100, 18);
    ctx.fillStyle = "#55d7ff";
    ctx.fillRect(W - 220, 63, 180 * player.nitro / 100, 18);

    ctx.fillStyle = "#081822cc";
    ctx.fillRect(W / 2 - 110, 24, 220, 46);
    ctx.fillStyle = "#fff";
    ctx.font = "24px Impact, sans-serif";
    ctx.textAlign = "center";
    ctx.fillText(`SCORE ${state.score}`, W / 2, 55);
    ctx.restore();
  }

  function drawOverlay(title, subtitle) {
    ctx.fillStyle = "#071423c9";
    ctx.fillRect(0, 0, W, H);
    ctx.textAlign = "center";
    ctx.fillStyle = "#fff";
    ctx.shadowColor = "#0b1a2d";
    ctx.shadowBlur = 12;
    ctx.font = "82px Impact, sans-serif";
    ctx.fillText(title, W / 2, H / 2 - 75);
    ctx.shadowBlur = 0;
    ctx.font = "28px Impact, sans-serif";
    ctx.fillStyle = "#bfeaff";
    ctx.fillText(subtitle, W / 2, H / 2 - 20);
  }

  function drawMenu() {
    drawBackground();
    ctx.save();
    ctx.textAlign = "center";
    ctx.fillStyle = "#fff";
    ctx.shadowColor = "#061622";
    ctx.shadowBlur = 18;
    ctx.font = "78px Impact, sans-serif";
    ctx.fillText("DUELWING", W / 2, 135, W - 40);
    ctx.shadowBlur = 0;
    ctx.fillStyle = "#0b2c3ab0";
    ctx.beginPath();
    ctx.roundRect(18, 154, W - 36, 126, 18);
    ctx.fill();
    ctx.font = "24px Impact, sans-serif";
    ctx.fillStyle = "#cff5ff";
    ctx.fillText(`${M.pilots.player} • ORIGINAL RIDDARO FLIGHT`, W / 2, 178, W - 32);
    ctx.font = "20px Impact, sans-serif";
    ctx.fillText("MOVE  •  ARROWS / WASD", W / 2, 232, W - 32);
    ctx.fillText("FIRE  •  Z / X / C     NITRO  •  SPACE", W / 2, 264, W - 32);
    if (dailyReward.claimed) {
      ctx.fillStyle = "#ffd45a";
      ctx.font = "16px Impact, sans-serif";
      ctx.fillText(
        `DAILY REWARD: +${dailyReward.coins} Coins${dailyReward.gems ? ` • +${dailyReward.gems} Gems` : ""}`,
        W / 2,
        298,
        W - 32,
      );
    }
    ctx.restore();
  }

  function render() {
    ctx.save();
    if (state.shake > 0 && !state.reducedMotion) {
      ctx.translate((Math.random() - 0.5) * state.shake, (Math.random() - 0.5) * state.shake);
    }
    drawBackground();
    if (state.mode === "menu") {
      drawMenu();
      ctx.restore();
      return;
    }

    for (const item of powerups) drawPowerup(item);
    for (const shot of enemyProjectiles) drawProjectile(shot, true);
    for (const shot of projectiles) drawProjectile(shot, false);
    for (const enemy of enemies) {
      drawPlane(enemy.x, enemy.y, Math.sin(enemy.phase) * 0.12, enemy.type, enemy.hitFlash > 0);
      const pilotName = enemy.type === "ace"
        ? M.pilots.heavy
        : enemy.type === "striker"
          ? M.pilots.striker
          : M.pilots.balanced;
      ctx.save();
      ctx.fillStyle = "#08202dcc";
      ctx.font = "10px Impact, sans-serif";
      ctx.textAlign = "center";
      ctx.fillText(pilotName.toUpperCase(), enemy.x, enemy.y - 40);
      ctx.restore();
    }
    if (state.mode !== "gameover" && !(player.invulnerable > 0 && Math.floor(player.invulnerable * 12) % 2 === 0)) {
      drawPlane(player.x, player.y, player.angle);
    }

    for (const p of particles) {
      ctx.globalAlpha = clamp(p.life / p.maxLife, 0, 1);
      ctx.fillStyle = p.color;
      ctx.beginPath();
      ctx.arc(p.x, p.y, p.size, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.globalAlpha = 1;
    drawHUD();

    if (state.damageFlash > 0) {
      ctx.fillStyle = `rgba(255, 70, 60, ${state.reducedMotion ? 0.08 : state.damageFlash})`;
      ctx.fillRect(0, 0, W, H);
    }
    if (state.mode === "round") {
      drawOverlay("ROUND CLEAR", `Reward: ${80 + state.round * 35} credits`);
    } else if (state.mode === "gameover") {
      drawOverlay("FLIGHT ENDED", `Score ${state.score} • High ${state.highScore}`);
    }
    ctx.restore();
  }

  let previous = performance.now();
  let displayedMode;

  function syncActionButton() {
    if (displayedMode === state.mode) return;
    displayedMode = state.mode;
    actionButton.hidden = state.mode === "playing";
    actionButton.textContent = state.mode === "round"
      ? "Next round · Enter"
      : state.mode === "gameover"
        ? "Fly again · Enter"
        : "Start flight · Enter";
  }

  function frame(now) {
    const dt = Math.min(0.033, (now - previous) / 1000);
    previous = now;
    update(dt);
    syncActionButton();
    render();
    requestAnimationFrame(frame);
  }
  requestAnimationFrame(frame);
})();
