let audioContext: AudioContext | null = null;

function getContext(): AudioContext | null {
  if (typeof window === 'undefined') {
    return null;
  }
  const AudioContextClass = window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
  if (!AudioContextClass) {
    return null;
  }
  audioContext ??= new AudioContextClass();
  return audioContext;
}

function playTone(frequency: number, startTime: number, duration: number, gainPeak: number, context: AudioContext) {
  const oscillator = context.createOscillator();
  const gain = context.createGain();
  oscillator.type = 'sine';
  oscillator.frequency.value = frequency;
  gain.gain.setValueAtTime(0, startTime);
  gain.gain.linearRampToValueAtTime(gainPeak, startTime + 0.02);
  gain.gain.exponentialRampToValueAtTime(0.001, startTime + duration);
  oscillator.connect(gain);
  gain.connect(context.destination);
  oscillator.start(startTime);
  oscillator.stop(startTime + duration);
}

function playSequence(notes: Array<{ frequency: number; duration: number }>, gainPeak: number) {
  const context = getContext();
  if (!context) {
    return;
  }
  if (context.state === 'suspended') {
    void context.resume();
  }
  let time = context.currentTime;
  for (const note of notes) {
    playTone(note.frequency, time, note.duration, gainPeak, context);
    time += note.duration * 0.85;
  }
}

export function playCoinSound() {
  playSequence(
    [
      { frequency: 880, duration: 0.09 },
      { frequency: 1318.5, duration: 0.14 },
    ],
    0.05,
  );
}

export function playLevelUpSound() {
  playSequence(
    [
      { frequency: 523.25, duration: 0.12 },
      { frequency: 659.25, duration: 0.12 },
      { frequency: 783.99, duration: 0.12 },
      { frequency: 1046.5, duration: 0.28 },
    ],
    0.06,
  );
}

export function playAchievementSound() {
  playSequence(
    [
      { frequency: 698.46, duration: 0.1 },
      { frequency: 880, duration: 0.18 },
    ],
    0.05,
  );
}
