export type TimerStatus = 'idle' | 'running' | 'paused' | 'finished';
export type Slot = 'head' | 'neck' | 'body' | 'accessory';

export type ClothingItem = {
  id: string;
  name: string;
  slot: Slot;
  cost: number;
  color: string;
  accent: string;
};

export type Equipped = Record<Slot, string | null>;

export type Palette = {
  primary: string;
  secondary: string;
  accent: string;
  shadow: string;
};

export type FinalForm = {
  id: string;
  name: string;
  title: string;
  caption: string;
  palette: Palette;
};

export type Achievement = {
  id: string;
  name: string;
  description: string;
  check: (game: GameState) => boolean;
};

export type GameState = {
  coins: number;
  focusMinutes: number;
  completedSessions: number;
  ownedItemIds: string[];
  equipped: Equipped;
  currentQuest: string;
  sessionLog: Record<string, number>;
  unlockedAchievementIds: string[];
  speciesId: string | null;
  soundEnabled: boolean;
};

export type Reward = {
  coins: number;
  minutes: number;
  evolvedTo?: string;
  newAchievementIds: string[];
  readyForSpeciesChoice: boolean;
};
