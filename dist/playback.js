"use strict";

function buildPlaybackSteps(events) {
  const rank = {
    diagnostic: 10, finish: 9, call: 8, return: 7, write: 6,
    branch: 5, read: 4, compare: 3, compute: 2, declare: 1, start: 0
  };

  function priority(event) {
    if (event.internal || !Object.hasOwn(rank, event.kind)) return -1;
    if (event.activity?.loop && !event.target && !["call", "return"].includes(event.kind)) return -1;
    return rank[event.kind];
  }

  function descriptions(records) {
    const kept = records.filter(event => !event.internal && !["start", "finish", "scope", "output", "statement"].includes(event.kind));
    return kept.filter((event, index) => {
      if (event.kind !== "branch" || !event.message.startsWith("Condição ")) return true;
      const result = event.message === "Condição verdadeira." ? "verdadeiro." : event.message === "Condição falsa." ? "falso." : null;
      const previous = kept[index - 1];
      return !result || previous?.kind !== "compare" || !previous.message.endsWith(result);
    }).map(event => event.message);
  }

  function summary(texts, primary) {
    if (texts.length < 5) return texts.join(" ");
    const main = texts.indexOf(primary.message);
    const third = main > 1 && main < texts.length - 2 ? main : texts.length - 2;
    return [texts[0], texts[1], texts[third], texts.at(-1)].join(" ");
  }

  const endings = new Map();
  events.forEach((event, index) => {
    if (event.kind === "return" && event.region) endings.set(event.region.id, index);
  });
  const steps = [];
  let pending = 0;
  let focus = [];
  const opensOrClosesFrame = event => !event.internal && (event.kind === "call" || event.kind === "return");
  for (let from = 0; from < events.length;) {
    const activity = events[from].activity;
    let to = from + 1;
    const window = events[from].kind === "call" ? events[from].region : null;
    const windowEnd = window ? endings.get(window.id) : undefined;
    if (windowEnd !== undefined) {
      to = windowEnd + 1;
      while (events[to]?.activity?.id === activity?.id && events[to]?.kind === "branch") to++;
    } else if (activity) {
      while (events[to]?.activity?.id === activity.id && !events[to].region && !opensOrClosesFrame(events[to])) to++;
    } else {
      while (events[to] && !events[to].activity && !events[to].region && !["start", "finish", "diagnostic"].includes(events[to].kind)
        && !["start", "finish", "diagnostic"].includes(events[from].kind)) to++;
    }
    const records = events.slice(from, to);
    let primary = null;
    for (const event of records) {
      if (priority(event) >= 0 && (!primary || priority(event) >= priority(primary))) primary = event;
    }

    const last = steps.at(-1);
    const accessed = records.filter(event => event.target);
    const lastRead = accessed.at(-1);
    const targets = windowEnd === undefined ? accessed : lastRead ? [lastRead] : [];
    const echo = primary?.kind === "read" && pending === from && last?.kind === "write"
      && records.some(event => event.kind === "output") && records.every(event => ["read", "output"].includes(event.kind))
      && targets.every(({target}) => last.targets.some(event => event.kind === "write" && event.target.storage === target.storage && event.target.offset === target.offset));

    if (echo) {
      last.end = to - 1;
      last.details.push(...descriptions(records));
      pending = to;
    } else if (primary) {
      const texts = descriptions(records);
      const boundary = ["start", "finish", "diagnostic"].includes(primary.kind);
      const details = [...descriptions(events.slice(pending, from)), ...texts];
      const located = targets.filter(event => event.target.offset !== undefined);
      if (located.length) focus = located;
      const visible = primary.kind === "call" ? descriptions(records.filter(event => event.kind !== "declare")) : texts;
      const message = primary.kind === "read" && visible.length === 1 ? visible[0].replace(/^Leitura de /, "") : summary(visible, primary);
      steps.push({
        from: pending, end: to - 1, kind: window ? "window" : primary.kind,
        at: boundary ? primary.at : activity?.at ?? primary.at,
        category: primary.category, target: targets.at(-1)?.target, targets, focus,
        frame: events[to - 1].frame,
        message: window ? (events[windowEnd]?.region.status === "valid" ? "A função aceitou a janela." :
          events[windowEnd]?.region.status === "invalid" ? "A função rejeitou a janela." : "Verificação da janela.") :
          boundary ? primary.message : message || primary.message,
        headline: window ? "Janela " + window.size + " × " + window.size + " em (" + window.row + "," + window.column + ")." : primary.message,
        details
      });
      pending = to;
    } else if (steps.length && pending === from && records.every(event => ["output", "statement"].includes(event.kind))) {
      steps.at(-1).end = to - 1;
      steps.at(-1).frame = events[to - 1].frame;
      pending = to;
    }
    from = to;
  }

  // A manually interrupted run may end before a final event reaches the player.
  if (steps.length && pending < events.length) {
    steps.at(-1).end = events.length - 1;
    steps.at(-1).frame = events.at(-1).frame;
  }
  return steps;
}
