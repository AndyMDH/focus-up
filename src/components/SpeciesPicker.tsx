import { FINAL_FORMS } from '../gameData';

type SpeciesPickerProps = {
  onChoose: (id: string) => void;
};

export function SpeciesPicker({ onChoose }: SpeciesPickerProps) {
  return (
    <section className="species-picker" aria-label="Choose your guardian's form">
      <div className="section-heading">
        <div>
          <p className="eyebrow">Final bloom</p>
          <h2>Choose your guardian</h2>
        </div>
      </div>
      <p className="species-caption">
        Your companion has reached its final form. Pick the look that fits it best — this is a style choice only,
        every form is equally strong.
      </p>
      <div className="species-grid">
        {FINAL_FORMS.map((form) => (
          <button key={form.id} type="button" className="species-card" onClick={() => onChoose(form.id)}>
            <span
              className="species-swatch"
              style={{ backgroundColor: form.palette.primary, borderColor: form.palette.accent }}
            />
            <h3>{form.name}</h3>
            <p>{form.caption}</p>
          </button>
        ))}
      </div>
    </section>
  );
}
