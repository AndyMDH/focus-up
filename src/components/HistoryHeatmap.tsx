import { useMemo } from 'react';
import { todayKey } from '../gameData';

type HistoryHeatmapProps = {
  sessionLog: Record<string, number>;
  weeks?: number;
};

const DAY_MS = 24 * 60 * 60 * 1000;

export function HistoryHeatmap({ sessionLog, weeks = 12 }: HistoryHeatmapProps) {
  const days = useMemo(() => buildDayRange(weeks), [weeks]);
  const totalDaysFocused = useMemo(
    () => Object.values(sessionLog).filter((minutes) => minutes > 0).length,
    [sessionLog],
  );

  return (
    <section className="history-section" aria-label="Focus history">
      <div className="section-heading">
        <div>
          <p className="eyebrow">Journey</p>
          <h2>Your focus log</h2>
        </div>
      </div>
      <p className="history-caption">
        {totalDaysFocused > 0
          ? `${totalDaysFocused} day${totalDaysFocused === 1 ? '' : 's'} of focus banked, whenever they happened.`
          : 'Every focused day will light up here, at whatever pace suits you.'}
      </p>
      <div className="heatmap-grid" role="img" aria-label="Calendar of focused days, most recent weeks">
        {days.map((day) => {
          const minutes = sessionLog[day.key] ?? 0;
          return (
            <span
              key={day.key}
              className="heatmap-cell"
              data-level={intensityLevel(minutes)}
              title={`${day.key}: ${minutes > 0 ? `${minutes} min focused` : 'no session'}`}
            />
          );
        })}
      </div>
    </section>
  );
}

function buildDayRange(weeks: number) {
  const totalDays = weeks * 7;
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  const start = new Date(today.getTime() - (totalDays - 1) * DAY_MS);
  const startWeekday = start.getDay();
  const alignedStart = new Date(start.getTime() - startWeekday * DAY_MS);
  const alignedDays = totalDays + startWeekday;

  return Array.from({ length: alignedDays }, (_, index) => {
    const date = new Date(alignedStart.getTime() + index * DAY_MS);
    return { key: todayKey(date), date };
  });
}

function intensityLevel(minutes: number) {
  if (minutes <= 0) return 0;
  if (minutes < 20) return 1;
  if (minutes < 45) return 2;
  if (minutes < 90) return 3;
  return 4;
}
