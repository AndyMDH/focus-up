import { useEffect, useRef, useState } from 'react';
import type { CSSProperties } from 'react';

type Particle = {
  id: number;
  angle: number;
  distance: number;
  color: string;
  delay: number;
};

type ParticlesProps = {
  trigger: number;
  colors?: string[];
};

const DEFAULT_COLORS = ['#f4c95d', '#8fc777', '#d77f74', '#685d95', '#f6c0d5'];

export function Particles({ trigger, colors = DEFAULT_COLORS }: ParticlesProps) {
  const [particles, setParticles] = useState<Particle[]>([]);
  const idRef = useRef(0);

  useEffect(() => {
    if (trigger === 0) {
      return;
    }

    const burst = Array.from({ length: 18 }, () => {
      idRef.current += 1;
      return {
        id: idRef.current,
        angle: Math.random() * 360,
        distance: 60 + Math.random() * 60,
        color: colors[Math.floor(Math.random() * colors.length)],
        delay: Math.random() * 80,
      };
    });

    setParticles(burst);
    const timeout = window.setTimeout(() => setParticles([]), 900);
    return () => window.clearTimeout(timeout);
    // colors is stable in practice; only the trigger should restart the burst
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [trigger]);

  if (particles.length === 0) {
    return null;
  }

  return (
    <div className="particle-burst" aria-hidden="true">
      {particles.map((particle) => (
        <span
          key={particle.id}
          className="particle"
          style={
            {
              '--angle': `${particle.angle}deg`,
              '--distance': `${particle.distance}px`,
              '--delay': `${particle.delay}ms`,
              backgroundColor: particle.color,
            } as CSSProperties
          }
        />
      ))}
    </div>
  );
}
