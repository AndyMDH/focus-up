import type { Achievement, ClothingItem, FinalForm, GameState } from './types';

export const PRESETS = [5, 25, 45, 60];

export const STAGES = [
  {
    name: 'Dewdrop Sprout',
    title: 'Grove seed',
    minMinutes: 0,
    caption: 'A tiny companion with sleepy leaf magic.',
  },
  {
    name: 'Mosslight Scout',
    title: 'Forest wanderer',
    minMinutes: 40,
    caption: 'Small steps turned into a brave little trail.',
  },
  {
    name: 'Lanternleaf Mage',
    title: 'Cozy spellcaster',
    minMinutes: 140,
    caption: 'Warm focus gathers into a brighter spell.',
  },
  {
    name: 'Starlit Guardian',
    title: 'Grove keeper',
    minMinutes: 320,
    caption: 'The grove glows when deep work is protected.',
  },
] as const;

export const FINAL_STAGE_INDEX = STAGES.length - 1;

// Chosen once a player reaches the final stage — a cosmetic branch, not a
// stat difference, so nobody feels they "picked wrong."
export const FINAL_FORMS: FinalForm[] = [
  {
    id: 'starlit',
    name: 'Starlit Guardian',
    title: 'Grove keeper',
    caption: 'The grove glows when deep work is protected.',
    palette: { primary: '#496f52', secondary: '#685d95', accent: '#f3bd45', shadow: '#334f3b' },
  },
  {
    id: 'ember',
    name: 'Emberheart Guardian',
    title: 'Warm-hearth keeper',
    caption: 'Focus banked like embers, steady and warm.',
    palette: { primary: '#6f4a37', secondary: '#d8703f', accent: '#ffd79a', shadow: '#4a2f22' },
  },
  {
    id: 'tide',
    name: 'Tideglass Guardian',
    title: 'Calm-water keeper',
    caption: 'Each session smooths the grove like tide over glass.',
    palette: { primary: '#355a6f', secondary: '#5ea8c9', accent: '#dff3fb', shadow: '#233d4d' },
  },
];

export const CLOTHES: ClothingItem[] = [
  {
    id: 'field-scarf',
    name: 'Field Scarf',
    slot: 'neck',
    cost: 0,
    color: '#d9a94f',
    accent: '#6b4b2a',
  },
  {
    id: 'berry-scarf',
    name: 'Berry Scarf',
    slot: 'neck',
    cost: 14,
    color: '#c84f5f',
    accent: '#ffd6c9',
  },
  {
    id: 'mushroom-cap',
    name: 'Mushroom Cap',
    slot: 'head',
    cost: 24,
    color: '#d85d4f',
    accent: '#fff2cf',
  },
  {
    id: 'flower-crown',
    name: 'Flower Crown',
    slot: 'head',
    cost: 32,
    color: '#78b85a',
    accent: '#f6c0d5',
  },
  {
    id: 'leaf-cape',
    name: 'Leaf Cape',
    slot: 'body',
    cost: 42,
    color: '#5c9f68',
    accent: '#bedb76',
  },
  {
    id: 'acorn-satchel',
    name: 'Acorn Satchel',
    slot: 'accessory',
    cost: 48,
    color: '#9b6437',
    accent: '#f1c978',
  },
  {
    id: 'moon-cloak',
    name: 'Moon Cloak',
    slot: 'body',
    cost: 68,
    color: '#5268a7',
    accent: '#d8e7ff',
  },
  {
    id: 'star-wand',
    name: 'Star Wand',
    slot: 'accessory',
    cost: 86,
    color: '#f3bd45',
    accent: '#fff1a8',
  },
];

// Cumulative-total achievements only — nothing tracks consecutive days, so
// taking a weekend off never costs anyone progress.
export const ACHIEVEMENTS: Achievement[] = [
  {
    id: 'first-session',
    name: 'First Light',
    description: 'Complete your first focus session.',
    check: (g) => g.completedSessions >= 1,
  },
  {
    id: 'ten-sessions',
    name: 'Steady Hands',
    description: 'Complete 10 focus sessions, any pace.',
    check: (g) => g.completedSessions >= 10,
  },
  {
    id: 'fifty-sessions',
    name: 'Grove Regular',
    description: 'Complete 50 focus sessions, any pace.',
    check: (g) => g.completedSessions >= 50,
  },
  {
    id: 'hundred-minutes',
    name: 'Century of Calm',
    description: 'Bank 100 total focus minutes.',
    check: (g) => g.focusMinutes >= 100,
  },
  {
    id: 'thousand-minutes',
    name: 'Thousand-Minute Grove',
    description: 'Bank 1,000 total focus minutes.',
    check: (g) => g.focusMinutes >= 1000,
  },
  {
    id: 'final-form',
    name: 'Fully Bloomed',
    description: "Reach your companion's final evolution.",
    check: (g) => g.focusMinutes >= STAGES[FINAL_STAGE_INDEX].minMinutes,
  },
  {
    id: 'wardrobe-collector',
    name: 'Cozy Collector',
    description: 'Own 5 wardrobe pieces.',
    check: (g) => g.ownedItemIds.length >= 5,
  },
  {
    id: 'wardrobe-complete',
    name: 'Full Wardrobe',
    description: 'Own every wardrobe piece.',
    check: (g) => CLOTHES.every((item) => g.ownedItemIds.includes(item.id)),
  },
];

export function getStage(focusMinutes: number) {
  const index = STAGES.reduce((activeIndex, stage, stageIndex) => {
    return focusMinutes >= stage.minMinutes ? stageIndex : activeIndex;
  }, 0);

  return {
    index,
    stage: STAGES[index],
  };
}

export function getEvolutionProgress(focusMinutes: number, stageIndex: number) {
  const current = STAGES[stageIndex];
  const next = STAGES[stageIndex + 1];

  if (!next) {
    return 100;
  }

  const span = next.minMinutes - current.minMinutes;
  const completed = focusMinutes - current.minMinutes;

  return Math.min(100, Math.max(0, Math.round((completed / span) * 100)));
}

export function getReward(minutes: number) {
  return Math.max(6, minutes * 2 + (minutes >= 25 ? 5 : 0));
}

export function formatTime(totalSeconds: number) {
  const minutes = Math.floor(totalSeconds / 60);
  const seconds = totalSeconds % 60;

  return `${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')}`;
}

export function formatSlot(slot: ClothingItem['slot']) {
  return slot[0].toUpperCase() + slot.slice(1);
}

export function todayKey(date = new Date()) {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
}

export function getFinalForm(speciesId: string | null): FinalForm {
  return FINAL_FORMS.find((form) => form.id === speciesId) ?? FINAL_FORMS[0];
}

export function getDisplayStage(stageIndex: number, speciesId: string | null) {
  if (stageIndex === FINAL_STAGE_INDEX) {
    const form = getFinalForm(speciesId);
    return { name: form.name, title: form.title, caption: form.caption };
  }
  const stage = STAGES[stageIndex];
  return { name: stage.name, title: stage.title, caption: stage.caption };
}

export function newlyUnlockedAchievements(game: GameState): string[] {
  return ACHIEVEMENTS.filter(
    (achievement) => !game.unlockedAchievementIds.includes(achievement.id) && achievement.check(game),
  ).map((achievement) => achievement.id);
}
