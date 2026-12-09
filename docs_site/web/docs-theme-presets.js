// CoUI color roles derived from MIT-licensed palette references (see licenses/theme-palettes.txt).
// ID, previous shared-link ID, brightness, token profile, primary, secondary, accent, surface, ink.
const couiPaletteRows = [
  ["porcelain", "light", "light", "balanced", "#3d34c9", "#e3379b", "#1ccaae", "#fefefd", "#191a1d"],
  ["graphite", "dark", "dark", "compact", "#5761ee", "#e3379b", "#1ccaae", "#1c232a", "#ecf8fe"],
  ["blossom", "cupcake", "light", "soft", "#3fdec8", "#e8bfdf", "#fccd9c", "#f9f7f4", "#281633"],
  ["honey", "bumblebee", "light", "bold", "#e2be0e", "#ed8519", "#1c1109", "#fefefd", "#181818"],
  ["jade", "emerald", "light", "soft", "#5dc287", "#3d79f2", "#f48164", "#fefefd", "#313a49"],
  ["blueprint", "corporate", "light", "compact", "#0381c3", "#627292", "#1c9582", "#fefefd", "#191c2a"],
  ["ultraviolet", "synthwave", "dark", "bold", "#dd64ac", "#70c4f5", "#fc890d", "#0b042e", "#aab9fe"],
  ["print", "retro", "light", "angular", "#e39b9b", "#aee5ca", "#d38709", "#ede5ce", "#6f3109"],
  ["arcade", "cyberpunk", "light", "angular", "#e36892", "#0dd9f6", "#d177e9", "#fef25c", "#040505"],
  ["peony", "valentine", "light", "soft", "#da3994", "#a348f6", "#7fc9e9", "#fbf2f7", "#b20554"],
  ["ember", "halloween", "dark", "bold", "#e38d0e", "#780cc0", "#56a609", "#1b1918", "#d1d2d2"],
  ["orchard", "garden", "light", "calm", "#e30f75", "#8a466c", "#6d8064", "#eae9e8", "#121212"],
  ["canopy", "forest", "dark", "calm", "#1eb158", "#27ae92", "#37b39f", "#1b1819", "#cecece"],
  ["lagoon", "aqua", "dark", "fluid", "#14dfe4", "#916eb3", "#fcde90", "#1a337f", "#bfe8fd"],
  ["paper", "lofi", "light", "minimal", "#0e1a19", "#23222b", "#3d322a", "#fefefd", "#040505"],
  ["sorbet", "pastel", "light", "soft", "#d0c9ee", "#ecc0ce", "#abe6be", "#fefefd", "#181818"],
  ["prism", "fantasy", "light", "fluid", "#630f76", "#0d73c0", "#fc8709", "#fefefd", "#1f2935"],
  ["drafting", "wireframe", "light", "angular", "#bec9c8", "#c7c7d0", "#d7cbc4", "#fefefd", "#181818"],
  ["carbon", "black", "dark", "minimal", "#364241", "#403f49", "#4f443c", "#030405", "#d9d9da"],
  ["gilded", "luxury", "dark", "refined", "#e3efee", "#1f2f54", "#633e48", "#0b0c0e", "#deae61"],
  ["violet-hour", "dracula", "dark", "bold", "#e379bc", "#b38ef1", "#fcb368", "#262934", "#f7f7f3"],
  ["process", "cmyk", "light", "angular", "#40a8df", "#d94c8f", "#fce637", "#fefefd", "#181818"],
  ["harvest", "autumn", "light", "calm", "#7e1230", "#cb555d", "#d79967", "#f1f1f1", "#161717"],
  ["ledger", "business", "dark", "compact", "#1c547f", "#7a8b9d", "#ea6d47", "#1f2021", "#d1d2d2"],
  ["neon", "acid", "light", "angular", "#e30fee", "#ed6d15", "#ccf109", "#f8f8f7", "#040505"],
  ["citrus", "lemonade", "light", "fluid", "#3c910e", "#b3b515", "#edc809", "#f8fcef", "#171817"],
  ["midnight", "night", "dark", "compact", "#36b5e7", "#7e88f0", "#f374a8", "#10182a", "#ced0d4"],
  ["espresso", "coffee", "dark", "refined", "#c48f51", "#2f434d", "#2b5d69", "#241c25", "#caa973"],
  ["frost", "winter", "light", "fluid", "#036bee", "#4a3fa4", "#c650a0", "#fefefd", "#364a62"],
  ["slate", "dim", "dark", "compact", "#8fdb8a", "#ed7a67", "#cb91d6", "#282e3a", "#b9d1da"],
  ["fjord", "nord", "light", "calm", "#5680a5", "#7e9abf", "#94bac0", "#edf0f3", "#2d333d"],
  ["afterglow", "sunset", "dark", "fluid", "#e3855e", "#eb6e9f", "#b987e5", "#131c23", "#a9c0d4"],
  ["latte", "caramellatte", "light", "soft", "#030f0e", "#3d1515", "#97482b", "#fef7ed", "#71280c"],
  ["deep-tide", "abyss", "dark", "compact", "#a9ef0e", "#c2b4ec", "#62574f", "#031e29", "#fdd9b0"],
  ["linen", "silk", "light", "refined", "#1c2832", "#25253a", "#35292d", "#f7f5f3", "#464340"],
];

