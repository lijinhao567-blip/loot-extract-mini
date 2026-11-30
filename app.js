const STORAGE_KEY = "loot-extract-mini_saves_v1";
const MAX_SAVES = 6;

const maps = [
  {
    id: "dam",
    name: "黄河地下陵寝",
    description: "入门摸金地图，资源与风险较为平衡。",
    modes: ["普通", "机密"],
    color: "linear-gradient(135deg, #285f67, #4db7aa)",
  },
  {
    id: "valley",
    name: "楼兰遗址",
    description: "中距离交锋频繁，适合寻找高流动性资源点。",
    modes: ["普通", "机密"],
    color: "linear-gradient(135deg, #35583c, #7ecb65)",
  },
  {
    id: "base",
    name: "秦岭地宫",
    description: "高价值区域密集，路线复杂，适合高风险行动。",
    modes: ["机密", "绝密"],
    color: "linear-gradient(135deg, #4d405f, #b286ff)",
  },
  {
    id: "xiyu",
    name: "西域古城",
    description: "后期地图，战斗节奏激烈，撤离判断要求更高。",
    modes: ["机密", "绝密"],
    color: "linear-gradient(135deg, #6a432e, #ff9d5c)",
  },
  {
    id: "coming-soon",
    name: "其他地图敬请期待...",
    description: "更多战区仍在侦察与开发中，后续版本开放。",
    modes: [],
    color: "linear-gradient(135deg, #263845, #496575)",
  },
];

const state = {
  saves: [],
  currentSaveId: null,
  selectedMapId: maps[0].id,
  selectedMode: maps[0].modes[0],
};

const startScreen = document.querySelector("#start-screen");
const mainScreen = document.querySelector("#main-screen");
const saveModal = document.querySelector("#save-modal");
const saveModalTitle = document.querySelector("#save-modal-title");
const saveList = document.querySelector("#save-list");
const toast = document.querySelector("#toast");
const mapWheel = document.querySelector("#map-wheel");
const modeChips = document.querySelector("#mode-chips");
const selectedMapName = document.querySelector("#selected-map-name");
const selectedMapDesc = document.querySelector("#selected-map-desc");
const playerName = document.querySelector("#player-name");
const playerLevel = document.querySelector("#player-level");
const playerId = document.querySelector("#player-id");

function loadSaves() {
  const raw = localStorage.getItem(STORAGE_KEY);

  if (!raw) {
    state.saves = [];
    return;
  }

  try {
    const parsed = JSON.parse(raw);
    state.saves = Array.isArray(parsed) ? parsed.slice(0, MAX_SAVES) : [];
  } catch (error) {
    state.saves = [];
  }
}

function persistSaves() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(state.saves));
}

function showToast(message) {
  toast.textContent = message;
  toast.classList.remove("hidden");
  clearTimeout(showToast.timer);
  showToast.timer = window.setTimeout(() => {
    toast.classList.add("hidden");
  }, 2200);
}

function setScreen(screenName) {
  startScreen.classList.toggle("active", screenName === "start");
  mainScreen.classList.toggle("active", screenName === "main");
}

function openSaveModal(mode) {
  saveModal.dataset.mode = mode;
  saveModalTitle.textContent = mode === "load" ? "读取存档" : "管理存档";
  renderSaveList();
  saveModal.classList.remove("hidden");
  saveModal.setAttribute("aria-hidden", "false");
}

function closeSaveModal() {
  saveModal.classList.add("hidden");
  saveModal.setAttribute("aria-hidden", "true");
}

function generatePlayerId() {
  return `SZ-${Math.random().toString(36).slice(2, 8).toUpperCase()}`;
}

function createNewSave() {
  loadSaves();

  if (state.saves.length >= MAX_SAVES) {
    openSaveModal("manage");
    showToast("存档已满，请先删除一个旧存档");
    return;
  }

  const saveNumber = state.saves.length + 1;
  const newSave = {
    id: `save_${Date.now()}`,
    playerName: `行动者 ${saveNumber}`,
    level: 1,
    playerId: generatePlayerId(),
    createdAt: new Date().toLocaleString("zh-CN", { hour12: false }),
  };

  state.saves.unshift(newSave);
  state.saves = state.saves.slice(0, MAX_SAVES);
  persistSaves();
  enterGame(newSave.id);
  showToast("新游戏已创建");
}

function deleteSave(saveId) {
  state.saves = state.saves.filter((save) => save.id !== saveId);
  persistSaves();
  renderSaveList();
  showToast("存档已删除");
}

function enterGame(saveId) {
  loadSaves();
  const save = state.saves.find((item) => item.id === saveId);

  if (!save) {
    showToast("存档不存在");
    return;
  }

  state.currentSaveId = save.id;
  playerName.textContent = save.playerName;
  playerLevel.textContent = save.level;
  playerId.textContent = save.playerId;
  setScreen("main");
  closeSaveModal();
}

