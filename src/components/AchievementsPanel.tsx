import { ACHIEVEMENTS } from '../gameData';

type AchievementsPanelProps = {
  unlockedIds: string[];
};

export function AchievementsPanel({ unlockedIds }: AchievementsPanelProps) {
  return (
    <section className="achievements-section" aria-label="Achievements">
      <div className="section-heading">
        <div>
          <p className="eyebrow">Milestones</p>
          <h2>Achievements</h2>
        </div>
        <span className="achievement-count">
          {unlockedIds.length}/{ACHIEVEMENTS.length}
        </span>
      </div>
      <ul className="achievements-grid">
        {ACHIEVEMENTS.map((achievement) => {
          const unlocked = unlockedIds.includes(achievement.id);
          return (
            <li key={achievement.id} className={`achievement-card${unlocked ? ' is-unlocked' : ''}`}>
              <h3>{unlocked ? achievement.name : '???'}</h3>
              <p>{unlocked ? achievement.description : 'Keep focusing to reveal this one.'}</p>
            </li>
          );
        })}
      </ul>
    </section>
  );
}
