// Only answer whether WebKit can take a picture. No card data crosses the bridge.
(() => {
  if (
    window !== window.top ||
    document.hidden ||
    document.getElementById("ha-launch-screen") ||
    location.hash ||
    (location.search && location.search !== "?external_auth=1")
  )
    return false;

  const app = document.querySelector("home-assistant");
  const main = app?.shadowRoot?.querySelector("home-assistant-main");
  const panel = main?.shadowRoot?.querySelector(
    "ha-panel-lovelace, ha-panel-home",
  );
  const root = panel?.shadowRoot?.querySelector("hui-root");
  const view = root?.shadowRoot?.querySelector("hui-view");
  const hass = view?.hass;
  const current = hass?.panels?.[hass.panelUrl];
  const config = view?._config ?? view?.lovelace?.config?.views?.[view.index];
  if (
    !view?.isConnected ||
    !view.getClientRects().length ||
    getComputedStyle(view).visibility !== "visible" ||
    !hass?.connected ||
    !hass.connection?.connected ||
    !hass.user ||
    !["home", "lovelace"].includes(current?.component_name) ||
    location.pathname.split("/")[1] !== current.url_path ||
    !view.lovelace ||
    view.lovelace.editMode ||
    !config ||
    config.subview ||
    config.visible === false
  )
    return false;

  // A snapshot includes overlays and nested components. Fail closed on a page
  // too large to check, or while the dashboard is still an empty skeleton.
  const pending = [document];
  let remaining = 20000;
  let hasCard = false;
  while (pending.length) {
    const tree = pending.pop();
    const focus = tree.activeElement;
    if (focus?.isContentEditable || focus?.matches("input, textarea, select"))
      return false;
    const walker = document.createTreeWalker(tree, NodeFilter.SHOW_ELEMENT);
    for (let node; (node = walker.nextNode());) {
      if (--remaining < 0) return false;
      if (node.shadowRoot) pending.push(node.shadowRoot);
      const tag = node.localName;
      if (
        // An error in a nested custom card can coexist with other ready cards.
        (tag === "hui-error-card" && node.getClientRects().length) ||
        (tag === "ha-drawer" &&
          node.open &&
          (node.type === "modal" || node.narrow)) ||
        ((tag === "dialog" || tag.endsWith("-dialog")) &&
          (node.open || node.hasAttribute("open"))) ||
        (node.getAttribute("aria-modal") === "true" &&
          node.getAttribute("aria-hidden") !== "true") ||
        ((tag === "iframe" || (tag === "input" && node.type === "password")) &&
          node.getClientRects().length)
      )
        return false;
      if (tag === "hui-card" && node.getClientRects().length) {
        const first = node.firstElementChild;
        const wrapped = first?.localName === "ha-skeleton-overlay";
        const card = wrapped ? first.firstElementChild : first;
        // A card can finish loading before its skeleton has faded away.
        if (
          wrapped &&
          (first.loading ||
            first.shadowRoot?.querySelector('[role="progressbar"]') ||
            card?.getAnimations().some((animation) =>
              animation.playState === "running" &&
              animation.effect?.getTiming().iterations !== Infinity
            ))
        )
          return false;
        if (card && card.localName !== "hui-error-card") hasCard = true;
      }
    }
  }
  return hasCard;
})();
