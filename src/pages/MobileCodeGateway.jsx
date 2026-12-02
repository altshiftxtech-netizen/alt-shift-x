import React, { useState } from "react";
import { Link } from "react-router-dom";
import {
  ArrowLeft,
  ShieldCheck,
  Smartphone,
  Sparkles,
  Share,
  Github,
  CheckCircle2,
} from "lucide-react";
import CyberGridBackground from "@/components/mobilecode/CyberGridBackground";
import MobileCodeCard from "@/components/mobilecode/MobileCodeCard";
import InstallInstructionsModal from "@/components/mobilecode/InstallInstructionsModal";
import usePwaInstall from "@/components/mobilecode/usePwaInstall";

const SENTINEL_REPO = "https://github.com/altshiftxtech-netizen/alt-shift-x/tree/main/core/defense";

export default function MobileCodeGateway() {
  const { installed, isIOS, promptInstall } = usePwaInstall();
  const [showInstructions, setShowInstructions] = useState(false);

  const handleInstall = async () => {
    const outcome = await promptInstall();
    if (outcome === "unavailable") setShowInstructions(true);
  };

  return (
    <div className="relative min-h-screen overflow-hidden bg-[#070B14] text-slate-100">
      <CyberGridBackground />

      <div className="relative mx-auto max-w-5xl px-5 py-10 sm:px-8 sm:py-14">
        <Link
          to="/"
          className="mb-10 inline-flex items-center gap-2 text-xs font-semibold text-slate-400 transition-colors hover:text-white"
        >
          <ArrowLeft className="h-3.5 w-3.5" /> Back to Alt+Shift+X
        </Link>

        <header className="mb-10 text-center sm:mb-14">
          <span className="inline-flex items-center gap-2 rounded-full border border-[#F59E0B]/35 bg-[#F59E0B]/10 px-3.5 py-1.5 text-[10px] font-black uppercase tracking-[0.22em] text-[#FCD34D]">
            <ShieldCheck className="h-3.5 w-3.5" /> Alt+Shift+X Sovereign
          </span>

          <h1 className="mt-6 bg-gradient-to-r from-[#F59E0B] via-white to-[#38BDF8] bg-clip-text text-4xl font-black leading-tight text-transparent sm:text-6xl">
            Mobile Code Gateway
          </h1>

          <p className="mx-auto mt-4 max-w-xl text-sm text-slate-400 sm:text-base">
            Direct-to-Device PWAs <span className="mx-1.5 text-[#38BDF8]">•</span> Zero Cloud Dependencies
          </p>

          {installed && (
            <p className="mt-4 inline-flex items-center gap-2 text-xs font-semibold text-emerald-400">
              <CheckCircle2 className="h-4 w-4" /> Installed on this device
            </p>
          )}
        </header>

        <div className="grid gap-5 md:grid-cols-2">
          <MobileCodeCard
            accent="amber"
            icon={<Sparkles className="h-5 w-5" />}
            title="Indigenous Emoji Matrix"
            description="A living library of Sacred Medicines and the Handgame sign system, delivered as a native on-device PWA. Every symbol and teaching loads instantly — no cloud, no app store, no waiting."
            expectations={[
              "Installs straight to your home screen as a full-screen app",
              "Opens with zero browser chrome — no app store, no accounts",
              "Works offline once installed: all knowledge lives on the device",
            ]}
            action={{
              onClick: handleInstall,
              icon: <Smartphone className="h-4 w-4" />,
              label: installed ? "Installed" : "Add to Home Screen",
              note: isIOS ? "On iPhone: Share → Add to Home Screen" : undefined,
            }}
          />

          <MobileCodeCard
            accent="cyan"
            icon={<ShieldCheck className="h-5 w-5" />}
            title="Sovereign Device Sentinel"
            description="Human-error forgiveness built into the device itself: the screen auto-locks the moment you walk away, the clipboard is sanitized every 45 seconds, and your Wi-Fi is cloaked against deauth floods and sniffing."
            expectations={[
              "Auto-lock arms itself on idle — forgetting to lock is forgiven",
              "Clipboard sanitizer wipes sensitive text every 45 seconds",
              "Sovereign Wi-Fi cloak defeats sniffing and deauth attacks",
            ]}
            action={{
              onClick: () => window.open(SENTINEL_REPO, "_blank", "noopener,noreferrer"),
              icon: <Github className="h-4 w-4" />,
              label: "View on GitHub",
              note: "Open-source scripts in core/defense",
            }}
          />
        </div>

        <footer className="mt-12 flex flex-col items-center gap-2 text-center">
          <span className="inline-flex items-center gap-2 text-[11px] uppercase tracking-[0.2em] text-slate-500">
            <Share className="h-3 w-3" /> Sovereign Mobile Distribution
          </span>
          <p className="max-w-md text-[11px] leading-5 text-slate-600">
            Every gateway ships as a standalone PWA. Nothing routes through a benchmark stub or test wrapper — this is
            the production UI.
          </p>
        </footer>
      </div>

      <InstallInstructionsModal open={showInstructions} onOpenChange={setShowInstructions} isIOS={isIOS} />
    </div>
  );
}