import type { ReactNode } from "react";
import { Link } from "@tanstack/react-router";
import { ShieldCheck } from "lucide-react";
import { Button } from "@/components/ui/button";
import { useAuth } from "@/hooks/useAuth";
import { PrototypeBanner, PrototypeWatermark } from "./PrototypeBanner";

export function PublicLayout({ children }: { children: ReactNode }) {
  const { session, loading } = useAuth();

  return (
    <div className="flex min-h-screen flex-col bg-background">
      <PrototypeWatermark />
      <PrototypeBanner />
      <header className="sticky top-0 z-30 border-b border-border bg-card/95 backdrop-blur">
        <div className="mx-auto flex max-w-6xl items-center gap-4 px-4 py-3">
          <Link to="/" className="flex items-center gap-2 font-semibold text-foreground">
            <span className="flex h-8 w-8 items-center justify-center rounded-md bg-primary text-primary-foreground">
              <ShieldCheck className="h-4 w-4" />
            </span>
            <span className="text-sm leading-tight">
              NSSN
              <span className="block text-[0.65rem] font-normal text-muted-foreground">
                National Social Security Numbering System
              </span>
            </span>
          </Link>
          <nav className="ml-auto hidden items-center gap-1 sm:flex">
            <Button variant="ghost" size="sm" asChild>
              <Link to="/about">About</Link>
            </Button>
            <Button variant="ghost" size="sm" asChild>
              <Link to="/privacy">Privacy</Link>
            </Button>
          </nav>
          {!loading && (
            <Button size="sm" asChild className="ml-auto sm:ml-0">
              <Link to={session ? "/dashboard" : "/auth"}>
                {session ? "Go to dashboard" : "Sign in"}
              </Link>
            </Button>
          )}
        </div>
      </header>
      <main className="relative z-40 flex-1">{children}</main>
      <footer className="relative z-40 border-t border-border bg-card">
        <div className="mx-auto flex max-w-6xl flex-col gap-2 px-4 py-6 text-xs text-muted-foreground sm:flex-row sm:items-center sm:justify-between">
          <p>Academic prototype. All records are fictional. No affiliation with any government.</p>
          <div className="flex gap-4">
            <Link to="/about" className="hover:text-foreground">About</Link>
            <Link to="/privacy" className="hover:text-foreground">Privacy &amp; data protection</Link>
          </div>
        </div>
      </footer>
    </div>
  );
}
