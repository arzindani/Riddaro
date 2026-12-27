(() => {
  "use strict";

  const storageKey = "riddaroDuelwingLoadout";
  const M = window.FrightFlightMechanics;

  const pilots = [
    {
      id: "nova",
      name: "Nova",
      palette: { primary: "#55b7cf", accent: "#dffcff", trim: "#10384b" },
      bonus: { speed: 0.0, hull: 0.0 },
    },
    {
      id: "lyra",
      name: "Lyra",
      palette: { primary: "#b58cff", accent: "#f6efff", trim: "#3f2766" },
      bonus: { speed: 0.08, hull: -0.5 },
    },
    {
      id: "atlas",
      name: "Atlas",
      palette: { primary: "#e7a84d", accent: "#fff0b8", trim: "#5b3b1c" },
      bonus: { speed: -0.08, hull: 1.0 },
    },
  ];

  const palettes = [
    { id: "sky", name: "Sky", primary: "#55b7cf", accent: "#dffcff", trim: "#10384b" },
    { id: "violet", name: "Violet", primary: "#9f79d8", accent: "#eee0ff", trim: "#432d67" },
    { id: "sunset", name: "Sunset", primary: "#dc765a", accent: "#ffe08a", trim: "#62333a" },
    { id: "mint", name: "Mint", primary: "#61c6a3", accent: "#cfffe9", trim: "#215b50" },
  ];

  const categories = ["hull", "wing", "tail", "nose"];
  const parts = Object.fromEntries(categories.map((category) => [
    category,
    Array.from({ length: 6 }, (_, index) => ({
      id: `${category}-${index + 1}`,
      name: [
        "Vector",
        "Razor",
        "Comet",
        "Shield",
        "Pulse",
        "Apex",
      ][index],
      stats: {
        hull: category === "hull" ? [2, 3, 1, 4, 2, 5][index] : 0,
        speed: category === "wing" ? [1, 2, 3, 1, 2, 4][index] : 0,
        weapon: category === "tail" || category === "nose" ? [1, 2, 1, 3, 2, 4][index] : 0,
      },
      premium: index >= 2,
    })),
  ]));

  const defaultLoadout = {
    pilot: "nova",
    palettePreset: "sky",
    primary: "#55b7cf",
    accent: "#dffcff",
    trim: "#10384b",
    hull: "hull-1",
    wing: "wing-1",
    tail: "tail-1",
    nose: "nose-1",
  };

  function loadDraft() {
    try {
      return { ...defaultLoadout, ...JSON.parse(localStorage.getItem(storageKey) || "{}") };
    } catch {
      return { ...defaultLoadout };
    }
  }

  let saved = loadDraft();
  let draft = { ...saved };

  const builder = document.getElementById("builder");
  const preview = document.getElementById("preview");
  const previewContext = preview.getContext("2d");
  const openButton = document.getElementById("open-builder");
  const closeButton = document.getElementById("close-builder");
  const cancelButton = document.getElementById("cancel-builder");
  const saveButton = document.getElementById("save-builder");

  function textButton(container, label, pressed, onClick, extraClass = "") {
    const button = document.createElement("button");
    button.type = "button";
    button.className = `choice-button ${extraClass}`.trim();
    button.textContent = label;
    button.setAttribute("aria-pressed", String(pressed));
    button.addEventListener("click", onClick);
    container.appendChild(button);
    return button;
  }

  function renderPilots() {
    const container = document.getElementById("pilot-options");
    container.replaceChildren();
    for (const pilot of pilots) {
      textButton(container, pilot.name, draft.pilot === pilot.id, () => {
        draft.pilot = pilot.id;
        if (draft.palettePreset === "pilot") {
          draft.primary = pilot.palette.primary;
          draft.accent = pilot.palette.accent;
          draft.trim = pilot.palette.trim;
          syncColorInputs();
        }
        renderAll();
      });
    }
  }

  function renderPalettes() {
    const container = document.getElementById("palette-options");
    container.replaceChildren();
    const pilot = pilots.find((item) => item.id === draft.pilot);
    textButton(container, "Pilot theme", draft.palettePreset === "pilot", () => {
      draft.palettePreset = "pilot";
      draft.primary = pilot.palette.primary;
      draft.accent = pilot.palette.accent;
      draft.trim = pilot.palette.trim;
      syncColorInputs();
      renderAll();
    }, "palette-button");
    for (const palette of palettes) {
      textButton(container, palette.name, draft.palettePreset === palette.id, () => {
        draft.palettePreset = palette.id;
        draft.primary = palette.primary;
        draft.accent = palette.accent;
        draft.trim = palette.trim;
        syncColorInputs();
        renderAll();
      }, "palette-button");
    }
  }

  function syncColorInputs() {
    document.getElementById("palette-primary").value = draft.primary;
    document.getElementById("palette-accent").value = draft.accent;
    document.getElementById("palette-trim").value = draft.trim;
  }

  function renderCategory(category) {
    const container = document.getElementById(`${category}-options`);
    container.replaceChildren();
    for (const part of parts[category]) {
      const button = textButton(
        container,
        `${part.name}${part.premium ? " ★" : ""}`,
        draft[category] === part.id,
        () => {
          draft[category] = part.id;
          renderAll();
        },
      );
      if (part.premium) button.title = "Premium part";
    }
  }

  function drawPreviewPart(context, category, selectedId) {
    const index = Number(selectedId.split("-")[1]) - 1;
    context.save();
    context.translate(180, 135);
    context.strokeStyle = draft.trim;
    context.fillStyle = draft.primary;
    context.lineWidth = 5;

    if (category === "hull") {
      context.beginPath();
      context.moveTo(-85 - index * 2, 0);
      context.quadraticCurveTo(-35, -36 - index * 3, 70, -12);
      context.lineTo(105 + index * 2, 0);
      context.lineTo(70, 18);
      context.quadraticCurveTo(-35, 38 + index * 2, -85 - index * 2, 0);
      context.closePath();
      context.fill();
      context.stroke();
    } else if (category === "wing") {
      context.beginPath();
      context.moveTo(-55 - index * 4, 0);
      context.lineTo(-125 - index * 4, -52 - index * 4);
      context.lineTo(-12, -16);
      context.closePath();
      context.fill();
      context.stroke();
      context.beginPath();
      context.moveTo(-55 - index * 4, 0);
      context.lineTo(-125 - index * 4, 52 + index * 4);
      context.lineTo(-12, 16);
      context.closePath();
      context.fill();
      context.stroke();
    } else if (category === "tail") {
      context.beginPath();
      context.moveTo(-42, -8);
      context.lineTo(-78 - index * 3, -48 - index * 3);
      context.lineTo(-24, -4);
      context.closePath();
      context.fill();
      context.stroke();
      context.beginPath();
      context.moveTo(-42, 8);
      context.lineTo(-78 - index * 3, 48 + index * 3);
      context.lineTo(-24, 4);
      context.closePath();
      context.fill();
      context.stroke();
    } else {
      context.beginPath();
      context.moveTo(70, 0);
      context.lineTo(118 + index * 5, -18 - index);
      context.lineTo(132 + index * 5, 0);
      context.lineTo(118 + index * 5, 18 + index);
      context.closePath();
      context.fillStyle = draft.accent;
      context.fill();
      context.stroke();
    }
    context.restore();
  }

  function renderPreview() {
    previewContext.clearRect(0, 0, preview.width, preview.height);
    const gradient = previewContext.createLinearGradient(0, 0, 0, preview.height);
    gradient.addColorStop(0, "#2784a4");
    gradient.addColorStop(1, "#102634");
    previewContext.fillStyle = gradient;
    previewContext.fillRect(0, 0, preview.width, preview.height);
    drawPreviewPart(previewContext, "wing", draft.wing);
    drawPreviewPart(previewContext, "tail", draft.tail);
    drawPreviewPart(previewContext, "hull", draft.hull);
    drawPreviewPart(previewContext, "nose", draft.nose);
  }

  function renderAll() {
    renderPilots();
    renderPalettes();
    for (const category of categories) renderCategory(category);
    syncColorInputs();
    renderPreview();
  }

  function openBuilder() {
    draft = { ...saved };
    renderAll();
    builder.hidden = false;
  }

  function closeBuilder(saveDraft) {
    if (saveDraft) {
      saved = { ...draft };
      localStorage.setItem(storageKey, JSON.stringify(saved));
      window.dispatchEvent(new CustomEvent("riddaro-loadout-saved", { detail: saved }));
    } else {
      draft = { ...saved };
    }
    builder.hidden = true;
  }

  openButton.addEventListener("click", openBuilder);
  closeButton.addEventListener("click", () => closeBuilder(false));
  cancelButton.addEventListener("click", () => closeBuilder(false));
  saveButton.addEventListener("click", () => closeBuilder(true));

  document.getElementById("palette-primary").addEventListener("input", (event) => {
    draft.primary = event.target.value;
    draft.palettePreset = "custom";
    renderPreview();
  });
  document.getElementById("palette-accent").addEventListener("input", (event) => {
    draft.accent = event.target.value;
    draft.palettePreset = "custom";
    renderPreview();
  });
  document.getElementById("palette-trim").addEventListener("input", (event) => {
    draft.trim = event.target.value;
    draft.palettePreset = "custom";
    renderPreview();
  });

  renderAll();
  builder.hidden = true;
})();
