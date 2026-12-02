import React from "react";

const ACCENTS = {
  amber: {
    card: "border-[#F59E0B]/25",
    badge: "border-[#F59E0B]/40 bg-[#F59E0B]/10 text-[#FCD34D]",
    icon: "text-[#F59E0B]",
    box: "border-[#F59E0B]/20 bg-[#F59E0B]/[0.04]",
    label: "text-[#FCD34D]",
    dot: "bg-[#F59E0B]",
    button:
      "bg-gradient-to-r from-[#F59E0B] to-[#D97706] text-[#070B14] shadow-[0_0_35px_-8px_rgba(245,158,11,0.75)] hover:shadow-[0_0_45px_-6px_rgba(245,158,11,0.9)]",
  },
  cyan: {
    card: "border-[#38BDF8]/25",
    badge: "border-[#38BDF8]/40 bg-[#38BDF8]/10 text-[#7DD3FC]",
    icon: "text-[#38BDF8]",
    box: "border-[#38BDF8]/20 bg-[#38BDF8]/[0.04]",
    label: "text-[#7DD3FC]",
    dot: "bg-[#38BDF8]",
    button:
      "bg-gradient-to-r from-[#38BDF8] to-[#0EA5E9] text-[#04121F] shadow-[0_0_35px_-8px_rgba(56,189,248,0.75)] hover:shadow-[0_0_45px_-6px_rgba(56,189,248,0.9)]",
  },
};

export default function MobileCodeCard({
  accent = "amber",
  icon,
  title,
  description,
  expectations = [],
  action,
}) {
  const tone = ACCENTS[accent] || ACCENTS.amber;

  return (
    <div className={`flex flex-col rounded-3xl border ${tone.card} bg-[#0B1220]/80 p-6 backdrop-blur-sm`}>
      <div className="mb-4 flex items-start justify-between gap-3">
        <div className="flex items-center gap-3">
          <span className={`flex h-11 w-11 items-center justify-center rounded-2xl border ${tone.card} bg-white/[0.03] ${tone.icon}`}>
            {icon}
          </span>
          <h2 className="text-lg font-black leading-tight text-white">{title}</h2>
        </div>
        <span className={`shrink-0 rounded-full border px-2.5 py-1 text-[10px] font-black uppercase tracking-wider ${tone.badge}`}>
          Free · $0
        </span>
      </div>

      <p className="text-sm leading-6 text-slate-400">{description}</p>

      <div className={`mt-5 rounded-2xl border p-4 ${tone.box}`}>
        <p className={`mb-2 text-[11px] font-black uppercase tracking-[0.18em] ${tone.label}`}>
          What to expect
        </p>
        <ul className="space-y-1.5">
          {expectations.map((item) => (
            <li key={item} className="flex gap-2 text-[13px] leading-5 text-slate-300">
              <span className={`mt-[7px] h-1.5 w-1.5 shrink-0 rounded-full ${tone.dot}`} />
              <span>{item}</span>
            </li>
          ))}
        </ul>
      </div>

      <div className="mt-auto pt-6">
        <button
          type="button"
          onClick={action?.onClick}
          className={`flex w-full items-center justify-center gap-2 rounded-[18px] px-5 py-3.5 text-sm font-black uppercase tracking-wide transition-all duration-200 active:scale-[0.98] ${tone.button}`}
        >
          {action?.icon}
          {action?.label}
        </button>
        {action?.note && <p className="mt-2 text-center text-[11px] text-slate-500">{action.note}</p>}
      </div>
    </div>
  );
}