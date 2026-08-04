import { FlaskConical } from "lucide-react";

export function PrototypeBanner() {
  return (
    <div className="flex items-center justify-center gap-2 bg-warning px-4 py-1.5 text-center text-[0.7rem] font-semibold uppercase tracking-[0.14em] text-warning-foreground">
      <FlaskConical className="h-3.5 w-3.5" aria-hidden="true" />
      Academic prototype — fictional data only, not an official government system
    </div>
  );
}

export function PrototypeWatermark() {
  return (
    <div
      aria-hidden="true"
      className="pointer-events-none fixed inset-0 z-40 flex items-center justify-center overflow-hidden select-none"
    >
      <span className="-rotate-[24deg] text-[clamp(2.5rem,11vw,9rem)] font-black uppercase tracking-widest text-foreground/[0.045]">
        Academic Prototype
      </span>
    </div>
  );
}
