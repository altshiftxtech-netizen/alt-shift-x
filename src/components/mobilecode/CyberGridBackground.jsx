import React from "react";

// Deep-space backdrop for the Mobile Code Gateway: two radial glows plus an
// animated perspective grid that recedes toward the horizon.
export default function CyberGridBackground() {
  return (
    <div className="pointer-events-none absolute inset-0 overflow-hidden" aria-hidden="true">
      <div className="absolute -left-32 -top-40 h-[32rem] w-[32rem] rounded-full bg-[#F59E0B]/20 blur-[120px]" />
      <div className="absolute -right-40 top-1/4 h-[34rem] w-[34rem] rounded-full bg-[#38BDF8]/20 blur-[130px]" />
      <div className="absolute inset-x-0 bottom-0 h-2/3 [perspective:700px]">
        <div className="mobilecode-grid" />
      </div>
      <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_50%_0%,rgba(56,189,248,0.08),transparent_60%)]" />
    </div>
  );
}