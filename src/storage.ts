import { useEffect, useState } from 'react';
import type { GameState } from './types';

const SAVE_KEY = 'focus-up-save-v2';

export const INITIAL_GAME: GameState = {
  coins: 0,
  focusMinutes: 0,
  completedSessions: 0,
  ownedItemIds: ['field-scarf'],
  equipped: {
    head: null,
    neck: 'field-scarf',
    body: null,
    accessory: null,
  },
  currentQuest: '',
  sessionLog: {},
  unlockedAchievementIds: [],
  speciesId: null,
  soundEnabled: true,
};

export function usePersistentGame() {
  const [game, setGame] = useState<GameState>(() => {
    try {
      const saved = window.localStorage.getItem(SAVE_KEY);

      if (!saved) {
        return migrateLegacySave();
      }

      return normalizeGame(JSON.parse(saved));
    } catch {
      return INITIAL_GAME;
    }
  });

  useEffect(() => {
    window.localStorage.setItem(SAVE_KEY, JSON.stringify(game));
  }, [game]);

  return [game, setGame] as const;
}

function migrateLegacySave(): GameState {
  try {
    const legacy = window.localStorage.getItem('focus-up-save-v1');
    if (!legacy) {
      return INITIAL_GAME;
    }
    return normalizeGame(JSON.parse(legacy));
  } catch {
    return INITIAL_GAME;
  }
}

export function normalizeGame(value: Partial<GameState>): GameState {
  const ownedItemIds = Array.isArray(value.ownedItemIds) ? value.ownedItemIds : INITIAL_GAME.ownedItemIds;
  const equipped = {
    ...INITIAL_GAME.equipped,
    ...(typeof value.equipped === 'object' && value.equipped !== null ? value.equipped : {}),
  };
  const sessionLog =
    typeof value.sessionLog === 'object' && value.sessionLog !== null ? value.sessionLog : INITIAL_GAME.sessionLog;
  const unlockedAchievementIds = Array.isArray(value.unlockedAchievementIds)
    ? value.unlockedAchievementIds
    : INITIAL_GAME.unlockedAchievementIds;

  return {
    coins: typeof value.coins === 'number' ? value.coins : INITIAL_GAME.coins,
    focusMinutes: typeof value.focusMinutes === 'number' ? value.focusMinutes : INITIAL_GAME.focusMinutes,
    completedSessions:
      typeof value.completedSessions === 'number' ? value.completedSessions : INITIAL_GAME.completedSessions,
    ownedItemIds: ownedItemIds.includes('field-scarf') ? ownedItemIds : ['field-scarf', ...ownedItemIds],
    equipped,
    currentQuest: typeof value.currentQuest === 'string' ? value.currentQuest : INITIAL_GAME.currentQuest,
    sessionLog,
    unlockedAchievementIds,
    speciesId: typeof value.speciesId === 'string' ? value.speciesId : INITIAL_GAME.speciesId,
    soundEnabled: typeof value.soundEnabled === 'boolean' ? value.soundEnabled : INITIAL_GAME.soundEnabled,
  };
}
