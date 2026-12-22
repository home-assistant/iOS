(() => {
  "use strict";
  if (
    window !== window.top ||
    document.hidden ||
    location.hash ||
    (location.search && location.search !== "?external_auth=1") ||
    !/^\/[\w-]+(?:\/[\w-]+)?\/?$/.test(location.pathname)
  )
    return null;

  const kinds = ["mushroom", "bubble", "button", "chip", "heading", "graph"];
  const symbols = [
    "light",
    "power",
    "temperature",
    "humidity",
    "fan",
    "meter",
    "home",
    "lamp",
  ];
  const bounded = (n, min, max) => Number.isInteger(n) && n >= min && n <= max;
  const axis = (values) =>
    values === undefined ||
    (Array.isArray(values) &&
      values.length <= 12 &&
      values.every((v) => text(v) && v.length <= 32));
  function rgbChannels(color) {
    return [
      Math.floor(color / 65536),
      Math.floor(color / 256) % 256,
      color % 256,
    ];
  }
  // Keep only solid, readable colour pairs. Ignore transparent overlays and images.
  function luminance(color) {
    const [r, g, b] = rgbChannels(color).map((channel) => {
      const v = channel / 255;
      return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
    });
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }
  function readablePair(surface, ink) {
    const a = luminance(surface);
    const b = luminance(ink);
    return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05) >= 4.5;
  }
  function validLayout(layout) {
    return (
      layout &&
      bounded(layout.height, 28, 520) &&
      bounded(layout.start, 1, 12) &&
      bounded(layout.span, 1, 13 - layout.start) &&
      (layout.accent === undefined || bounded(layout.accent, 0, 0xffffff)) &&
      (layout.apex === undefined || typeof layout.apex === "boolean") &&
      (layout.icon === undefined ||
        (typeof layout.icon === "string" &&
          /^[a-z0-9][a-z0-9-]{0,47}$/.test(layout.icon))) &&
      (layout.iconColor === undefined ||
        bounded(layout.iconColor, 0, 0xffffff)) &&
      (layout.radius === undefined || bounded(layout.radius, 0, 48)) &&
      ((layout.surface === undefined && layout.textColor === undefined) ||
        (layout.surface !== undefined &&
          layout.textColor !== undefined &&
          bounded(layout.surface, 0, 0xffffff) &&
          bounded(layout.textColor, 0, 0xffffff) &&
          readablePair(layout.surface, layout.textColor))) &&
      axis(layout.ticks) &&
      axis(layout.times)
    );
  }
  function validItem(item) {
    return (
      item &&
      text(item.name) &&
      (item.layout === undefined || validLayout(item.layout)) &&
      (text(item.value) || (item.kind !== undefined && item.value === "")) &&
      (item.kind === undefined || kinds.includes(item.kind)) &&
      (item.symbol === undefined || symbols.includes(item.symbol)) &&
      (item.active === undefined || typeof item.active === "boolean") &&
      (item.curve === undefined ||
        (item.kind === "graph" &&
          item.trend !== undefined &&
          Array.isArray(item.curve) &&
          item.curve.length >= 4 &&
          item.curve.length <= 194 &&
          item.curve.length % 2 === 0 &&
          item.curve[0] === 0 &&
          item.curve[item.curve.length - 2] === 1000 &&
          item.curve.every(
            (v, i, all) =>
              bounded(v, 0, 1000) &&
              (i % 2 === 1 || i === 0 || v >= all[i - 2]),
          ))) &&
      (item.trend === undefined ||
        (item.kind === "graph" &&
          Array.isArray(item.trend) &&
          item.trend.length >= 2 &&
          item.trend.length <= 32 &&
          item.trend.every((v) => Number.isInteger(v) && v >= 0 && v <= 100)))
    );
  }
  const MAX_ITEMS = 48;
  const text = (value) =>
    typeof value === "string" && value.length > 0 && value.length <= 160;
  const eligibleEntity = (id) =>
    typeof id === "string" &&
    /^(binary_sensor|sensor|switch|light|fan|cover|climate|lock|input_boolean|sun|weather|vacuum|humidifier|water_heater|valve)\.[a-z0-9_]+$/.test(
      id,
    );
  const eligibleCustomEntity = (id) =>
    eligibleEntity(id) ||
    (typeof id === "string" &&
      /^(automation|scene|script|input_number|number|input_button|button|select|input_select|update)\.[a-z0-9_]+$/.test(
        id,
      ));
  const allowedReference = (entry) => {
    if (typeof entry === "string") return eligibleCustomEntity(entry);
    if (!entry || typeof entry !== "object") return false;
    return (
      !(
        "visibility" in entry ||
        "conditions" in entry ||
        "disabled" in entry
      ) &&
      (!("entity" in entry) || eligibleCustomEntity(entry.entity))
    );
  };
  // Persist only a bounded presentation model. Never replay actions, templates, URLs, cards,
  // entity attributes or the WebSocket response as a substitute for live data.
  function projectDashboard(view, describe, custom) {
    const items = [];
    const seen = new Set();
    const add = (id, label) => {
      if (
        items.length >= MAX_ITEMS ||
        typeof id !== "string" ||
        seen.has(id) ||
        !eligibleEntity(id)
      ) {
        return;
      }
      seen.add(id);
      const description = describe(id);
      if (!description || !text(description.value)) return;
      const name = text(label) ? label : description.name;
      if (text(name)) items.push({ name, value: description.value });
    };
    const walk = (cards, depth = 0) => {
      if (!Array.isArray(cards) || depth > 5) return;
      for (const card of cards) {
        if (items.length === MAX_ITEMS) return;
        const isCustom =
          typeof card?.type === "string" && card.type.startsWith("custom:");
        const hideState = Boolean(
          card?.hide_state || card?.show_state === false,
        );
        if (
          !card ||
          card.disabled ||
          card.visibility ||
          (!isCustom && hideState)
        ) {
          continue;
        }
        switch (card.type) {
          case "custom:stack-in-card":
          case "custom:vertical-stack-in-card":
          case "custom:layout-card":
          case "grid":
          case "vertical-stack":
          case "horizontal-stack":
            walk(card.cards, depth + 1);
            break;
          case "entities":
          case "glance":
            if (Array.isArray(card.entities)) {
              for (const row of card.entities) {
                if (typeof row === "string") add(row);
                else if (
                  row &&
                  !row.type &&
                  !row.visibility &&
                  !row.disabled &&
                  !row.hide_state &&
                  row.show_state !== false &&
                  !row.attribute
                ) {
                  add(row.entity, row.name);
                }
              }
            }
            break;
          case "entity":
          case "tile":
          case "sensor":
          case "gauge":
          case "thermostat":
          case "light":
          case "weather-forecast":
            if (!card.attribute) add(card.entity, card.name);
            break;
          default:
            if (
              custom &&
              isCustom &&
              !card.attribute &&
              !card.conditions &&
              !card.entity_picture &&
              card.card_type !== "pop-up" &&
              (card.entity === undefined ||
                eligibleCustomEntity(card.entity)) &&
              [card.entities, card.series, card.chips].every(
                (list) =>
                  list === undefined ||
                  (Array.isArray(list) && list.every(allowedReference)),
              )
            ) {
              for (const item of custom(card, card.entity || "", hideState)) {
                if (items.length >= MAX_ITEMS) break;
                if (validItem(item)) items.push(item);
              }
            }
        }
      }
    };
    if (!view.subview && view.visible !== false) {
      walk(view.badges);
      walk(view.cards);
      for (const section of view.sections ?? []) {
        if (
          !section.visibility &&
          !section.disabled &&
          "cards" in section &&
          (!section.type || section.type === "grid")
        ) {
          walk(section.cards);
        }
      }
    }
    return {
      title: text(view.title) ? view.title : "Home Assistant",
      items,
      ...(view.sections?.length ? { sections: true } : {}),
    };
  }
  // Only read specific display fields of a mounted card. Never save its markup,
  // configuration, styles, actions, templates or scripts.
  const label = (root, selector) => {
    const node = root?.querySelector(selector);
    if (!node?.getClientRects().length || node.closest("[hidden]")) return "";
    const style = getComputedStyle(node);
    if (style.visibility !== "visible" || style.opacity === "0") return "";
    const text = node.innerText?.trim() || "";
    return text.length <= 160 && !/\{\{|\{%|\[\[\[|https?:\/\//i.test(text)
      ? text
      : "";
  };
  const symbolFor = (id, value) => {
    if (id.startsWith("light.")) return "light";
    if (id.startsWith("fan.")) return "fan";
    if (/°[CF]/.test(value)) return "temperature";
    if (id.includes("humidity")) return "humidity";
    if (id.startsWith("sensor.")) return "meter";
    return id ? "power" : "home";
  };
  // Sample one rendered line, without fetching or storing history. Other chart
  // types and multi-series charts get labels only, never a made-up curve.
  function sampleLine(root) {
    const paths = root.querySelectorAll("path.line, path.apexcharts-line");
    if (paths.length !== 1) return undefined;
    const path = paths[0];
    const d = path.getAttribute("d");
    if (!d || d.length > 20000 || /[mM]/.test(d.slice(1))) return undefined;
    const box = path.getBBox();
    const length = path.getTotalLength();
    if (!box.width || !length) return undefined;
    // Preserve steep edges and corners by keeping both coordinates. Derive a
    // uniformly spaced fallback from the same pass for older clients.
    const trend = [];
    const curve = [];
    const normalize = (v) => Math.round(Math.min(1, Math.max(0, v)) * 1000);
    let previous = path.getPointAtLength(0);
    for (let i = 0; i <= 96; i++) {
      const point = i ? path.getPointAtLength((length * i) / 96) : previous;
      if (point.x < previous.x) return undefined;
      curve.push(
        normalize((point.x - box.x) / box.width),
        box.height ? normalize((point.y - box.y) / box.height) : 500,
      );
      while (trend.length < 24) {
        const x = box.x + (box.width * trend.length) / 23;
        if (x > point.x + 0.001) break;
        const t = (x - previous.x) / (point.x - previous.x || 1);
        const y = previous.y + t * (point.y - previous.y);
        trend.push(
          box.height
            ? Math.round(normalize((y - box.y) / box.height) / 10)
            : 50,
        );
      }
      previous = point;
    }
    return trend.length === 24 &&
      curve[0] === 0 &&
      curve[curve.length - 2] === 1000
      ? { trend, curve }
      : undefined;
  }
  function rgb(value) {
    const match = /^rgb\((\d+), (\d+), (\d+)\)$/.exec(value);
    return match
      ? Number(match[1]) * 65536 + Number(match[2]) * 256 + Number(match[3])
      : undefined;
  }
  function measureIcon(root, layout) {
    const stateIcon = root.querySelector("ha-state-icon");
    const icon =
      root.querySelector("ha-icon") ??
      stateIcon?.shadowRoot?.querySelector("ha-icon") ??
      stateIcon;
    const name = icon?.icon?.match(
      /^(?:mdi|hass):([a-z0-9][a-z0-9-]{0,47})$/,
    )?.[1];
    if (!name || !icon?.getClientRects().length) return;
    const style = getComputedStyle(icon);
    if (style.visibility !== "visible" || style.opacity === "0") return;
    layout.icon = name;
    layout.iconColor = rgb(style.color);
  }
  function measureStyle(root, item, layout) {
    // A state-dependent style can reveal an intentionally hidden state.
    if (item.active === undefined && item.kind !== "graph") return;
    const surface = root.querySelector(
      item.kind === "bubble" ? ".bubble-button-container" : "ha-card",
    );
    if (!surface) return;
    const style = getComputedStyle(surface);
    const radius = style.borderTopLeftRadius;
    if (
      radius.endsWith("px") &&
      [
        style.borderTopRightRadius,
        style.borderBottomLeftRadius,
        style.borderBottomRightRadius,
      ].every((r) => r === radius)
    ) {
      layout.radius = Math.min(48, Math.round(parseFloat(radius)));
    }
    if (
      item.kind === "graph" ||
      style.backgroundImage !== "none" ||
      !item.name
    ) {
      return;
    }
    const fill = rgb(style.backgroundColor);
    if (fill === undefined) return;
    // Neutral HA surfaces should follow light/dark mode on the device.
    const channels = rgbChannels(fill);
    if (Math.max(...channels) - Math.min(...channels) < 10) return;
    const name = root.querySelector(
      item.kind === "button" ? "#name" : ".bubble-name, [slot=primary]",
    );
    const ink = rgb(name ? getComputedStyle(name).color : style.color);
    if (ink !== undefined && readablePair(fill, ink)) {
      layout.surface = fill;
      layout.textColor = ink;
    }
  }
  // Use a 12-column representation so the stored view can reflow after a rotation.
  function measureCard(element, root, item) {
    const box = element.getBoundingClientRect();
    if (!box.width || !box.height || !window.innerWidth) return;
    const scale = 12 / Math.max(1, window.innerWidth - 8);
    const rtl = getComputedStyle(element).direction === "rtl";
    const offset = rtl ? window.innerWidth - box.right : box.left;
    const start = Math.max(
      1,
      Math.min(12, 1 + Math.round((offset - 8) * scale)),
    );
    const layout = {
      start,
      span: Math.min(
        13 - start,
        Math.max(1, Math.round((box.width + 8) * scale)),
      ),
      height: Math.max(28, Math.min(520, Math.round(box.height))),
    };
    item.layout = layout;
    measureStyle(root, item, layout);
    if (
      item.kind === "button" &&
      !root
        .querySelector("#img-cell ha-state-icon, #img-cell ha-icon")
        ?.getBoundingClientRect().height
    ) {
      delete item.symbol;
    }
    if (
      item.kind === "mushroom" &&
      (root.querySelector("ha-icon")?.icon ??
        root.querySelector("ha-state-icon")?.icon) === "mdi:lamp"
    ) {
      item.symbol = "lamp";
    }
    if (item.symbol && item.active !== undefined) measureIcon(root, layout);
    if (item.kind !== "graph" || !item.trend) return;
    const path = root.querySelector("path.line, path.apexcharts-line");
    if (path) {
      // Mini Graph uses the white path as a mask. Its painted rectangle owns the line colour.
      const paint = root.querySelector("rect.line--rect");
      const stroke = paint
        ? getComputedStyle(paint).fill
        : getComputedStyle(path).stroke;
      layout.accent = rgb(stroke);
    }
    if (element.localName !== "apexcharts-card") {
      if (/°[CF]/.test(item.value)) item.symbol = "temperature";
      measureIcon(root, layout);
      return;
    }
    layout.apex = true;
    const axis = (selector) => {
      const nodes = Array.from(root.querySelectorAll(selector)).filter((node) =>
        node.textContent?.trim(),
      );
      const labels = nodes.map((node) => node.textContent?.trim() || "");
      if (
        nodes.length &&
        nodes.length <= 12 &&
        nodes.every(
          (node, i) =>
            node.getClientRects().length &&
            getComputedStyle(node).visibility === "visible" &&
            labels[i] &&
            labels[i].length <= 32 &&
            !/[<>{}]|https?:\/\//i.test(labels[i]),
        )
      ) {
        return labels;
      }
      return undefined;
    };
    // Only use labels when the curve actually fills the scale. Never invent axis values.
    const grid = root
      .querySelector(".apexcharts-grid")
      ?.getBoundingClientRect();
    const line = path?.getBoundingClientRect();
    if (
      grid &&
      line &&
      Math.abs(grid.top - line.top) < 3 &&
      Math.abs(grid.bottom - line.bottom) < 3
    ) {
      layout.ticks = axis(".apexcharts-yaxis-texts-g tspan");
    }
    if (grid && line && Math.abs(grid.width - line.width) < 3) {
      layout.times = axis(".apexcharts-xaxis-texts-g tspan");
    }
  }
  function readCustomCard(element, id, active, hideState = false) {
    const result = projectCard(element, id, active, hideState);
    const root = element.shadowRoot;
    if (root && result.length === 1) measureCard(element, root, result[0]);
    return result;
  }
  function projectCard(element, id, active, hideState = false) {
    const root = element.shadowRoot;
    if (
      !root ||
      !element.getClientRects().length ||
      element.closest("[hidden]")
    ) {
      return [];
    }
    const card = root.querySelector("ha-card");
    if (
      !card?.getClientRects().length ||
      getComputedStyle(card).visibility !== "visible"
    ) {
      return [];
    }
    const line = (kind, name, value) => {
      if (hideState) value = "";
      if (!name && !value) return [];
      const item = {
        kind,
        name: name || value,
        value: name ? value : "",
      };
      if (kind !== "heading" && kind !== "graph") {
        item.symbol = symbolFor(id, value);
        if (!hideState) item.active = active;
      }
      return [item];
    };
    switch (element.localName) {
      case "mushroom-title-card":
        return line("heading", label(root, ".title"), label(root, ".subtitle"));
      case "mushroom-chips-card":
        if (hideState) return [];
        return Array.from(
          root.querySelectorAll("mushroom-entity-chip, mushroom-template-chip"),
        )
          .slice(0, 48)
          .flatMap((chip) => {
            const content = label(chip.shadowRoot, "mushroom-chip span");
            return content ? [{ kind: "chip", name: content, value: "" }] : [];
          });
      case "bubble-card":
        if (root.querySelector(".bubble-pop-up")) return [];
        return line(
          root.querySelector(".bubble-separator") ? "heading" : "bubble",
          label(root, ".bubble-name"),
          label(root, ".bubble-state"),
        );
      case "button-card":
        return line(
          "button",
          label(root, "#name"),
          label(root, "#state") || label(root, "#label"),
        );
      case "mini-graph-card":
      case "apexcharts-card": {
        const mini = element.localName === "mini-graph-card";
        const names = mini
          ? label(root, ".name span")
          : label(root, "#header__title span");
        const rows = root.querySelectorAll(
          mini ? ".states .state" : "#header__states > div",
        );
        const result = [];
        for (const row of Array.from(rows).slice(0, 48)) {
          const name = mini
            ? label(row, ".state__name")
            : label(row, "#state__name");
          const value = mini
            ? label(row, ".state__value")
            : label(row, "#state");
          const unit = mini ? label(row, ".state__uom") : label(row, "#uom");
          const title =
            names && name && names !== name
              ? names + " · " + name
              : name || names;
          result.push(
            ...line("graph", title, [value, unit].filter(Boolean).join(" ")),
          );
        }
        if (!result.length && names) result.push(...line("graph", names, ""));
        if (!hideState && result.length <= 1 && rows.length <= 1) {
          try {
            const trend = sampleLine(root);
            if (trend) {
              if (!result.length) {
                result.push({
                  kind: "graph",
                  name: mini ? "Mini Graph Card" : "ApexCharts",
                  value: "",
                });
              }
              Object.assign(result[0], trend);
            }
          } catch {
            // A chart may still be laying itself out. Keep the text.
          }
        }
        return result;
      }
      default: {
        if (
          !/^mushroom-(entity|template|legacy-template|light|fan|cover|climate|humidifier|lock|number|select|vacuum|water-heater|update)-card$/.test(
            element.localName,
          )
        ) {
          return [];
        }
        const info = root.querySelector("mushroom-state-info")?.shadowRoot;
        return line(
          "mushroom",
          label(info, ".primary") ||
            label(root, 'ha-tile-info [slot="primary"]'),
          label(info, ".secondary") ||
            label(root, 'ha-tile-info [slot="secondary"]'),
        );
      }
    }
  }
  function indexCards(cards, sections) {
    const elements = new Map();
    const visited = new Set();
    const visit = (wrapper, depth = 0) => {
      if (visited.has(wrapper) || depth > 6 || visited.size >= 256) return;
      visited.add(wrapper);
      const config = wrapper.config;
      if (!config || !wrapper.isConnected || wrapper.hidden) return;
      const type = "type" in config ? config.type : undefined;
      if (type?.startsWith("custom:")) {
        const node = wrapper.getElementsByTagName(type.slice(7))[0];
        if (node) elements.set(config, node);
      }
      if (
        type &&
        ![
          "grid",
          "vertical-stack",
          "horizontal-stack",
          "custom:stack-in-card",
          "custom:vertical-stack-in-card",
          "custom:layout-card",
        ].includes(type)
      ) {
        return;
      }
      for (const child of wrapper.querySelectorAll("hui-card")) {
        visit(child, depth + 1);
      }
      for (const child of wrapper.querySelectorAll(
        "hui-grid-section,hui-grid-card,hui-vertical-stack-card,hui-horizontal-stack-card,stack-in-card,vertical-stack-in-card,layout-card",
      )) {
        child.shadowRoot
          ?.querySelectorAll("hui-card")
          .forEach((card) => visit(card, depth + 1));
      }
    };
    for (const wrapper of [...cards, ...sections]) visit(wrapper);
    return elements;
  }

  // Stay within the active HA panel. Don't walk dialogs, iframes or custom card trees.
  function dashboardView() {
    const app = document.querySelector("home-assistant");
    const main = app?.shadowRoot?.querySelector("home-assistant-main");
    const panel = main?.shadowRoot?.querySelector(
      "ha-panel-lovelace, ha-panel-home",
    );
    const root = panel?.shadowRoot?.querySelector("hui-root");
    for (const view of root?.shadowRoot?.querySelectorAll("hui-view") || []) {
      if (
        !view.isConnected ||
        view.hidden ||
        !view.getClientRects().length ||
        view.closest("[hidden]") ||
        getComputedStyle(view).visibility !== "visible"
      )
        continue;
      return view;
    }
  }

  try {
    const view = dashboardView();
    const hass = view?.hass;
    if (
      !hass?.connected ||
      !hass.connection?.connected ||
      !hass.user ||
      !view.lovelace ||
      view.lovelace.editMode
    )
      return null;
    const panel = hass.panels?.[hass.panelUrl];
    if (
      !["home", "lovelace"].includes(panel?.component_name) ||
      location.pathname.split("/")[1] !== panel.url_path
    )
      return null;

    // Strategy views expose the generated configuration on the mounted view.
    const config = view._config ?? view.lovelace.config?.views?.[view.index];
    if (!config || config.subview || config.visible === false) return null;
    // A snapshot includes everything WebKit draws. Skip dialogs, open drawers,
    // input and embedded frames. Walk open component roots, never their HTML.
    const pending = [document];
    let visited = 0;
    while (pending.length) {
      const root = pending.pop();
      if (
        ++visited > 2500 ||
        root.activeElement?.matches(
          'input,textarea,select,[contenteditable="true"]',
        )
      )
        return null;
      if (
        root.querySelector(
          'dialog[open], [aria-modal="true"]:not([aria-hidden="true"]), ha-dialog[open], ha-more-info-dialog[open], input[type="password"]:not([hidden])',
        )
      )
        return null;
      for (const node of root.querySelectorAll("iframe")) {
        if (node.getClientRects().length) return null;
      }
      for (const node of root.querySelectorAll("*")) {
        if (node.shadowRoot) pending.push(node.shadowRoot);
        if (
          (node.localName === "ha-drawer" && node.open && node.narrow) ||
          (node.localName.endsWith("-dialog") && node.open === true)
        )
          return null;
      }
    }
    if (typeof previewCheckOnly !== "undefined" && previewCheckOnly)
      return true;
    const states = hass.states;
    let elements;
    const dashboard = projectDashboard(
      config,
      (id) => {
        try {
          const state = states?.[id];
          if (!state) return;
          return {
            name: state.attributes?.friendly_name || id,
            value: hass.formatEntityState(state),
          };
        } catch {
          return;
        }
      },
      (card, id, hideState) => {
        try {
          elements ??= indexCards(
            view._cards ?? view.querySelectorAll("hui-card"),
            view._sections ?? view.querySelectorAll("hui-section"),
          );
          const element = elements.get(card);
          if (!element) return [];
          return readCustomCard(
            element,
            id,
            states?.[id]?.state === "on",
            hideState,
          );
        } catch {
          return [];
        }
      },
    );
    // Unknown card types can still be displayed by the native snapshot.
    if (
      !dashboard.items.length &&
      !view.querySelector("hui-card,hui-section") &&
      !view._cards?.length &&
      !view._sections?.length
    )
      return null;
    const json = JSON.stringify({ ...dashboard, path: location.pathname });
    return json.length <= 65536 ? json : null;
  } catch {
    return null;
  }
})();
