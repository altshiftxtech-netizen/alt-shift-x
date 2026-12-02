import React from "react";
import { Share, MoreVertical } from "lucide-react";
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogDescription,
} from "@/components/ui/dialog";

// Shown when the browser never fired beforeinstallprompt (iOS Safari, desktop
// browsers) so the visitor still gets exact steps to add the app.
export default function InstallInstructionsModal({ open, onOpenChange, isIOS }) {
  const steps = isIOS
    ? [
        "Tap the Share icon in Safari's toolbar.",
        "Scroll the share sheet and choose “Add to Home Screen”.",
        "Tap “Add” — the app opens full screen, no browser chrome.",
      ]
    : [
        "Open your browser menu (⋮ or ⋯).",
        "Choose “Install app” or “Add to Home screen”.",
        "Confirm — the app opens full screen from your home screen.",
      ];

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="max-w-md border-[#38BDF8]/30 bg-[#070B14] text-slate-100">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2 text-lg font-black">
            {isIOS ? <Share className="h-5 w-5 text-[#38BDF8]" /> : <MoreVertical className="h-5 w-5 text-[#38BDF8]" />}
            Add to Home Screen
          </DialogTitle>
          <DialogDescription className="text-slate-400">
            {isIOS
              ? "iOS Safari installs apps through the Share sheet."
              : "Your browser installs apps through its own menu."}
          </DialogDescription>
        </DialogHeader>
        <ol className="space-y-3 pt-1">
          {steps.map((step, i) => (
            <li key={step} className="flex gap-3 text-sm text-slate-300">
              <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full border border-[#38BDF8]/40 bg-[#38BDF8]/10 text-xs font-black text-[#7DD3FC]">
                {i + 1}
              </span>
              <span className="leading-6">{step}</span>
            </li>
          ))}
        </ol>
      </DialogContent>
    </Dialog>
  );
}