function renderSaveList() {
  loadSaves();

  if (!state.saves.length) {
    saveList.innerHTML = '<p class="modal-tip">当前没有存档，先创建一个新游戏吧。</p>';
    return;
  }

  saveList.innerHTML = state.saves
    .map(
      (save) => `
        <div class="save-row">
          <button class="save-slot-btn" type="button" data-load-save="${save.id}">
            <strong>${save.playerName}</strong>
            <span>等级 ${save.level} · ${save.playerId} · 创建于 ${save.createdAt}</span>
          </button>
          <button class="save-delete-btn" type="button" data-delete-save="${save.id}">
            删除
          </button>
        </div>
      `
    )
    .join("");
}

function getSelectedMap() {
  return maps.find((map) => map.id === state.selectedMapId) ?? maps[0];
}

function selectMap(mapId) {
  state.selectedMapId = mapId;
  const selectedMap = getSelectedMap();
  state.selectedMode = selectedMap.modes[0] ?? null;
  renderMapWheel();
  renderModeChips();
  selectedMapName.textContent = selectedMap.name;
  selectedMapDesc.textContent = selectedMap.description;
}

function renderMapWheel() {
  const segmentAngle = 360 / maps.length;
  const radius = 38;

  mapWheel.innerHTML = maps
    .map((map, index) => {
      const angle = segmentAngle * index - 90;
      const isActive = map.id === state.selectedMapId;
      const radians = (angle * Math.PI) / 180;
      const x = 50 + radius * Math.cos(radians);
      const y = 50 + radius * Math.sin(radians);

      return `
        <div
          class="wheel-marker ${isActive ? "active" : ""}"
          style="left: ${x}%; top: ${y}%;"
        >
          <button type="button" data-map-id="${map.id}" style="background: ${map.color};">
            ${map.name}
          </button>
        </div>
      `;
    })
    .join("");
}

function renderModeChips() {
  const selectedMap = getSelectedMap();

  if (!selectedMap.modes.length) {
    modeChips.innerHTML =
      '<button type="button" class="mode-chip" data-dev-placeholder="true">暂未开放</button>';
    return;
  }

  modeChips.innerHTML = selectedMap.modes
    .map(
      (mode) => `
        <button
          type="button"
          class="mode-chip ${mode === state.selectedMode ? "active" : ""}"
          data-mode="${mode}"
        >
          ${mode}
        </button>
      `
    )
    .join("");
}

function startRaid() {
  const selectedMap = getSelectedMap();

  if (!selectedMap.modes.length) {
    showToast("该地图暂未开放");
    return;
  }

  if (!state.selectedMode) {
    showToast("请先选择模式");
    return;
  }

  showToast(`准备进入 ${selectedMap.name} - ${state.selectedMode}，战局功能暂未开发`);
}

document.querySelector("#new-game-btn").addEventListener("click", createNewSave);

document.querySelector("#load-game-btn").addEventListener("click", () => {
  openSaveModal("load");
});

document.querySelector("#start-settings-btn").addEventListener("click", () => {
  showToast("设置功能暂未开发");
});

document.querySelector("#close-save-modal-btn").addEventListener("click", closeSaveModal);

document.querySelector("#quit-game-btn").addEventListener("click", () => {
  state.currentSaveId = null;
  setScreen("start");
  showToast("已退出到开机页面");
});

document.querySelector("#start-raid-btn").addEventListener("click", startRaid);

document.querySelector(".bottom-nav").addEventListener("click", (event) => {
  const button = event.target.closest("[data-dev-only]");

  if (!button) {
    return;
  }

  showToast(`${button.dataset.devOnly}功能暂未开发`);
});

saveModal.addEventListener("click", (event) => {
  if (event.target === saveModal) {
    closeSaveModal();
    return;
  }

  const loadButton = event.target.closest("[data-load-save]");
  const deleteButton = event.target.closest("[data-delete-save]");

  if (loadButton) {
    enterGame(loadButton.dataset.loadSave);
  }

  if (deleteButton) {
    deleteSave(deleteButton.dataset.deleteSave);
  }
});

mapWheel.addEventListener("click", (event) => {
  const mapButton = event.target.closest("[data-map-id]");

  if (!mapButton) {
    return;
  }

  selectMap(mapButton.dataset.mapId);
});

modeChips.addEventListener("click", (event) => {
  const modeButton = event.target.closest("[data-mode]");

  if (!modeButton) {
    showToast("该模式暂未开放");
    return;
  }

  state.selectedMode = modeButton.dataset.mode;
  renderModeChips();
});

loadSaves();
renderMapWheel();
renderModeChips();
selectMap(state.selectedMapId);