window.couiThemeCatalog = (() => {
  // Badge/control/card radii, stroke, height, padding, type size, shadow,
  // and the fast/normal/moderate transition durations in milliseconds.
  // `balanced` is the kit's own defaults (CoreTypography.coui.bodyMedium is
  // 14px): the CoUI theme must not move anything. Other profiles state their
  // body size against that 14px base.
  const profiles = {
    balanced: [6, 10, 16, 1, 40, 16, 14, 1, 150, 200, 300],
    compact: [3, 6, 10, 1, 36, 12, 12, .4, 90, 140, 200],
    soft: [12, 16, 24, 1, 44, 20, 14, .7, 180, 250, 360],
    bold: [5, 8, 14, 2, 44, 18, 14, 1.5, 100, 170, 240],
    angular: [0, 2, 4, 2, 38, 14, 13, .2, 70, 110, 170],
    calm: [8, 12, 20, 1, 42, 20, 14, .5, 200, 280, 380],
    fluid: [12, 18, 22, 1, 42, 16, 13, .8, 120, 190, 260],
    refined: [4, 8, 14, 1, 42, 18, 15, .6, 160, 240, 320],
    minimal: [1, 3, 6, 1, 36, 12, 13, 0, 60, 100, 140],
  };
  const keys = ['radius-6','radius-10','radius-16','stroke-width-1','size-40','space-16',
    'text-body-medium-size','shadow-strength','duration-150','duration-200','duration-300'];
  const custom = Object.create(null);
  const aliases = Object.create(null);
  const profileIds = {coui:'balanced', ocean:'fluid', forest:'calm', violet:'refined', rose:'soft',
    'ocean-breeze':'fluid', woodland:'calm', 'golden-sunset':'bold'};
  const channels = value => value.slice(1).match(/../g).map(part => parseInt(part, 16));
  const mix = (a, b, weight) => {
    const to = channels(b);
    return '#' + channels(a).map((v, i) => Math.round(v * (1-weight) + to[i]*weight).toString(16).padStart(2,'0')).join('');
  };
  const foreground = hex => {
    const [r,g,b] = channels(hex).map(v => v/255 <= .04045 ? v/3294.6 : ((v/255+.055)/1.055)**2.4);
    return .2126*r+.7152*g+.0722*b > .179 ? '#000000' : '#ffffff';
  };
  function brand(primary, secondary, tertiary, neutral) {
    const onPrimary = foreground(primary);
    return {primary, secondary, tertiary, 'on-primary':onPrimary, 'on-secondary':foreground(secondary),
      'on-tertiary':foreground(tertiary), 'primary-hover':mix(primary,onPrimary,.08),
      'primary-pressed':mix(primary,onPrimary,.15), 'focus-ring':primary,
      'inverse-surface':neutral, 'inverse-on-surface':foreground(neutral)};
  }
  for (const [id, previous, mode, profile, primary, secondary, tertiary, surface, ink] of couiPaletteRows) {
    aliases[previous] = id;
    profileIds[id] = profile;
    const tile = mix(surface,ink,.045);
    const line = mix(surface,ink,.25);
    custom[id] = {mode, values:{...brand(primary,secondary,tertiary,ink), surface,
      'surface-container':tile, 'surface-container-high':mix(surface,ink,.09),
      'on-surface':ink, 'on-surface-variant':mix(ink,surface,.28), 'outline-variant':line,
      'surface-container-lowest':surface, 'surface-container-low':tile, 'surface-bright':tile,
      'surface-raised':tile, 'on-surface-subtle':mix(ink,surface,.34), 'outline-subtle':line}};
  }
  function measures(id) {
    const family = id.replace(/-(light|dark)$/, '');
    const profile = profiles[profileIds[family] || 'balanced'];
    return Object.fromEntries(keys.map((key,index) => [key,profile[index]]));
  }
  function cssValue(key, value) {
    if (typeof value === 'string') return channels(value).join(' ');
    if (key.startsWith('duration-')) return 'calc(' + value + 'ms * var(--coui-transition-motion-factor, 1))';
    return value + (key === 'shadow-strength' ? '' : 'px');
  }
  return {custom, aliases, measures, brand, cssValue};
})();
