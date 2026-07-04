import { Check, Coins, Pause, Play, RotateCcw, Share2, ShoppingBag, Sparkles, Timer, Volume2, VolumeX, X } from 'lucide-react';
import { useEffect, useMemo, useRef, useState } from 'react';
import { AchievementsPanel } from './components/AchievementsPanel';
import { HistoryHeatmap } from './components/HistoryHeatmap';
import { Particles } from './components/Particles';
import { PixelCompanion } from './components/PixelCompanion';
import { SpeciesPicker } from './components/SpeciesPicker';
import {
  ACHIEVEMENTS,
  CLOTHES,
  FINAL_STAGE_INDEX,
  PRESETS,
  formatSlot,
  formatTime,
  getDisplayStage,
  getEvolutionProgress,
  getFinalForm,
  getReward,
  getStage,
  newlyUnlockedAchievements,
  todayKey,
} from './gameData';
import { shareCompanionCard } from './shareCard';
import { playAchievementSound, playCoinSound, playLevelUpSound } from './sound';
import { INITIAL_GAME, usePersistentGame } from './storage';
import type { ClothingItem, GameState, Reward, TimerStatus } from './types';

function App() {
  const [game, setGame] = usePersistentGame();
  const [selectedMinutes, setSelectedMinutes] = useState(25);
  const [activeMinutes, setActiveMinutes] = useState(25);
  const [remainingSeconds, setRemainingSeconds] = useState(selectedMinutes * 60);
  const [status, setStatus] = useState<TimerStatus>('idle');
  const [endsAt, setEndsAt] = useState<number | null>(null);
  const [lastReward, setLastReward] = useState<Reward | null>(null);
  const [burstTrigger, setBurstTrigger] = useState(0);
  const companionCanvasRef = useRef<HTMLCanvasElement | null>(null);

  const currentStage = useMemo(() => getStage(game.focusMinutes), [game.focusMinutes]);
  const displayStage = useMemo(
    () => getDisplayStage(currentStage.index, game.speciesId),
    [currentStage.index, game.speciesId],
  );
  const nextStage = currentStage.index < FINAL_STAGE_INDEX ? getDisplayStage(currentStage.index + 1, game.speciesId) : undefined;
  const palette = useMemo(() => getFinalForm(game.speciesId).palette, [game.speciesId]);
  const ownedItems = useMemo(() => new Set(game.ownedItemIds), [game.ownedItemIds]);
  const progress = getEvolutionProgress(game.focusMinutes, currentStage.index);
  const canClaim = status === 'finished';
  const isRunning = status === 'running';
  const needsSpeciesChoice = currentStage.index === FINAL_STAGE_INDEX && !game.speciesId;

  useEffect(() => {
    if (status === 'running' || status === 'finished') {
      return;
    }

    setRemainingSeconds(selectedMinutes * 60);
  }, [selectedMinutes, status]);

  useEffect(() => {
    if (status !== 'running' || endsAt === null) {
      return;
    }

    const tick = () => {
      const nextRemaining = Math.max(0, Math.ceil((endsAt - Date.now()) / 1000));
      setRemainingSeconds(nextRemaining);

      if (nextRemaining === 0) {
        setStatus('finished');
        setEndsAt(null);
      }
    };

    tick();
    const interval = window.setInterval(tick, 250);
    return () => window.clearInterval(interval);
  }, [endsAt, status]);

  const chooseDuration = (minutes: number) => {
    if (status === 'running') {
      return;
    }

    setSelectedMinutes(minutes);
    setActiveMinutes(minutes);
    setStatus('idle');
    setEndsAt(null);
    setLastReward(null);
  };

  const startTimer = () => {
    const secondsToRun = remainingSeconds > 0 ? remainingSeconds : selectedMinutes * 60;

    if (status === 'idle') {
      setActiveMinutes(selectedMinutes);
    }

    setRemainingSeconds(secondsToRun);
    setEndsAt(Date.now() + secondsToRun * 1000);
    setStatus('running');
    setLastReward(null);
  };

  const pauseTimer = () => {
    if (endsAt !== null) {
      setRemainingSeconds(Math.max(0, Math.ceil((endsAt - Date.now()) / 1000)));
    }

    setEndsAt(null);
    setStatus('paused');
  };

  const resetTimer = () => {
    setStatus('idle');
    setEndsAt(null);
    setRemainingSeconds(selectedMinutes * 60);
    setActiveMinutes(selectedMinutes);
    setLastReward(null);
  };

  const claimFocus = () => {
    if (!canClaim) {
      return;
    }

    const before = getStage(game.focusMinutes);
    const rewardCoins = getReward(activeMinutes);
    const nextFocusMinutes = game.focusMinutes + activeMinutes;
    const after = getStage(nextFocusMinutes);
    const todaysKey = todayKey();

    const proposedGame: GameState = {
      ...game,
      coins: game.coins + rewardCoins,
      focusMinutes: nextFocusMinutes,
      completedSessions: game.completedSessions + 1,
      sessionLog: {
        ...game.sessionLog,
        [todaysKey]: (game.sessionLog[todaysKey] ?? 0) + activeMinutes,
      },
    };

    const newAchievementIds = newlyUnlockedAchievements(proposedGame);
    const finalGame: GameState = {
      ...proposedGame,
      unlockedAchievementIds: [...proposedGame.unlockedAchievementIds, ...newAchievementIds],
    };

    setGame(finalGame);

    const evolvedTo = after.index > before.index ? getDisplayStage(after.index, finalGame.speciesId).name : undefined;

    setLastReward({
      coins: rewardCoins,
      minutes: activeMinutes,
      evolvedTo,
      newAchievementIds,
      readyForSpeciesChoice: after.index === FINAL_STAGE_INDEX && before.index < FINAL_STAGE_INDEX,
    });

    if (game.soundEnabled) {
      if (evolvedTo) {
        playLevelUpSound();
      } else {
        playCoinSound();
      }
      if (newAchievementIds.length > 0) {
        window.setTimeout(() => playAchievementSound(), 260);
      }
    }
    setBurstTrigger((value) => value + 1);

    setStatus('idle');
    setEndsAt(null);
    setRemainingSeconds(selectedMinutes * 60);
    setActiveMinutes(selectedMinutes);
  };

  const updateQuest = (currentQuest: string) => {
    setGame((current) => ({ ...current, currentQuest }));
  };

  const chooseSpecies = (speciesId: string) => {
    setGame((current) => ({ ...current, speciesId }));
    if (game.soundEnabled) {
      playAchievementSound();
    }
  };

  const toggleSound = () => {
    setGame((current) => ({ ...current, soundEnabled: !current.soundEnabled }));
  };

  const handleShare = async () => {
    if (!companionCanvasRef.current || !lastReward?.evolvedTo) {
      return;
    }

    await shareCompanionCard({
      companionCanvas: companionCanvasRef.current,
      title: displayStage.name,
      subtitle: `Evolved after ${game.focusMinutes} focus minutes`,
      caption: displayStage.caption,
    });
  };

  const buyOrEquip = (item: ClothingItem) => {
    const isOwned = ownedItems.has(item.id);
    const isEquipped = game.equipped[item.slot] === item.id;

    if (isEquipped) {
      setGame((current) => ({
        ...current,
        equipped: {
          ...current.equipped,
          [item.slot]: item.slot === 'neck' ? 'field-scarf' : null,
        },
      }));
      return;
    }

    if (isOwned) {
      setGame((current) => ({
        ...current,
        equipped: {
          ...current.equipped,
          [item.slot]: item.id,
        },
      }));
      return;
    }

    if (game.coins < item.cost) {
      return;
    }

    setGame((current) => ({
      ...current,
      coins: current.coins - item.cost,
      ownedItemIds: [...current.ownedItemIds, item.id],
      equipped: {
        ...current.equipped,
        [item.slot]: item.id,
      },
    }));
  };

  const resetProgress = () => {
    const confirmed = window.confirm('Start a new local save?');

    if (!confirmed) {
      return;
    }

    setGame(INITIAL_GAME);
    setLastReward(null);
    resetTimer();
  };

  return (
    <main className="app-shell">
      <header className="topbar">
        <div>
          <p className="eyebrow">Focus Up</p>
          <h1>{displayStage.name}</h1>
        </div>
        <div className="topbar-actions">
          <button
            type="button"
            className="sound-toggle"
            onClick={toggleSound}
            aria-label={game.soundEnabled ? 'Mute sound' : 'Unmute sound'}
          >
            {game.soundEnabled ? <Volume2 size={18} aria-hidden="true" /> : <VolumeX size={18} aria-hidden="true" />}
          </button>
          <div className="coin-pill" aria-label={`${game.coins} coins`}>
            <Coins size={20} aria-hidden="true" />
            <span>{game.coins}</span>
          </div>
        </div>
      </header>

      <section className="hero-grid" aria-label="Focus companion">
        <div className="companion-panel">
          <div className="canvas-wrap">
            <PixelCompanion
              ref={companionCanvasRef}
              stageIndex={currentStage.index}
              equipped={game.equipped}
              palette={palette}
            />
            <Particles trigger={burstTrigger} />
          </div>
          <div className="evolution-row">
            <div>
              <span className="stage-title">{displayStage.title}</span>
              <p>{displayStage.caption}</p>
            </div>
            <Sparkles size={22} aria-hidden="true" />
          </div>
          <div className="progress-block" aria-label={nextStage ? `Evolution progress ${progress}%` : 'Final evolution'}>
            <div className="progress-label">
              <span>{nextStage ? 'Next evolution' : 'Final form'}</span>
              <span>{nextStage ? `${progress}%` : '100%'}</span>
            </div>
            <div className="progress-track">
              <div className="progress-fill" style={{ width: `${nextStage ? progress : 100}%` }} />
            </div>
          </div>
        </div>

        <section className="timer-panel" aria-label="Focus timer">
          <div className="quest-field">
            <label htmlFor="quest">Quest</label>
            <input
              id="quest"
              value={game.currentQuest}
              onChange={(event) => updateQuest(event.target.value)}
              maxLength={48}
              placeholder="Write the next scene"
            />
          </div>

          <div className="duration-tabs" role="group" aria-label="Focus length">
            {PRESETS.map((minutes) => (
              <button
                key={minutes}
                type="button"
                className={selectedMinutes === minutes ? 'is-selected' : ''}
                onClick={() => chooseDuration(minutes)}
                disabled={status === 'running'}
              >
                {minutes}m
              </button>
            ))}
          </div>

          <div className="timer-readout" aria-live="polite">
            <Timer size={28} aria-hidden="true" />
            <span>{formatTime(remainingSeconds)}</span>
          </div>

          <div className="timer-actions">
            {isRunning ? (
              <button type="button" className="primary-action" onClick={pauseTimer}>
                <Pause size={20} aria-hidden="true" />
                Pause
              </button>
            ) : (
              <button type="button" className="primary-action" onClick={startTimer} disabled={canClaim}>
                <Play size={20} aria-hidden="true" />
                {status === 'paused' ? 'Resume' : 'Start'}
              </button>
            )}
            <button type="button" className="ghost-action" onClick={resetTimer}>
              <RotateCcw size={18} aria-hidden="true" />
              Reset
            </button>
          </div>

          <button type="button" className="claim-action" onClick={claimFocus} disabled={!canClaim}>
            <Coins size={18} aria-hidden="true" />
            Claim {getReward(activeMinutes)} coins
          </button>
        </section>
      </section>

      {needsSpeciesChoice && <SpeciesPicker onChoose={chooseSpecies} />}

      {lastReward && (
        <section className="reward-banner" role="status" aria-live="polite">
          <div>
            <strong>+{lastReward.coins} coins</strong>
            <span>{lastReward.minutes} minutes banked</span>
            {lastReward.newAchievementIds.map((id) => {
              const achievement = ACHIEVEMENTS.find((entry) => entry.id === id);
              return achievement ? <p key={id}>Achievement unlocked: {achievement.name}</p> : null;
            })}
          </div>
          {lastReward.evolvedTo && (
            <div className="reward-evolution">
              <p>Evolved into {lastReward.evolvedTo}</p>
              <button type="button" className="share-action" onClick={handleShare}>
                <Share2 size={16} aria-hidden="true" />
                Share
              </button>
            </div>
          )}
        </section>
      )}

      <AchievementsPanel unlockedIds={game.unlockedAchievementIds} />

      <HistoryHeatmap sessionLog={game.sessionLog} />

      <section className="wardrobe-section" aria-label="Wardrobe shop">
        <div className="section-heading">
          <div>
            <p className="eyebrow">Wardrobe</p>
            <h2>Cozy gear</h2>
          </div>
          <button type="button" className="reset-link" onClick={resetProgress}>
            <X size={16} aria-hidden="true" />
            New save
          </button>
        </div>

        <div className="shop-grid">
          {CLOTHES.map((item) => {
            const isOwned = ownedItems.has(item.id);
            const isEquipped = game.equipped[item.slot] === item.id;
            const canBuy = game.coins >= item.cost;
            const buttonLabel = isEquipped ? 'Remove' : isOwned ? 'Equip' : `Buy ${item.cost}`;

            return (
              <article className="shop-card" key={item.id}>
                <div className="item-meta">
                  <span className="item-swatch" style={{ backgroundColor: item.color, borderColor: item.accent }} />
                  <div>
                    <h3>{item.name}</h3>
                    <p>{formatSlot(item.slot)}</p>
                  </div>
                </div>
                <button
                  type="button"
                  className={isEquipped ? 'equipped-action' : 'shop-action'}
                  onClick={() => buyOrEquip(item)}
                  disabled={!isOwned && !canBuy}
                  aria-label={`${buttonLabel} ${item.name}`}
                >
                  {isEquipped ? (
                    <Check size={18} aria-hidden="true" />
                  ) : isOwned ? (
                    <ShoppingBag size={18} aria-hidden="true" />
                  ) : (
                    <Coins size={18} aria-hidden="true" />
                  )}
                  {buttonLabel}
                </button>
              </article>
            );
          })}
        </div>
      </section>
    </main>
  );
}

export default App;
